import subprocess
import sys
import tempfile
import unittest
from pathlib import Path


SCRIPT = Path(__file__).with_name("tower-preflight.py")


class TowerPreflightTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.base = Path(temp.name)
        store = self.base / "store"
        store.mkdir()
        kernel = store / "kernel"
        kernel.write_bytes(b"mock Linux image; do not execute")
        modules = store / "modules"
        modules.mkdir()
        self.roots = []
        self.units = []
        for name in ("current-system", "result"):
            root = store / name
            root.mkdir()
            (root / "kernel").symlink_to(kernel)
            (root / "kernel-modules").symlink_to(modules)
            units = store / f"units-{name}"
            units.mkdir()
            for unit in ("gdm.service", "sshd.service", "NetworkManager.service", "nftables.service"):
                (units / unit).write_text("[Service]\nExecStart=/synthetic\n")
            (units / "display-manager.service").symlink_to("gdm.service")
            (root / "etc/systemd").mkdir(parents=True)
            (root / "etc/systemd/system").symlink_to(units)
            (root / "etc/ssh").mkdir()
            (root / "etc/ssh/sshd_config").write_text("PasswordAuthentication yes\nPermitRootLogin no\n")
            link = self.base / name
            link.symlink_to(root)
            self.roots.append(link)
            self.units.append(units)

    def compare(self, code, message):
        result = subprocess.run([sys.executable, SCRIPT, *self.roots], capture_output=True, text=True)
        self.assertEqual(result.returncode, code, result.stdout + result.stderr)
        self.assertIn(message, result.stdout)
        self.assertEqual(result.stderr, "")
        self.assertNotIn(str(self.base), result.stdout)
        self.assertNotIn("fixture-only", result.stdout)

    def test_equal_with_nftables_and_no_legacy_unit(self):
        self.compare(0, "IGUAL   nftables.service")

    def test_candidate_kernel_changed_even_if_bytes_match(self):
        other = self.base / "another-kernel"
        kernel = self.roots[1] / "kernel"
        other.write_bytes(kernel.read_bytes())
        kernel.unlink()
        kernel.symlink_to(other)
        self.compare(1, "BLOQUEO kernel: cambio sin revisar")

    def test_unit_content_change_is_sanitized(self):
        (self.units[1] / "nftables.service").write_text("fixture-only")
        self.compare(1, "BLOQUEO nftables.service: cambio sin revisar")

    def test_dropin_changes_detected_under_gdm_alias(self):
        dropins = self.units[1] / "gdm.service.d"
        dropins.mkdir()
        (dropins / "fixture-only.conf").write_text("[Service]\nX-RestartIfChanged=false\n")
        self.compare(1, "BLOQUEO display-manager.service: cambio sin revisar")

    def test_masked_network_manager_blocks(self):
        unit = self.units[1] / "NetworkManager.service"
        unit.unlink()
        unit.symlink_to("/dev/null")
        self.compare(1, "BLOQUEO NetworkManager.service: candidato ausente, enmascarado o ilegible")

    def test_broken_sshd_unit_symlink_blocks(self):
        unit = self.units[1] / "sshd.service"
        unit.unlink()
        unit.symlink_to("fixture-only")
        self.compare(1, "BLOQUEO sshd.service: candidato ausente, enmascarado o ilegible")

    def test_sshd_config_change_blocks(self):
        (self.roots[1] / "etc/ssh/sshd_config").write_text("PasswordAuthentication no\n")
        self.compare(1, "BLOQUEO sshd_config: cambio sin revisar")

    def test_missing_roots_block(self):
        self.roots[1].unlink()
        self.compare(1, "BLOQUEO raíz: candidato no es una salida NixOS legible")


if __name__ == "__main__":
    unittest.main()
