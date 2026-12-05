"""One read-only availability check. Installation is not a detection operation."""

import argparse
import fcntl
import json
import os
from pathlib import Path
import re
import signal
import subprocess
import tempfile


class ProbeError(Exception):
    pass


def run(command, repo, timeout, env=None):
    try:
        with subprocess.Popen(
            command, cwd=repo, env=env, stdin=subprocess.DEVNULL,
            stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, start_new_session=True,
        ) as process:
            try:
                output, _ = process.communicate(timeout=timeout)
            except subprocess.TimeoutExpired:
                try:
                    os.killpg(process.pid, signal.SIGKILL)
                except ProcessLookupError:
                    pass
                raise ProbeError("timeout") from None
            return process.returncode, output
    except OSError:
        raise ProbeError("command-unavailable") from None


def git(repo, *args):
    env = dict(os.environ, GIT_TERMINAL_PROMPT="0", GIT_ASKPASS="", SSH_ASKPASS="",
               GIT_NO_LAZY_FETCH="1", GIT_NO_REPLACE_OBJECTS="1")
    return run([
        "git", "--no-optional-locks", "-c", "credential.helper=", "-c", "core.askPass=",
        "-c", "protocol.allow=never", "-c", "protocol.https.allow=always",
        "-c", "protocol.file.allow=always", *args,
    ], repo, 10, env)


def check_git(repo, head):
    code, output = git(repo, "ls-remote", "--exit-code", "origin", "refs/heads/main")
    ref = re.fullmatch(rb"([0-9a-f]{40}|[0-9a-f]{64})\trefs/heads/main\n", output)
    if code or ref is None:
        raise ProbeError("remote-unverified")
    remote = ref[1].decode()
    if head == remote:
        return False
    code, shallow = git(repo, "rev-parse", "--is-shallow-repository")
    if code or shallow.strip() != b"false":
        raise ProbeError("history-unverified")
    # Do not fetch objects into the checkout just to compare advertised tips.
    code, _ = git(repo, "rev-parse", "--verify", "--quiet", remote + "^{commit}")
    if code == 1:
        return True
    if code:
        raise ProbeError("history-unverified")
    code, _ = git(repo, "merge-base", "--is-ancestor", remote, head)
    if code not in (0, 1):
        raise ProbeError("history-unverified")
    return code == 1


def check_dependencies(repo, head, directory):
    with tempfile.TemporaryDirectory(prefix="probe-", dir=directory) as tmp:
        # The dotfiles' flake has remote inputs. Resolve its committed manifest
        # without sending uncommitted changes or the rest of the tree to Nix.
        for name in ("flake.nix", "flake.lock"):
            code, content = git(repo, "cat-file", "blob", f"{head}:{name}")
            if code:
                raise ProbeError("source-unavailable")
            (Path(tmp) / name).write_bytes(content)
        lock = Path(tmp) / "flake.lock"
        original = json.loads(lock.read_bytes())
        # Nix can return a cached input after a failed network refresh.
        env = dict(os.environ, XDG_CACHE_HOME=tmp)
        code, _ = run([
            "nix", "flake", "update", "--refresh", "--no-use-registries",
            "--option", "accept-flake-config", "false",
        ], tmp, 90, env)
        if code:
            raise ProbeError("inputs-unverified")
        return json.loads(lock.read_bytes()) != original


def unknown(reason):
    return {"status": "unknown", "reason": reason}


def result(probe, *args):
    try:
        return {"status": "available" if probe(*args) else "current"}
    except ProbeError as error:
        return unknown(str(error))
    except (OSError, ValueError):
        return unknown("source-or-lock-unreadable")


def detect(repo, directory):
    try:
        directory.mkdir(mode=0o700, parents=True, exist_ok=True)
        with (directory / "check.lock").open("a") as lock:
            try:
                fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
            except BlockingIOError:
                return dict.fromkeys(("git", "dependencies"), unknown("check-in-progress"))
            code, head = git(repo, "rev-parse", "--verify", "HEAD^{commit}")
            if code:
                raise ProbeError("invalid-head")
            revision = head.strip().decode()
            availability = {"git": result(check_git, repo, revision),
                            "dependencies": result(check_dependencies, repo, revision, directory)}
            code, current = git(repo, "rev-parse", "--verify", "HEAD^{commit}")
            if code or head != current:
                raise ProbeError("source-changed")
            return availability
    except ProbeError as error:
        return dict.fromkeys(("git", "dependencies"), unknown(str(error)))
    except OSError:
        return dict.fromkeys(("git", "dependencies"), unknown("cache-unavailable"))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", required=True, type=Path)
    args = parser.parse_args()
    cache = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache")
    print(json.dumps(detect(args.repo.resolve(), cache.resolve() / "sysupdate")))


if __name__ == "__main__":
    main()
