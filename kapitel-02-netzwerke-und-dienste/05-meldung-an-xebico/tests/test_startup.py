import os
from pathlib import Path
import subprocess
import tempfile
import unittest
from common import ROOT

class StartupTests(unittest.TestCase):
    def setUp(self):
        tmp=tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root=Path(tmp.name)
        self.status=self.root/"status"
        self.ready=self.root/"ready"
        self.launch=self.root/"launch"
        self.stub=self.root/"ip"
        self.stub.write_text("#!/bin/bash\n"+"printf '%s\\n' \"$@\" > "+str(self.launch)+"\n")
        self.stub.chmod(0o755)
        self.script=self.root/"foreground.sh"
        data=(ROOT/"foreground.sh").read_text().replace("/run/labforge-0205-rc2.status",str(self.status)).replace("/var/lib/labforge-0205/ready",str(self.ready)).replace("/usr/sbin/ip",str(self.stub)).replace("i<240","i<3").replace("sleep 1","sleep 0.02")
        self.script.write_text(data)
    def run_fg(self):
        return subprocess.run(["bash",str(self.script)],capture_output=True,timeout=3,text=True)
    def test_ready_enters_correct_context(self):
        self.status.write_text("ready\n"); self.ready.write_text("0205-v1.0-rc2\n")
        r=self.run_fg()
        self.assertEqual(r.returncode,0,r.stderr)
        args=self.launch.read_text().splitlines()
        self.assertEqual(args[:6],["netns","exec","lf0205-nacht","/usr/sbin/runuser","-u","telegrafist"])
        self.assertIn("HOME=/home/telegrafist",args)
        self.assertIn("/home/telegrafist/.labforge-bashrc",args)
        self.assertEqual(args[-1],"-i")
    def test_error_no_launch(self):
        self.status.write_text("error: Netz fehlt\n")
        r=self.run_fg()
        self.assertEqual(r.returncode,1)
        self.assertIn("Netz fehlt",r.stderr)
        self.assertFalse(self.launch.exists())
    def test_running_timeout(self):
        self.status.write_text("running\n")
        r=self.run_fg()
        self.assertEqual(r.returncode,1)
        self.assertIn("Setup-Zeitlimit",r.stderr)
        self.assertFalse(self.launch.exists())
    def test_stale_ready_rejected(self):
        self.status.write_text("ready\n"); self.ready.write_text("0204-v1.0-rc5\n")
        r=self.run_fg()
        self.assertEqual(r.returncode,1); self.assertFalse(self.launch.exists())
    def test_missing_status(self):
        r=self.run_fg()
        self.assertEqual(r.returncode,1); self.assertFalse(self.launch.exists())
    def test_ready_marker_missing(self):
        self.status.write_text("ready\n")
        r=self.run_fg()
        self.assertEqual(r.returncode,1); self.assertFalse(self.launch.exists())
    def test_separated_roles(self):
        setup=(ROOT/"setup.sh").read_text(); foreground=(ROOT/"foreground.sh").read_text()
        self.assertNotIn("LABFORGE_NOTICE=\"Nachtstation bereit.\"",setup)
        self.assertIn("LABFORGE_NOTICE=\"Nachtstation bereit.\"",foreground)
        self.assertIn('nohup ip netns exec "$relay" runuser -u "$svc_user"',setup)
        self.assertIn('</dev/null >"$state/xebico-server.log" 2>&1 &',setup)
        self.assertIn('useradd -r -M -U -d /nonexistent -s /usr/sbin/nologin "$svc_user"',setup)
        self.assertNotIn("/etc/sudoers",setup)
    def test_topology_addresses(self):
        s=(ROOT/"setup.sh").read_text()
        for addr in ("10.26.1.10/24","10.26.1.1/24","10.26.2.1/24","10.26.2.20/24","10.26.2.26/24"):
            self.assertIn(addr,s)
        self.assertIn('--bind 10.26.2.26 --port 4282',s)
        self.assertIn("http://10.26.2.26:4283/status",s)
    @unittest.skipIf(os.geteuid()==0,"Never execute full setup in a real local root environment")
    def test_setup_non_root_fails(self):
        r=subprocess.run(["bash",str(ROOT/"setup.sh")],capture_output=True,text=True,timeout=3)
        self.assertEqual(r.returncode,1)
        self.assertIn("root",r.stderr)
    def test_verify_without_lab_fails(self):
        # A unique temporary path proves the guard without depending on the host.
        src=(ROOT/"verify.sh").read_text().replace("/var/lib/labforge-0205",str(self.root/"missing"))
        r=subprocess.run(["bash","-c",src],capture_output=True,text=True,timeout=3)
        self.assertEqual(r.returncode,1)
        self.assertIn("Uebungsnetz nicht vorbereitet",r.stderr)
