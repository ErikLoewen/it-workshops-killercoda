import unittest
from common import module, source

check = module("CHECKPY")
BASE = "127.0.0.1 localhost\n10.26.1.10 nachtstation\n"
CORRECT = BASE + "10.26.2.26 status.xebico.example xebico.example\n"

class ResolutionTests(unittest.TestCase):
    def test_initial_fails(self):
        with self.assertRaisesRegex(check.AssessmentError, "status.xebico.example"):
            check.check_hosts(source("HOSTS"))

    def test_partial_fails(self):
        with self.assertRaisesRegex(check.AssessmentError, "xebico.example"):
            check.check_hosts(BASE + "10.26.2.26 status.xebico.example\n10.26.2.20 xebico.example\n")

    def test_correct_split(self):
        check.check_hosts(BASE + "10.26.2.26 status.xebico.example\n10.26.2.26 xebico.example\n")

    def test_correct_aliases(self):
        check.check_hosts(CORRECT)

    def test_overrides_removed(self):
        check.check_hosts(BASE)

    def test_one_removed(self):
        check.check_hosts(BASE + "10.26.2.26 xebico.example\n")

    def test_spacing_comments_case(self):
        check.check_hosts(BASE + "# 10.26.2.20 xebico.example\n 10.26.2.26\tXEBICO.example status.xebico.example # old\n")

    def test_wrong_extra_line(self):
        with self.assertRaises(check.AssessmentError):
            check.check_hosts(CORRECT + "10.26.2.20 xebico.example\n")

    def test_ipv6_wrong_extra_line(self):
        with self.assertRaises(check.AssessmentError):
            check.check_hosts(CORRECT + "::1 xebico.example\n")

    def test_invalid_ip(self):
        with self.assertRaisesRegex(check.AssessmentError, "Ungueltige"):
            check.check_hosts(CORRECT + "10.26.2.999 xebico.example\n")

    def test_near_name(self):
        check.check_hosts(CORRECT + "10.26.2.20 xebico.example.invalid\n")

    def test_baseline_preserved(self):
        with self.assertRaisesRegex(check.AssessmentError, "localhost"):
            check.check_hosts("10.26.1.10 nachtstation\n")

    def test_duplicate_correct(self):
        check.check_hosts(CORRECT + "10.26.2.26 xebico.example\n")
