#!/usr/bin/env python3
import argparse
import fcntl
import hashlib
import json
import os
from pathlib import Path
import shutil
import socket
import stat
import struct
import subprocess
import sys
import tempfile
import time
import uuid
from contextlib import contextmanager

SOCKETS = ('qmp.sock', 'serial.sock', 'qga.sock')


def state_path(path):
    path = path.expanduser().absolute()
    if path.is_symlink():
        raise ValueError('state directory cannot be a symlink')
    path = path.resolve()
    if max(len(os.fsencode(path / name)) for name in SOCKETS) >= 104:
        raise ValueError('state directory path is too long for macOS Unix sockets')
    return path


def owned_file(path, kind=stat.S_ISREG):
    info = path.lstat()
    if info.st_uid != os.getuid() or not kind(info.st_mode) or info.st_nlink != 1:
        raise ValueError(f'not an owned, unshared file of the expected type: {path.name}')


@contextmanager
def state_lock(state, create=False):
    if create:
        state.mkdir(mode=0o700, exist_ok=True)
    info = state.lstat()
    if not stat.S_ISDIR(info.st_mode) or info.st_uid != os.getuid() or info.st_mode & 0o077:
        raise ValueError('state directory must be owned by this user and private (0700)')
    with os.fdopen(os.open(state / 'lock', os.O_RDWR | os.O_CREAT | os.O_NOFOLLOW, 0o600), 'r+') as lock:
        owned_file(state / 'lock')
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        yield


def checked_iso(iso, digest):
    if (iso is None) != (digest is None):
        raise ValueError('--iso and --sha256 must be supplied together')
    if iso is None:
        return None
    iso = iso.expanduser().resolve(strict=True)
    if not iso.is_file():
        raise ValueError('ISO must be a regular file')
    with iso.open('rb') as image:
        if hashlib.file_digest(image, 'sha256').hexdigest() != digest.lower():
            raise ValueError('ISO SHA-256 mismatch')
    return iso


def create_once(destination, populate):
    if not os.path.lexists(destination):
        with tempfile.TemporaryDirectory(dir=destination.parent) as temp:
            candidate = Path(temp) / destination.name
            populate(candidate)
            os.link(candidate, destination)
    owned_file(destination)


def drive_path(path):
    return str(path).replace(',', ',,')


def qemu_args(qemu, identity, iso, ssh_port):
    firmware = qemu / 'share/qemu/edk2-aarch64-code.fd'
    disk_bootindex = 2 if iso is not None else 1
    network = 'user,id=labnet'
    if ssh_port is not None:
        network += f',hostfwd=tcp:127.0.0.1:{ssh_port}-:22'
    args = [str(qemu / 'bin/qemu-system-aarch64'), '-name', 'Hyprland Desktop Lab',
            '-uuid', identity, '-machine', 'virt,highmem=on', '-accel', 'hvf',
            '-cpu', 'host', '-smp', '6', '-m', '8192',
            '-drive', f'if=pflash,format=raw,readonly=on,file={drive_path(firmware)}',
            '-drive', 'if=pflash,format=raw,file=qemu-efi-vars.fd',
            '-drive', 'if=none,id=labdisk,format=qcow2,file=lab.qcow2',
            '-device', f'virtio-blk-pci,drive=labdisk,serial=desktop-lab-only,bootindex={disk_bootindex}',
            '-device', 'qemu-xhci', '-device', 'usb-kbd', '-device', 'usb-tablet',
            '-device', 'virtio-gpu-pci,xres=1920,yres=1080',
            '-display', 'cocoa,show-cursor=on',
            '-netdev', network, '-device', 'virtio-net-pci,netdev=labnet',
            '-device', 'virtio-rng-pci', '-device', 'virtio-serial-pci',
            '-chardev', 'socket,path=qga.sock,server=on,wait=off,id=qga',
            '-device', 'virtserialport,chardev=qga,name=org.qemu.guest_agent.0',
            '-qmp', 'unix:qmp.sock,server=on,wait=off',
            '-serial', 'unix:serial.sock,server=on,wait=off', '-monitor', 'none', '-pidfile', 'qemu.pid']
    if iso is not None:
        args += ['-drive', f'if=none,id=bootiso,format=raw,readonly=on,media=cdrom,file={drive_path(iso)}',
                 '-device', 'usb-storage,drive=bootiso,bootindex=1']
    return args


@contextmanager
def verified_qmp(state):
    for name in ('instance.json', 'qemu.pid'):
        owned_file(state / name)
    owned_file(state / 'qmp.sock', stat.S_ISSOCK)
    instance = json.loads((state / 'instance.json').read_text())
    pid = int((state / 'qemu.pid').read_text())
    if pid <= 1 or pid != instance['pid']:
        raise ValueError('QEMU PID does not match this state directory')
    os.kill(pid, 0)  # Check liveness, never signal the process with a nonzero signal.
    with socket.socket(socket.AF_UNIX) as sock:
        sock.settimeout(10)
        sock.connect(str(state / 'qmp.sock'))
        # Darwin LOCAL_PEERPID binds this connection to the recorded QEMU process.
        peer_pid, = struct.unpack('i', sock.getsockopt(0, 0x002, struct.calcsize('i')))
        if peer_pid != pid:
            raise ValueError('QMP peer PID does not match this state directory')
        with sock.makefile('rwb', buffering=0) as stream:
            if 'QMP' not in json.loads(stream.readline()):
                raise ValueError('invalid QMP greeting')

            def request(command, arguments=None):
                message = {'execute': command, 'id': command}
                if arguments is not None:
                    message['arguments'] = arguments
                sock.sendall(json.dumps(message).encode() + b'\n')
                while True:
                    reply = json.loads(stream.readline())
                    if 'event' in reply:
                        continue
                    if reply.get('id') != command or 'return' not in reply:
                        raise ValueError(f'QMP {command} failed: {reply.get("error", "unexpected reply")}')
                    return reply['return']

            request('qmp_capabilities')
            if request('query-uuid')['UUID'] != instance['uuid']:
                raise ValueError('QMP UUID does not match this state directory')
            yield request


def start(state, qemu, iso, ssh_port):
    if any(os.path.lexists(state / name) for name in (*SOCKETS, 'qemu.pid')):
        raise ValueError('state has QEMU sockets or a PID file; inspect before restarting')
    disk = state / 'lab.qcow2'
    qemu_img = str(qemu / 'bin/qemu-img')
    create_once(disk, lambda path: subprocess.run(
        [qemu_img, 'create', '-f', 'qcow2', str(path), '48G'], check=True))
    disk_info = json.loads(subprocess.check_output([qemu_img, 'info', '-f', 'qcow2', '--output=json', str(disk)]))
    if ('backing-filename' in disk_info or 'data-file' in disk_info['format-specific']['data']
            or disk_info['virtual-size'] != 48 * 1024**3):
        raise ValueError('lab disk must be a standalone 48 GiB qcow2 image')
    create_once(state / 'qemu-efi-vars.fd', lambda path: shutil.copyfile(
        qemu / 'share/qemu/edk2-arm-vars.fd', path))
    if os.path.lexists(state / 'instance.json'):
        owned_file(state / 'instance.json')
    identity = str(uuid.uuid4())
    with os.fdopen(os.open(state / 'qemu.log', os.O_WRONLY | os.O_CREAT | os.O_APPEND | os.O_NOFOLLOW,
                          0o600), 'ab') as log:
        owned_file(state / 'qemu.log')
        process = subprocess.Popen(qemu_args(qemu, identity, iso, ssh_port), cwd=state,
                                   stdin=subprocess.DEVNULL, stdout=log, stderr=log, start_new_session=True)
    with tempfile.NamedTemporaryFile(mode='w', dir=state, delete=False) as instance:
        json.dump({'pid': process.pid, 'uuid': identity}, instance)
    os.replace(instance.name, state / 'instance.json')
    for _ in range(50):
        if process.poll() is not None:
            break
        if (state / 'qmp.sock').exists() and (state / 'qemu.pid').exists():
            with verified_qmp(state) as request:
                print(request('query-status')['status'])
            return
        time.sleep(0.1)
    raise ValueError('QEMU did not become ready; inspect qemu.log and the state directory')


def capture(request, output):
    output = output.expanduser().absolute()
    output = output.parent.resolve(strict=True) / output.name
    if output.suffix.lower() not in ('.png', '.ppm'):
        raise ValueError('capture destination must end in .png or .ppm')
    fd = os.open(output, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o600)
    os.close(fd)
    try:
        request('screendump', {'filename': str(output), 'format': output.suffix[1:].lower()})
    except Exception:
        output.unlink()
        raise


def ssh_port(value):
    port = int(value)
    if not 1024 <= port <= 65535:
        raise argparse.ArgumentTypeError('SSH port must be between 1024 and 65535')
    return port


def main(argv=None):
    parser = argparse.ArgumentParser(prog='desktop-lab', description='Manage only the private ARM desktop lab VM')
    commands = parser.add_subparsers(dest='command', required=True)
    for name in ('start', 'status', 'capture', 'stop'):
        command = commands.add_parser(name)
        command.add_argument('--state-dir', type=Path, required=True)
        if name == 'start':
            command.add_argument('--iso', type=Path)
            command.add_argument('--sha256')
            command.add_argument('--ssh-port', type=ssh_port, help='optional 127.0.0.1 SSH forward')
        if name == 'capture':
            command.add_argument('--output', type=Path, required=True)
    args = parser.parse_args(argv)
    try:
        state = state_path(args.state_dir)
        if args.command == 'start':
            iso = checked_iso(args.iso, args.sha256)
            with state_lock(state, create=True):
                start(state, Path(os.environ['DESKTOP_LAB_QEMU']), iso, args.ssh_port)
        else:
            with state_lock(state):
                if args.command == 'status' and not any(
                    os.path.lexists(state / name) for name in (*SOCKETS, 'qemu.pid')
                ):
                    print('stopped')
                    return 0
                with verified_qmp(state) as request:
                    if args.command == 'status':
                        print(request('query-status')['status'])
                    elif args.command == 'capture':
                        capture(request, args.output)
                    else:
                        request('system_powerdown')
                        print('ACPI shutdown requested; use status to check progress')
    except (OSError, ValueError, KeyError, subprocess.SubprocessError) as error:
        print(f'desktop-lab: {error}', file=sys.stderr)
        return 1
    return 0


if __name__ == '__main__':
    os.umask(0o077)
    sys.exit(main())
