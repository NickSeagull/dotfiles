"""Read evaluated tests.nix JSON from stdin; exercise generated wrappers off-session."""

import json
import os
from pathlib import Path
import shlex
import subprocess
import sys
import tempfile


fixture = json.load(sys.stdin)
profile = fixture["profileShare"]
system = "/run/current-system/sw/share"

with tempfile.TemporaryDirectory(dir=".") as directory:
    binaries = Path(directory).resolve()
    mocks = {
        "hyprctl": (
            'printf "IPC fixture details\\n" >&2\n'
            'printf "%s\\n" "$IPC_REPLY"\n'
            'printf "%s\\n" "$@" > "$IPC_ARGS"\n'
            'exit "$IPC_STATUS"\n'
        ),
        "fuzzel": 'printf "%s\\n" "$XDG_DATA_DIRS" "$XDG_CURRENT_DESKTOP" "$#"\n',
    }
    for name, script in mocks.items():
        mock = binaries / name
        mock.write_text("#!/bin/bash\n" + script)
        mock.chmod(0o700)

    def run(wrapper, **variables):
        script = fixture[wrapper]
        for name in mocks:
            script = script.replace(fixture[name], shlex.quote(str(binaries / name)))
        return subprocess.run(
            ["bash", "-c", script],
            env={"IPC_ARGS": str(binaries / "ipc-args"), "IPC_STATUS": "0", "IPC_REPLY": "ok", **variables},
            capture_output=True,
            text=True,
        )

    for variables, dirs, desktop in [
        ({}, f"{profile}:{system}", "Hyprland"),
        ({"XDG_DATA_DIRS": "/fixture/a:/fixture/b"}, f"{profile}:{system}:/fixture/a:/fixture/b", "Hyprland"),
        ({"XDG_DATA_DIRS": f"{profile}:/fixture/a:{system}", "XDG_CURRENT_DESKTOP": "Hyprland:Fixture"},
         f"{profile}:/fixture/a:{system}", "Hyprland:Fixture"),
    ]:
        result = run("apps", **variables)
        assert (result.returncode, result.stdout.splitlines(), result.stderr) == (0, [dirs, desktop, "0"], "")
        assert (binaries / "ipc-args").read_text().splitlines() == ["eval", 'hl.dispatch(hl.dsp.submap("reset"))']

    result = run("herdr")
    assert (result.returncode, result.stdout, result.stderr) == (0, "", "")
    assert (binaries / "ipc-args").read_text().splitlines() == ["eval", "workstation_show_herdr()"]
    for wrapper, error in [
        ("apps", "No se pudo volver al modo de escritura en Hyprland."),
        ("herdr", "No se pudo mostrar Herdr en Hyprland."),
    ]:
        for status, reply in [("7", "error: Lua fixture"), ("0", "warning: IPC fixture details")]:
            result = run(wrapper, IPC_STATUS=status, IPC_REPLY=reply)
            assert (result.returncode, result.stdout, result.stderr) == (1, "", error + "\n")

print("Wrappers: entorno XDG, IPC y rechazo tras fallo verificados.")
