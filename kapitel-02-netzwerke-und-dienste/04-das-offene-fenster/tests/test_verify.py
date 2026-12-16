"""Exact embedded verifier, with controlled fixtures; no fake network claims."""
import pathlib
import subprocess
import sys
import types
import unittest

ROOT=pathlib.Path(__file__).resolve().parents[1]
CODE=(ROOT/"verify.sh").read_text().split("<<'PYTHON'\n",1)[1].rsplit("\nPYTHON",1)[0]
V=types.ModuleType("lf0204_verify")
sys.modules[V.__name__]=V
exec(compile(CODE,"verify.sh:embedded","exec"),V.__dict__)
GOOD=V.Probe(0,200,V.EXPECTED)
REFUSED=V.Probe(7,0,b"")

class StateTests(unittest.TestCase):
    def validate(self, rows=(V.ADDRESS,), local=GOOD, remote=GOOD, loop=REFUSED):
        return V.validate(lambda:list(rows),lambda url: loop if url==V.LOOP_URL else local,lambda:remote)
    def test_correct(self):
        self.validate()
    def test_missing(self):
        with self.assertRaisesRegex(V.TaskError,"kein TCP-Listener"): self.validate(rows=())
    def test_loopback(self):
        with self.assertRaisesRegex(V.TaskError,"127.0.0.1"): self.validate(rows=("127.0.0.1",))
    def test_wildcard(self):
        with self.assertRaisesRegex(V.TaskError,"0.0.0.0"): self.validate(rows=("0.0.0.0",))
    def test_ipv6_wildcard(self):
        with self.assertRaises(V.TaskError): self.validate(rows=("*",))
    def test_extra_loopback(self):
        with self.assertRaises(V.TaskError): self.validate(rows=(V.ADDRESS,"127.0.0.1"))
    def test_extra_ipv6(self):
        with self.assertRaises(V.TaskError): self.validate(rows=(V.ADDRESS,"[::]"))
    def test_duplicate(self):
        with self.assertRaises(V.TaskError): self.validate(rows=(V.ADDRESS,V.ADDRESS))
    def test_wrong_specific(self):
        with self.assertRaises(V.TaskError): self.validate(rows=("10.26.1.1",))
    def test_local_refusal(self):
        with self.assertRaisesRegex(V.TaskError,"Nachtstation"): self.validate(local=REFUSED)
    def test_remote_refusal(self):
        with self.assertRaisesRegex(V.TaskError,"Hafenrelais"): self.validate(remote=REFUSED)
    def test_remote_timeout(self):
        with self.assertRaisesRegex(V.TaskError,"curl 28"): self.validate(remote=V.Probe(28,0,b""))
    def test_not_200(self):
        for status in (301,302,404,500):
            with self.subTest(status=status),self.assertRaisesRegex(V.TaskError,str(status)):
                self.validate(remote=V.Probe(0,status,V.EXPECTED))
    def test_wrong_local_body(self):
        with self.assertRaisesRegex(V.TaskError,"Antwortinhalt"): self.validate(local=V.Probe(0,200,b"wrong"))
    def test_wrong_remote_body(self):
        with self.assertRaisesRegex(V.TaskError,"Antwortinhalt"): self.validate(remote=V.Probe(0,200,b"wrong"))
    def test_large(self):
        with self.assertRaisesRegex(V.TaskError,"Prueflimit"): self.validate(remote=V.Probe(63,200,b""))
    def test_helper_error(self):
        with self.assertRaises(V.LabError): self.validate(remote=V.Probe(65,0,b""))
    def test_loopback_unexpected(self):
        with self.assertRaisesRegex(V.TaskError,"Loopback"): self.validate(loop=GOOD)
    def test_loopback_timeout_not_passed(self):
        with self.assertRaisesRegex(V.LabError,"eindeutigen"): self.validate(loop=V.Probe(28,0,b""))
    def test_changed_during_check(self):
        rows=iter([[V.ADDRESS],[]])
        with self.assertRaisesRegex(V.TaskError,"veraendert"):
            V.validate(lambda:next(rows),lambda url:REFUSED if url==V.LOOP_URL else GOOD,lambda:GOOD)
    def test_repeated_read_only(self):
        self.validate(); self.validate()
    def test_no_http_when_listener_wrong(self):
        def forbidden(*args): self.fail("HTTP invoked despite wrong bind address")
        with self.assertRaises(V.TaskError): V.validate(lambda:["0.0.0.0"],forbidden,forbidden)

class ParseTests(unittest.TestCase):
    @staticmethod
    def result(stdout=b"",rc=0):
        return subprocess.CompletedProcess([],rc,stdout,b"")
    def test_http_ok(self):
        self.assertEqual(V.parse_probe(self.result(V.EXPECTED+b"\n200")),GOOD)
    def test_refused(self):
        self.assertEqual(V.parse_probe(self.result(b"\n000",7)),REFUSED)
    def test_missing_trailer(self):
        with self.assertRaises(V.LabError): V.parse_probe(self.result(b"sudo failed",1))
    def test_bad_trailer(self):
        with self.assertRaises(V.LabError): V.parse_probe(self.result(b"file\nxx"))
    def test_body_preserved(self):
        self.assertEqual(V.parse_probe(self.result(b"a\nb\n\n200")).body,b"a\nb\n")
    def test_ss_root_and_user(self):
        stdout=b"LISTEN 0 8 127.0.0.1:4272 0.0.0.0:*\nLISTEN 0 5 10.26.1.10:4281 0.0.0.0:*\n"
        for root in (False,True):
            with self.subTest(root=root):
                self.assertEqual(V.listeners(root,lambda *a,**k:self.result(stdout)),[V.ADDRESS])
    def test_ss_ipv6(self):
        stdout=b"LISTEN 0 5 10.26.1.10:4281 0.0.0.0:*\nLISTEN 0 5 [::]:4281 [::]:*\n"
        self.assertEqual(V.listeners(True,lambda *a,**k:self.result(stdout)),[V.ADDRESS,"[::]"])
    def test_ss_empty(self):
        self.assertEqual(V.listeners(False,lambda *a,**k:self.result()),[])
    def test_ss_bad(self):
        with self.assertRaises(V.LabError): V.listeners(True,lambda *a,**k:self.result(b"unexpected"))
    def test_ss_failure(self):
        with self.assertRaises(V.LabError): V.listeners(True,lambda *a,**k:self.result(rc=1))
    def test_timeout(self):
        def timeout(*args,**kwargs): raise subprocess.TimeoutExpired("ss",6)
        with self.assertRaises(V.LabError): V.listeners(True,timeout)
    def test_root_station_prefix(self):
        self.assertEqual(V.station_cmd(["ss"],True)[:7],["/usr/sbin/ip","netns","exec","lf0204-nacht","/usr/sbin/runuser","-u","telegrafist"])
    def test_relay_exact_url(self):
        self.assertEqual(V.relay_cmd(False),["/usr/bin/sudo","-n","--",V.HELPER,"--check",V.URL])
        self.assertEqual(V.relay_cmd(True),[V.HELPER,"--check",V.URL])
    def test_fixed_curl_safety(self):
        self.assertIn("--noproxy",V.CURL)
        self.assertIn("--max-time",V.CURL)
        self.assertIn("--max-filesize",V.CURL)
        self.assertNotIn("-L",V.CURL)
        self.assertNotIn("--location",V.CURL)

if __name__=="__main__":
    unittest.main()
