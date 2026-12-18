import os
import subprocess
import tempfile
import unittest
from pathlib import Path
from common import ROOT, SETUP, source

class StartupTests(unittest.TestCase):
    def run_foreground(self, status, marker=None):
        with tempfile.TemporaryDirectory() as t:
            p = Path(t)
            state = p / "state"
            state.mkdir()
            (p / "status").write_text(status)
            if marker is not None:
                (state / "ready").write_text(marker)
            fake_ip = p / "ip"
            fake_ip.write_text('#!/bin/bash\nprintf "IP-STUB %s\\n" "$*"\n')
            fake_ip.chmod(0o755)
            s = (ROOT / "foreground.sh").read_text().replace("/run/labforge-0206-rc1.status", str(p / "status"))
            s = s.replace("/var/lib/labforge-0206/ready", str(state / "ready")).replace("/usr/sbin/ip ", str(fake_ip) + " ")
            s = s.replace("i<240", "i<1").replace("sleep 1", "sleep 0")
            return subprocess.run(["bash", "-c", s], text=True, capture_output=True, timeout=4)

    def test_ready_starts_expected_context(self):
        result = self.run_foreground("ready\n", "0206-v1.0-rc1\n")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("IP-STUB netns exec lf0206-nacht /usr/sbin/runuser -u telegrafist", result.stdout)

    def test_error_no_shell(self):
        result = self.run_foreground("error: mount unavailable\n")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("mount unavailable", result.stderr)
        self.assertNotIn("IP-STUB", result.stdout)

    def test_wrong_version_no_shell(self):
        result = self.run_foreground("ready\n", "0206-v1.0-rc0\n")
        self.assertNotEqual(result.returncode, 0)
        self.assertNotIn("IP-STUB", result.stdout)

    def test_running_timeout(self):
        result = self.run_foreground("running\n")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Zeitlimit", result.stderr)

    def test_shell_guard_before_notice(self):
        bashrc = source("BASHRC")
        self.assertLess(bashrc.index("context.py"), bashrc.index("Nachtstation bereit."))

    def test_setup_lock_and_preservation(self):
        self.assertIn("flock -n 9", SETUP)
        s = SETUP.split('if [[ -f "$state/ready" ]]; then', 1)[1].split("# Do not take over", 1)[0]
        self.assertIn("check_ready", s)
        self.assertIn("exit 0", s)
        self.assertNotIn('> "$config/hosts"', s)
        self.assertEqual(SETUP.count("9>&- &"), 3)
