"""Unit tests for the actual Python program embedded in verify.sh.

No real VM or network is emulated; subprocess results are controlled fixtures.
"""
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch

SRC = Path(__file__).resolve().parents[1] / "verify.sh"
CODE = SRC.read_text().split("<<'PYTHON'\n", 1)[1].rsplit("\nPYTHON", 1)[0]
ns = {"__name__": "verify_fixture"}
exec(compile(CODE, str(SRC), "exec"), ns)
FIELDS = ns["FIELDS"]
EXPECTED = dict(zip(FIELDS, ("10.26.2.26", "dach0", "10.26.1.1", "10.26.1.10", "ja", "10.26.2.99", "nein")))


def document(values=EXPECTED):
    return "\n".join(f"{key}: {value}" for key, value in values.items())


def output(returncode, stdout=""):
    return subprocess.CompletedProcess([], returncode, stdout, "")


class DocumentTests(unittest.TestCase):
    def test_correct(self):
        values, errors = ns["parse_document"](document())
        self.assertEqual(values, EXPECTED)
        self.assertFalse(errors)
        self.assertFalse(ns["compare"](values, EXPECTED))

    def test_reverse_order_crlf_whitespace(self):
        data = "\r\n".join(f" {key} :   {EXPECTED[key]}  " for key in reversed(FIELDS))
        values, errors = ns["parse_document"](data)
        self.assertEqual(values, EXPECTED)
        self.assertFalse(errors)

    def test_blank_template(self):
        values, errors = ns["parse_document"](document(dict.fromkeys(FIELDS, "")))
        self.assertEqual(len(errors), 7)

    def test_duplicate(self):
        _, errors = ns["parse_document"](document() + "\nZieladresse: 10.26.2.26")
        self.assertIn("Zieladresse: Feld mehrfach vorhanden.", errors)

    def test_missing(self):
        v = dict(EXPECTED)
        del v["Naechster Hop"]
        _, errors = ns["parse_document"](document(v))
        self.assertIn("Naechster Hop: Pflichtfeld fehlt.", errors)

    def test_wrong_values_individually(self):
        for key in FIELDS:
            with self.subTest(key=key):
                v = {**EXPECTED, key: "falsch"}
                self.assertEqual(len(ns["compare"](v, EXPECTED)), 1)
                self.assertTrue(ns["compare"](v, EXPECTED)[0].startswith(key + ":"))

    def test_wrong_but_valid_ip(self):
        v = {**EXPECTED, "Naechster Hop": "10.26.2.26"}
        self.assertIn("via", ns["compare"](v, EXPECTED)[0])

    def test_invalid_ip_variants(self):
        for ip in ("10.26.1.1/24", "10.26.1.256", "::1", "10.26.01.1"):
            with self.subTest(ip=ip):
                self.assertIn("IPv4-Adresse ohne Praefix", ns["compare"]({**EXPECTED, "Naechster Hop": ip}, EXPECTED)[0])

    def test_wrong_answer(self):
        self.assertIn("Ping-Test", ns["compare"]({**EXPECTED, "ICMP-Kontrollantwort": "ja"}, EXPECTED)[0])

    def test_read_no_write(self):
        with tempfile.TemporaryDirectory() as td:
            p = Path(td)/"test.txt"
            raw = document().encode()
            p.write_bytes(raw)
            for _ in range(2):
                self.assertEqual(ns["read_document"](str(p)), document())
                self.assertEqual(p.read_bytes(), raw)

    def test_invalid_file_kinds(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            (root/"dir").mkdir()
            (root/"large").write_bytes(b"x" * 32769)
            (root/"invalid").write_bytes(b"\xff")
            (root/"symlink").symlink_to(root/"invalid")
            os.mkfifo(root/"fifo")
            for name in ("missing", "dir", "large", "invalid", "symlink", "fifo"):
                with self.subTest(name=name):
                    with self.assertRaises(ns["DocumentError"]):
                        ns["read_document"](str(root/name))


class NetworkFixtureTests(unittest.TestCase):
    def setUp(self):
        self.which = patch("shutil.which", side_effect=lambda name, **_: "/usr/bin/" + name)
        self.which.start()
        self.addCleanup(self.which.stop)

    def route(self, address, **changes):
        return json.dumps([{"dst":address,"gateway":"10.26.1.1","dev":"dach0","prefsrc":"10.26.1.10", **changes}])

    def test_route_parser(self):
        destination = EXPECTED["Zieladresse"]
        def run(args, **kw):
            self.assertEqual(args[1:], ["-j", "-4", "route", "get", destination])
            self.assertEqual(kw["timeout"], 5)
            return output(0, self.route(destination))
        self.assertEqual(ns["route_lookup"](destination, run), ("dach0", "10.26.1.1", "10.26.1.10"))

    def test_route_invalid(self):
        cases = [output(2), output(0, "bogus"), output(0, "[]"),
                 output(0, self.route("10.26.2.99")),
                 output(0, self.route("10.26.2.26", gateway="invalid")),
                 output(0, json.dumps([{"dst":"10.26.2.26","dev":"dach0"}]))]
        for case in cases:
            with self.subTest(case=case):
                with self.assertRaises(ns["LabError"]):
                    ns["route_lookup"]("10.26.2.26", lambda *a, **k: case)

    def test_route_timeout(self):
        def run(*a, **k):
            raise subprocess.TimeoutExpired("ip", 5)
        with self.assertRaises(ns["LabError"]):
            ns["route_lookup"]("10.26.2.26", run)

    def test_ping_success_and_partial_loss(self):
        for received in (1, 2, 3):
            def run(args, **kw):
                self.assertEqual(args[1:], ["-n","-c","3","-W","1","10.26.2.26"])
                self.assertEqual(kw["timeout"],8)
                return output(0, f"3 packets transmitted, {received} received, 0% packet loss\n")
            self.assertEqual(ns["ping_answer"]("10.26.2.26", run), "ja")

    def test_no_echo_reply_with_gateway_error(self):
        result = output(1, "From 10.26.1.1 icmp_seq=1 Destination Host Unreachable\n3 packets transmitted, 0 received, +3 errors, 100% packet loss\n")
        self.assertEqual(ns["ping_answer"]("10.26.2.99", lambda *a, **k: result), "nein")

    def test_ping_invalid_cases(self):
        for result in (output(2), output(1, ""), output(0, "3 packets transmitted, 0 received"),
                       output(1,"3 packets transmitted, 1 received"), output(0,"1 packets transmitted, 1 received"),
                       output(0,"3 packets transmitted, 4 received")):
            with self.subTest(result=result):
                with self.assertRaises(ns["LabError"]):
                    ns["ping_answer"]("10.26.2.26", lambda *a, **k: result)

    def test_ping_timeout(self):
        def run(*a, **k):
            raise subprocess.TimeoutExpired("ping", 8)
        with self.assertRaises(ns["LabError"]):
            ns["ping_answer"]("10.26.2.26",run)

    def test_live_expected(self):
        r = lambda _: ("dach0","10.26.1.1","10.26.1.10")
        p = lambda target: "ja" if target == EXPECTED["Zieladresse"] else "nein"
        self.assertEqual(ns["live_expected"](r,p), EXPECTED)

    def test_runtime_values_not_hardcoded(self):
        r = lambda _: ("new0","10.26.1.2","10.26.1.12")
        p = lambda target: "ja" if target == EXPECTED["Zieladresse"] else "nein"
        expected = ns["live_expected"](r,p)
        self.assertEqual(expected["Ausgangsschnittstelle"],"new0")
        self.assertEqual(expected["Naechster Hop"],"10.26.1.2")
        self.assertEqual(expected["IPv4-Quelladresse"],"10.26.1.12")

    def test_control_bad_route(self):
        r = lambda target: ("dach0" if target == EXPECTED["Zieladresse"] else "other0","10.26.1.1","10.26.1.10")
        with self.assertRaises(ns["LabError"]):
            ns["live_expected"](r,lambda _: "ja")

    def test_broken_target_or_control(self):
        r = lambda _: ("dach0","10.26.1.1","10.26.1.10")
        for answer in ("ja","nein"):
            with self.subTest(answer=answer), self.assertRaises(ns["LabError"]):
                ns["live_expected"](r,lambda _: answer)


class VerifyMainTests(unittest.TestCase):
    def run_main(self, text):
        import contextlib
        import io
        from unittest.mock import patch
        with patch.dict(ns, {"read_document":lambda _:text,"live_expected":lambda:EXPECTED}), patch("os.getuid",return_value=1000):
            with contextlib.redirect_stdout(io.StringIO()) as buffer:
                rc = ns["main"]()
            return rc, buffer.getvalue()

    def test_positive_and_repeat(self):
        for _ in range(2):
            rc, msg = self.run_main(document())
            self.assertEqual(rc,0)
            self.assertIn("CHECK bestanden",msg)

    def test_negative(self):
        rc, msg = self.run_main(document({**EXPECTED,"ICMP-Antwort":"nein"}))
        self.assertEqual(rc,1)
        self.assertIn("ICMP-Antwort",msg)

    def test_blank(self):
        rc, msg = self.run_main("")
        self.assertEqual(rc,1)
        self.assertIn("Pflichtfeld fehlt",msg)


if __name__ == "__main__":
    unittest.main()
