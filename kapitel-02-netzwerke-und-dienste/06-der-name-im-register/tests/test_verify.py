import subprocess
import unittest
from unittest.mock import patch
from common import module, source

check = module("CHECKPY")
BASE = "127.0.0.1 localhost\n10.26.1.10 nachtstation\n"
CORRECT = BASE + "10.26.2.26 status.xebico.example xebico.example\n"

def completed(args, out, code=0):
    return subprocess.CompletedProcess(args, code, stdout=out, stderr="")

def good(*args):
    if args[0].endswith("dig"):
        return completed(args, "10.26.2.26\n")
    if args[0].endswith("getent"):
        return completed(args, "10.26.2.26 " + args[-1] + "\n")
    if args[0].endswith("curl"):
        body = check.STATUS if args[-1].endswith("/status") else check.REGISTER
        assert "--resolve" not in args and "--noproxy" in args
        return completed(args, body + "200 10.26.2.26")
    raise AssertionError(args)

class VerifyTests(unittest.TestCase):
    def test_positive_and_repeat(self):
        with patch.object(check, "run", side_effect=good) as run:
            check.assess(CORRECT)
            check.assess(CORRECT)
            self.assertEqual(run.call_count, 20)

    def test_overrides_removed(self):
        with patch.object(check, "run", side_effect=good):
            check.assess(BASE)

    def test_initial_negative(self):
        with patch.object(check, "run", side_effect=good) as run:
            with self.assertRaisesRegex(check.AssessmentError, "status.xebico.example"):
                check.assess(source("HOSTS"))
            self.assertTrue(all(x.args[0].endswith("dig") for x in run.call_args_list))

    def test_bad_dns(self):
        with patch.object(check, "run", side_effect=lambda *a: completed(a, "10.26.2.20\n")):
            with self.assertRaisesRegex(check.AssessmentError, "DNS-Server"):
                check.assess(CORRECT)

    def test_tcp_dns_failure(self):
        def fake(*args):
            if "+tcp" in args:
                return completed(args, "", 9)
            return good(*args)
        with patch.object(check, "run", side_effect=fake):
            with self.assertRaisesRegex(check.AssessmentError, "DNS-Server"):
                check.assess(CORRECT)

    def test_wrong_nss(self):
        def fake(*args):
            if args[0].endswith("getent"):
                return completed(args, "10.26.2.20 xebico.example\n")
            return good(*args)
        with patch.object(check, "run", side_effect=fake):
            with self.assertRaisesRegex(check.AssessmentError, "Systemaufloesung"):
                check.assess(CORRECT)

    def test_wrong_ahostsv4(self):
        def fake(*args):
            if "ahostsv4" in args:
                return completed(args, "10.26.2.20 STREAM xebico.example\n")
            return good(*args)
        with patch.object(check, "run", side_effect=fake):
            with self.assertRaisesRegex(check.AssessmentError, "IPv4-Systemaufloesung"):
                check.assess(CORRECT)

    def test_http_connection_failure(self):
        def fake(*args):
            return completed(args, "", 7) if args[0].endswith("curl") else good(*args)
        with patch.object(check, "run", side_effect=fake):
            with self.assertRaisesRegex(check.AssessmentError, "HTTP-Zugriff"):
                check.assess(CORRECT)

    def test_wrong_remote_ip(self):
        def fake(*args):
            result = good(*args)
            if args[0].endswith("curl"):
                result.stdout = result.stdout.replace("200 10.26.2.26", "200 10.26.2.20")
            return result
        with patch.object(check, "run", side_effect=fake):
            with self.assertRaisesRegex(check.AssessmentError, "Zieladresse"):
                check.assess(CORRECT)

    def test_wrong_http_status(self):
        def fake(*args):
            result = good(*args)
            if args[0].endswith("curl"):
                result.stdout = result.stdout.replace("200 10.26.2.26", "404 10.26.2.26")
            return result
        with patch.object(check, "run", side_effect=fake):
            with self.assertRaisesRegex(check.AssessmentError, "HTTP-Antwort"):
                check.assess(CORRECT)

    def test_wrong_body(self):
        def fake(*args):
            result = good(*args)
            if args[-1].endswith("/register"):
                result.stdout = "FALSCH\n200 10.26.2.26"
            return result
        with patch.object(check, "run", side_effect=fake):
            with self.assertRaisesRegex(check.AssessmentError, "HTTP-Antwort"):
                check.assess(CORRECT)
