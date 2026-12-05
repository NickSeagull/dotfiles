import hashlib
import json
import os
from pathlib import Path
import runpy
import socket
import tempfile
import threading
import unittest
from contextlib import contextmanager, redirect_stderr, redirect_stdout
from io import StringIO
from types import SimpleNamespace
from unittest.mock import patch

lab = SimpleNamespace(**runpy.run_path(str(Path(__file__).with_name('desktop-lab.py'))))


class DesktopLab(unittest.TestCase):
    def test_help_uses_stable_command_name(self):
        with redirect_stdout(StringIO()) as output, self.assertRaises(SystemExit) as exit_status:
            lab.main(['--help'])
        self.assertEqual(exit_status.exception.code, 0)
        self.assertTrue(output.getvalue().startswith('usage: desktop-lab '))

    def test_argv_isolated_guest(self):
        args = lab.qemu_args(Path('/qemu'), 'id', Path('/iso,arm.iso'), 22229)
        self.assertIn('hvf', args)
        self.assertIn('cocoa,show-cursor=on', args)
        self.assertIn('user,id=labnet,hostfwd=tcp:127.0.0.1:22229-:22', args)
        self.assertIn('if=none,id=bootiso,format=raw,readonly=on,media=cdrom,file=/iso,,arm.iso', args)
        self.assertIn('virtio-blk-pci,drive=labdisk,serial=desktop-lab-only,bootindex=2', args)
        self.assertIn('usb-storage,drive=bootiso,bootindex=1', args)
        for forbidden in ('usb-host', 'virtfs', 'spice', 'tap', '/dev/'):
            self.assertNotIn(forbidden, ' '.join(args))
        installed = lab.qemu_args(Path('/qemu'), 'id', None, None)
        self.assertIn('virtio-blk-pci,drive=labdisk,serial=desktop-lab-only,bootindex=1', installed)
        self.assertNotIn('bootiso', ' '.join(installed))
        self.assertNotIn('hostfwd', ' '.join(installed))

    def test_checksum_before_state_creation(self):
        with tempfile.TemporaryDirectory(dir='/tmp') as tmp:
            iso = Path(tmp) / 'image.iso'
            iso.write_bytes(b'iso')
            state = Path(tmp) / 'state'
            with redirect_stderr(StringIO()):
                self.assertEqual(lab.main(['start', '--state-dir', str(state), '--iso', str(iso),
                                           '--sha256', '0' * 64]), 1)
            self.assertFalse(state.exists())
            self.assertEqual(lab.checked_iso(iso, hashlib.sha256(b'iso').hexdigest()), iso.resolve())

    def test_no_disk_or_capture_clobber(self):
        with tempfile.TemporaryDirectory(dir='/tmp') as tmp:
            for name in ('lab.qcow2', 'qemu-efi-vars.fd'):
                destination = Path(tmp) / name
                lab.create_once(destination, lambda path: path.write_bytes(b'original'))
                lab.create_once(destination, lambda _: self.fail('existing file recreated'))
                self.assertEqual(destination.read_bytes(), b'original')
            output = Path(tmp) / 'capture.png'
            output.write_bytes(b'untouched')
            with self.assertRaises(FileExistsError):
                lab.capture(lambda *_: self.fail('QMP called despite existing destination'), output)
            self.assertEqual(output.read_bytes(), b'untouched')

    def test_long_state_path_rejected(self):
        with self.assertRaisesRegex(ValueError, 'too long'):
            lab.state_path(Path('/tmp') / ('a' * 100))

    def test_start_rejects_existing_sockets_or_pid_before_subprocesses(self):
        for name in (*lab.SOCKETS, 'qemu.pid'):
            with self.subTest(name=name), tempfile.TemporaryDirectory() as tmp:
                state = Path(tmp)
                (state / name).touch()
                with patch.object(lab.subprocess, 'run') as run, patch.object(lab.subprocess, 'Popen') as popen:
                    with self.assertRaisesRegex(ValueError, 'sockets or a PID file'):
                        lab.start(state, Path('/qemu'), None, None)
                    run.assert_not_called()
                    popen.assert_not_called()
                self.assertFalse((state / 'lab.qcow2').exists())

    def test_bad_image_info_never_launches_qemu(self):
        standalone = {'virtual-size': 48 * 1024**3, 'format-specific': {'data': {}}}
        for info in (b'not JSON', b'{}', json.dumps(dict(standalone, **{'backing-filename': 'other'})).encode()):
            with self.subTest(info=info), tempfile.TemporaryDirectory() as tmp:
                state = Path(tmp)
                (state / 'lab.qcow2').write_bytes(b'original')
                with patch.object(lab.subprocess, 'check_output', return_value=info), patch.object(lab.subprocess, 'Popen') as popen:
                    with self.assertRaises((ValueError, KeyError)):
                        lab.start(state, Path('/qemu'), None, None)
                    popen.assert_not_called()
                self.assertEqual((state / 'lab.qcow2').read_bytes(), b'original')
                self.assertFalse((state / 'qemu-efi-vars.fd').exists())

    @contextmanager
    def fake_qmp(self, *, uuid='expected', pid=None):
        with tempfile.TemporaryDirectory(dir='/tmp') as tmp, socket.socket(socket.AF_UNIX) as server:
            state = Path(tmp).resolve()
            pid = pid or os.getpid()
            (state / 'qemu.pid').write_text(str(pid))
            (state / 'instance.json').write_text(json.dumps({'pid': pid, 'uuid': 'expected'}))
            server.bind(str(state / 'qmp.sock'))
            server.listen()
            commands = []

            def fake_qmp():
                sock, _ = server.accept()
                with sock, sock.makefile('rwb', buffering=0) as stream:
                    try:
                        stream.write(b'{"QMP":{}}\n')
                        for line in stream:
                            message = json.loads(line)
                            command = message['execute']
                            commands.append(message)
                            result = {'query-uuid': {'UUID': uuid}, 'query-status': {'status': 'running'}}.get(command, {})
                            if command == 'screendump':
                                Path(message['arguments']['filename']).write_bytes(b'fixture image')
                            stream.write(json.dumps({'id': message['id'], 'return': result}).encode() + b'\n')
                    except (BrokenPipeError, ConnectionResetError):
                        pass

            thread = threading.Thread(target=fake_qmp, daemon=True)
            thread.start()
            yield state, commands
            thread.join(2)
            self.assertFalse(thread.is_alive())

    @unittest.skipUnless(os.uname().sysname == 'Darwin', 'uses Darwin LOCAL_PEERPID')
    def test_wrong_qmp_uuid_never_sends_powerdown(self):
        with self.fake_qmp(uuid='wrong') as (state, commands):
            with self.assertRaisesRegex(ValueError, 'UUID does not match'):
                with lab.verified_qmp(state) as request:
                    request('system_powerdown')
        self.assertEqual([m['execute'] for m in commands], ['qmp_capabilities', 'query-uuid'])

    @unittest.skipUnless(os.uname().sysname == 'Darwin', 'uses Darwin LOCAL_PEERPID')
    def test_wrong_peer_pid_never_sends_qmp_command(self):
        with self.fake_qmp(pid=os.getppid()) as (state, commands):
            with self.assertRaisesRegex(ValueError, 'peer PID does not match'):
                with lab.verified_qmp(state) as request:
                    request('system_powerdown')
        self.assertEqual(commands, [])

    @unittest.skipUnless(os.uname().sysname == 'Darwin', 'uses Darwin LOCAL_PEERPID')
    def test_status_capture_and_stop_send_only_expected_qmp_commands(self):
        for command, qmp in (('status', 'query-status'), ('capture', 'screendump'), ('stop', 'system_powerdown')):
            with self.subTest(command=command), self.fake_qmp() as (state, commands), patch('sys.stdout', new_callable=StringIO) as stdout:
                args = [command, '--state-dir', str(state)]
                if command == 'capture':
                    output = state / 'scene.png'
                    args += ['--output', str(output)]
                self.assertEqual(lab.main(args), 0)
                self.assertEqual([m['execute'] for m in commands], ['qmp_capabilities', 'query-uuid', qmp])
                if command == 'status':
                    self.assertEqual(stdout.getvalue().strip(), 'running')
                elif command == 'capture':
                    self.assertEqual(commands[-1]['arguments'], {'filename': str(output), 'format': 'png'})
                    self.assertEqual(output.read_bytes(), b'fixture image')
                else:
                    self.assertNotIn('arguments', commands[-1])
                    self.assertIn('ACPI', stdout.getvalue())


if __name__ == '__main__':
    unittest.main()
