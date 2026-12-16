"""Check the exact embedded input validator, shell syntax and sudo policy text.
A live sudo/netns test requires the disposable VM; no mocked privilege claim.
"""
import pathlib
import subprocess
import unittest

ROOT=pathlib.Path(__file__).resolve().parents[1]
SETUP=(ROOT/"setup.sh").read_text()
RELAY=SETUP.split("<<'RELAY'\n",1)[1].split("\nRELAY\n",1)[0]
LAUNCHER=SETUP.split("<<'LAUNCHER'\n",1)[1].split("\nLAUNCHER\n",1)[0]
SUDOERS=SETUP.split("<<'SUDOERS'\n",1)[1].split("\nSUDOERS\n",1)[0]
VALIDATOR=RELAY.split("validate_request() {",1)[1].split("\n}\n",1)[0]
VALIDATOR="validate_request() {"+VALIDATOR+"\n}\nvalidate_request \"$@\"\n"
TRAIN="http://10.26.1.10:4280/status.txt"
CHALLENGE="http://10.26.1.10:4281/status.txt"

class HelperTests(unittest.TestCase):
    def accept(self,*args):
        return subprocess.run(["bash","-c",VALIDATOR,"validator",*args],capture_output=True,timeout=2).returncode==0
    def test_training(self): self.assertTrue(self.accept(TRAIN))
    def test_challenge(self): self.assertTrue(self.accept(CHALLENGE))
    def test_check(self): self.assertTrue(self.accept("--check",CHALLENGE))
    def test_train_check_denied(self): self.assertFalse(self.accept("--check",TRAIN))
    def test_other_urls_denied(self):
        for url in ("http://10.26.1.10:9999/status.txt","http://127.0.0.1:4280/status.txt",
                    "https://10.26.1.10:4280/status.txt",TRAIN+"?a=b",TRAIN+"/",TRAIN+"\n",
                    "file:///etc/passwd","http://example.org/","--help","; id"):
            with self.subTest(url=url): self.assertFalse(self.accept(url))
    def test_extra_options_denied(self):
        for args in ((),("-v",TRAIN),(TRAIN,"--proxy","example.org"),("--check",CHALLENGE,"-v"),(TRAIN,CHALLENGE)):
            with self.subTest(args=args): self.assertFalse(self.accept(*args))
    def test_launcher_invalid_does_not_need_sudo(self):
        for args in ((),("http://10.26.1.10:9999/status.txt",),("--check",CHALLENGE)):
            with self.subTest(args=args):
                r=subprocess.run(["bash","-c",LAUNCHER,"launcher",*args],capture_output=True,timeout=2)
                self.assertEqual(r.returncode,64)
    def test_embedded_shell_syntax(self):
        for code in (RELAY,LAUNCHER):
            self.assertEqual(subprocess.run(["bash","-n"],input=code,text=True,capture_output=True,timeout=2).returncode,0)
    def test_sudoers_exact_command_text(self):
        line=[l for l in SUDOERS.splitlines() if not l.startswith("#")][0]
        self.assertEqual(line.count("/var/lib/labforge-0204/relay-curl"),3)
        self.assertIn("telegrafist ALL=(root) NOPASSWD: NOSETENV:",line)
        self.assertNotIn("*",line)
        self.assertNotIn("/usr/sbin/ip",line)
        self.assertNotIn("/bin/bash",line)
    def test_unprivileged_execution_and_fixed_path(self):
        self.assertIn("netns exec lf0204-hafen /usr/sbin/runuser -u telegrafist",RELAY)
        self.assertIn("/usr/bin/env -i",RELAY)
        self.assertIn("--interface 10.26.2.20",RELAY)
        self.assertIn("--noproxy '*'",RELAY)
        self.assertNotIn("eval ",RELAY)
        self.assertIn('-- "$1"',RELAY)

if __name__=="__main__": unittest.main()
