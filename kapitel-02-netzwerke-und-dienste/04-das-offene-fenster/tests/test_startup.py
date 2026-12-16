"""Foreground handshake tests with temporary fixture paths and a stub launcher.
Does not claim a real Killercoda or root namespace run.
"""
import pathlib
import subprocess
import tempfile
import unittest

ROOT=pathlib.Path(__file__).resolve().parents[1]
SCRIPT=(ROOT/"foreground.sh").read_text()
SETUP=(ROOT/"setup.sh").read_text()

class StartupTests(unittest.TestCase):
    def execute(self,status,ready=None):
        with tempfile.TemporaryDirectory() as name:
            p=pathlib.Path(name)
            state=p/"state"
            state.mkdir()
            if status is not None: (p/"status").write_text(status+"\n")
            if ready is not None: (state/"ready").write_text(ready+"\n")
            stub=p/"ip"
            stub.write_text('#!/bin/bash\nprintf "LAUNCH %s\\n" "$*"\n')
            stub.chmod(0o755)
            script=SCRIPT.replace("/run/labforge-0204-rc2.status",str(p/"status")).replace("/var/lib/labforge-0204/ready",str(state/"ready")).replace("/usr/sbin/ip",str(stub)).replace("i<240","i<2").replace("sleep 1","sleep 0.01")
            return subprocess.run(["bash","-c",script],text=True,capture_output=True,timeout=4)
    def test_ready_enters_correct_context(self):
        r=self.execute("ready","0204-v1.0-rc2")
        self.assertEqual(r.returncode,0,r.stderr)
        self.assertIn("LAUNCH netns exec lf0204-nacht /usr/sbin/runuser -u telegrafist",r.stdout)
        self.assertIn("LABFORGE_NOTICE=Nachtstation bereit.",r.stdout)
    def test_error_no_launch(self):
        r=self.execute("error: sudo-Clientfreigabe fehlgeschlagen")
        self.assertEqual(r.returncode,1)
        self.assertIn("sudo-Clientfreigabe fehlgeschlagen",r.stderr)
        self.assertNotIn("LAUNCH",r.stdout)
    def test_running_timeout(self):
        r=self.execute("running")
        self.assertEqual(r.returncode,1)
        self.assertIn("Setup-Zeitlimit",r.stderr)
        self.assertNotIn("LAUNCH",r.stdout)
    def test_stale_ready_rejected(self):
        r=self.execute("ready","0204-v1.0-rc1")
        self.assertEqual(r.returncode,1)
        self.assertNotIn("LAUNCH",r.stdout)
    def test_missing_status(self):
        r=self.execute(None)
        self.assertEqual(r.returncode,1)
        self.assertNotIn("LAUNCH",r.stdout)
    def test_separated_roles(self):
        self.assertIn("status_write ready",SETUP)
        self.assertIn("status_write running",SETUP)
        self.assertNotIn("enter_lab",SETUP)
        self.assertEqual(len(SCRIPT.strip().splitlines()),1)

if __name__=="__main__": unittest.main()
