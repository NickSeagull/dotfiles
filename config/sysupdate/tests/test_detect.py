"""Exercise the detector with real Git and Nix, without workstation state."""

import fcntl
import json
import os
from pathlib import Path
import socket
import subprocess
import sys
import tempfile
import time
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import detect


class DetectTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory(prefix="sysupdate-test-")
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()  # /var and /tmp are symlinks on macOS.
        self.home = self.root / "home"
        self.home.mkdir()
        self.cache = self.home / "cache"
        self.env = {
            "PATH": os.environ["PATH"], "HOME": str(self.home), "LC_ALL": "C",
            "XDG_CACHE_HOME": str(self.cache), "XDG_CONFIG_HOME": str(self.home / "config"),
            "XDG_DATA_HOME": str(self.home / "data"), "TMPDIR": str(self.root),
            "GIT_CONFIG_NOSYSTEM": "1", "GIT_CONFIG_GLOBAL": os.devnull,
            "GIT_AUTHOR_NAME": "Fixture", "GIT_AUTHOR_EMAIL": "fixture@example.invalid",
            "GIT_COMMITTER_NAME": "Fixture", "GIT_COMMITTER_EMAIL": "fixture@example.invalid",
            "NIX_CONF_DIR": str(self.home), "NIX_USER_CONF_FILES": os.devnull,
            "NIX_CONFIG": "experimental-features = nix-command flakes\nsubstituters =\n",
            "NIX_REMOTE": f"local?root={self.root}/store",
        }
        self.dependency = self.root / "dependency"
        self.repo = self.root / "client"
        for repo in (self.dependency, self.repo):
            repo.mkdir()
            self.git(repo, "init", "--initial-branch=main", "--template=")
        self.set_dependency(1)
        (self.repo / "flake.nix").write_text(
            '{ inputs.dep.url = "git+file://' + str(self.dependency) + '?ref=main"; '
            'outputs = _: throw "detection must not evaluate outputs"; }\n'
        )
        self.git(self.repo, "add", "flake.nix")
        self.record(self.repo)
        self.execute(self.repo, "nix", "flake", "lock", "--no-use-registries")
        self.git(self.repo, "add", "flake.lock")
        self.record(self.repo)
        self.remote = self.root / "origin.git"
        self.git(self.root, "clone", "--quiet", "--bare", str(self.repo), str(self.remote))
        self.git(self.repo, "remote", "add", "origin", str(self.remote))

    def execute(self, cwd, *command):
        process = subprocess.run(command, cwd=cwd, env=self.env, stdout=subprocess.PIPE,
                                 stderr=subprocess.PIPE, text=True, timeout=30)
        self.assertEqual(process.returncode, 0, process.stderr)
        return process.stdout.strip()

    def git(self, repo, *command):
        return self.execute(repo, "git", *command)

    def record(self, repo, parent=None):
        tree = self.git(repo, "write-tree") if repo != self.root / "origin.git" else self.git(repo, "rev-parse", "HEAD^{tree}")
        commit = self.git(repo, "commit-tree", tree, "-m", "fixture", *(["-p", parent] if parent else []))
        self.git(repo, "update-ref", "refs/heads/main", commit)

    def advance(self, repo):
        self.record(repo, self.git(repo, "rev-parse", "HEAD"))

    def set_dependency(self, value):
        (self.dependency / "flake.nix").write_text(f"{{ outputs = {{ self }}: {{ value = {value}; }}; }}\n")
        self.git(self.dependency, "add", "flake.nix")
        if value == 1:
            self.record(self.dependency)
        else:
            self.advance(self.dependency)

    @staticmethod
    def snapshot(*directories):
        return {p: p.read_bytes() for d in directories for p in d.rglob("*") if p.is_file()}

    def probe(self, git, dependencies):
        before = self.snapshot(self.repo, self.remote, self.dependency)
        payload = self.execute(self.root, sys.executable, detect.__file__, "--repo", str(self.repo))
        self.assertEqual(json.loads(payload), {
            name: {"status": state} if isinstance(state, str) else detect.unknown(state[0])
            for name, state in (("git", git), ("dependencies", dependencies))
        })
        self.assertTrue(before == self.snapshot(self.repo, self.remote, self.dependency),
                        "probe modified worktree, Git metadata, or synthetic remote")
        self.assertFalse(list((self.cache / "sysupdate").glob("probe-*")))

    def test_up_to_date_and_local_ahead_are_not_pending(self):
        self.probe("current", "current")
        self.advance(self.repo)
        self.probe("current", "current")

    def test_git_pending_without_fetch_on_dirty_worktree(self):
        self.advance(self.remote)
        (self.repo / "untracked").write_text("local work\n")
        # Valid staged and unstaged modifications must also be preserved.
        with (self.repo / "flake.nix").open("a") as source:
            source.write("# staged work\n")
        self.git(self.repo, "add", "flake.nix")
        with (self.repo / "flake.nix").open("a") as source:
            source.write("# unstaged work\n")
        (self.repo / "flake.lock").write_text("uncommitted, invalid JSON\n")
        self.probe("available", "current")

    def test_dependencies_pending_without_a_remote_lock_change_then_both(self):
        self.set_dependency(2)
        self.probe("current", "available")
        self.advance(self.remote)
        self.probe("available", "available")

    def test_git_transport_failure_does_not_hide_pending_dependencies(self):
        self.set_dependency(2)
        with socket.socket() as disconnected:
            disconnected.bind(("127.0.0.1", 0))
            port = disconnected.getsockname()[1]  # held but not listening
            self.git(self.repo, "remote", "set-url", "origin", f"https://127.0.0.1:{port}/repo")
            self.probe(("remote-unverified",), "available")

    def test_dependency_disappearance_does_not_reuse_warm_cache(self):
        self.probe("current", "current")
        self.dependency.rename(self.root / "dependency-unavailable")
        self.advance(self.remote)
        self.probe("available", ("inputs-unverified",))

    def test_ssh_origin_is_not_contacted(self):
        stub = self.root / "ssh-not-allowed"
        stub.write_text('#!/bin/sh\ntouch "$HOME/invoked-ssh"\nexit 1\n')
        stub.chmod(0o700)
        self.env["GIT_SSH_COMMAND"] = str(stub)
        self.git(self.repo, "remote", "set-url", "origin", "ssh://localhost/must-not-contact")
        self.probe(("remote-unverified",), "current")
        self.assertFalse((self.home / "invoked-ssh").exists())

    def test_concurrent_check_does_not_start_either_probe(self):
        directory = self.cache / "sysupdate"
        directory.mkdir(parents=True, exist_ok=True)
        with (directory / "check.lock").open("a") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            self.probe(("check-in-progress",), ("check-in-progress",))

    def test_timeout_removes_descendants_and_keeps_error_context_static(self):
        marker = self.root / "escaped-timeout"
        with self.assertRaisesRegex(detect.ProbeError, "^timeout$"):
            detect.run(["sh", "-c", '(sleep 0.3; touch "$1") & wait', "sh", str(marker)],
                       self.repo, 0.1, self.env)
        time.sleep(0.35)
        self.assertFalse(marker.exists())


if __name__ == "__main__":
    unittest.main()
