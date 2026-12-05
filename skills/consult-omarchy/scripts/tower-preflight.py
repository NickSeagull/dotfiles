#!/usr/bin/env python3
"""Compare critical files in two NixOS system closures without running them."""

import argparse
import stat
from hashlib import sha256
from pathlib import Path


UNITS = {
    "display-manager.service": True,
    "sshd.service": True,
    "NetworkManager.service": True,
    "nftables.service": True,
    "firewall.service": False,  # The nftables backend does not need this unit.
}


def file_state(path):
    try:
        path.lstat()
    except FileNotFoundError:
        return ("missing",)
    target = path.resolve(strict=True)
    if target == Path("/dev/null").resolve():
        return ("masked",)
    if not stat.S_ISREG(target.stat().st_mode):
        raise ValueError("not a regular file")
    return ("file", target.name, sha256(target.read_bytes()).digest())


def unit_state(directory, name):
    base = file_state(directory / name)
    dropins = {}
    # systemd also reads type-wide and dash-prefix drop-ins.
    stem, suffix = name.rsplit(".", 1)
    groups = {f"{name}.d", f"{suffix}.d"}
    groups.update(f"{stem[:i + 1]}.{suffix}.d" for i, char in enumerate(stem) if char == "-")
    if base[0] == "file" and base[1].endswith(f".{suffix}"):
        groups.add(f"{base[1]}.d")
    for group in sorted(groups):
        folder = directory / group
        try:
            folder.lstat()
        except FileNotFoundError:
            continue
        for entry in folder.resolve(strict=True).iterdir():
            if entry.suffix == ".conf":
                dropins[group, entry.name] = file_state(entry)
    return base, dropins


def compare(roots, label, getter, usable):
    blocked = False
    states = []
    for role, root in roots:
        try:
            state = getter(root)
            if not usable(state):
                raise ValueError("missing or masked")
            states.append(state)
        except (OSError, RuntimeError, ValueError):
            print(f"BLOQUEO {label}: {role} ausente, enmascarado o ilegible")
            blocked = True
    if blocked:
        return False
    if states[0] != states[1]:
        print(f"BLOQUEO {label}: cambio sin revisar")
        return False
    print(f"IGUAL   {label}")
    return True


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("active", type=Path)
    parser.add_argument("candidate", type=Path)
    args = parser.parse_args()
    roots = []
    for role, path in (("activo", args.active), ("candidato", args.candidate)):
        try:
            root = path.resolve(strict=True)
            if not (root / "etc/systemd/system").resolve(strict=True).is_dir():
                raise ValueError("missing system units")
        except (OSError, RuntimeError, ValueError):
            print(f"BLOQUEO raíz: {role} no es una salida NixOS legible")
            return 1
        roots.append((role, root))

    checks = []
    for name in ("kernel", "kernel-modules"):
        checks.append(compare(roots, name, lambda root: (root / name).resolve(strict=True),
                              Path.is_file if name == "kernel" else Path.is_dir))
    for unit, required in UNITS.items():
        checks.append(compare(roots, unit, lambda root: unit_state(root / "etc/systemd/system", unit),
                              lambda state: not required or state[0][0] == "file"))
    checks.append(compare(roots, "sshd_config", lambda root: file_state(root / "etc/ssh/sshd_config"),
                          lambda state: state[0] == "file"))
    return 0 if all(checks) else 1


if __name__ == "__main__":
    raise SystemExit(main())
