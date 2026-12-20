"""Static and unprivileged functional tests. No host configuration changes."""
import importlib.util
import json
import os
from pathlib import Path
import re
import socket
import subprocess
import sys
import tempfile
import time
from types import SimpleNamespace
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
SETUP = (ROOT / "setup.sh").read_text()
SOURCES = {name: body+"\n" for name, tag, body in re.findall(
    r'''cat > "\$state/programs/([^"]+\.py)" <<'([A-Z]+)'\n(.*?)\n\2\n''', SETUP, re.S)}

def load_module(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[name] = module
    spec.loader.exec_module(module)
    return module

def cfg(port, host="xebico.example"):
    return f"UPSTREAM_HOST={host}\nUPSTREAM_PORT={port}\n"

class Package(unittest.TestCase):
    def test_index(self):
        index = json.loads((ROOT / "index.json").read_text())
        self.assertEqual(index["backend"], {"imageid": "ubuntu"})
        d = index["details"]
        self.assertEqual(len(d["steps"]), 5)
        for part in [d["intro"], *d["steps"], d["finish"]]:
            for key in ("text", "background", "foreground", "verify"):
                if key in part:
                    self.assertTrue((ROOT / part[key]).is_file(), part[key])
        self.assertEqual([x.get("verify") for x in d["steps"] if "verify" in x], ["verify.sh"])

    def test_bash_syntax(self):
        for sh in ROOT.rglob("*.sh"):
            self.assertTrue(os.access(sh, os.X_OK), sh)
            subprocess.run(["bash", "-n", str(sh)], check=True)

    def test_runtime_sources(self):
        self.assertEqual(set(SOURCES), {"context.py", "dienst.py", "check.py", "xebico-server.py", "leitung-zwei.py"})
        for name, body in SOURCES.items():
            compile(body, name, "exec")

    def test_story_and_hints(self):
        challenge = (ROOT / "challenge.md").read_text()
        self.assertGreaterEqual(challenge.count("<details>"), 4)
        self.assertEqual(challenge.count("<details>"), challenge.count("</details>"))
        for path in [*ROOT.glob("step*.md"), ROOT/"intro.md", ROOT/"challenge.md", ROOT/"finish.md"]:
            text = path.read_text()
            self.assertNotIn("FLAG{", text)
            self.assertNotIn("DER BERICHT IST RICHTIG.", text)

    def test_image_assets(self):
        expected = {
            "intro.md": ["0207-01-nachtzentrale.webp"],
            "step1-die-verbindung.md": ["0207-02-verbindungspruefung.webp"],
            "step2-dienststatus.md": ["0207-03-pruefdienst.webp", "0207-04-dienstdiagnose.webp"],
            "step3-konfiguration-reparieren.md": [],
            "step4-dienst-und-funktion.md": ["0207-06-http-bad-gateway.webp"],
            "challenge.md": ["0207-07-vor-dem-empfang.webp"],
            "finish.md": ["0207-08-morgans-nachricht.webp"],
        }
        seen = set()
        for filename, names in expected.items():
            text = (ROOT / filename).read_text()
            refs = re.findall(r"!\[([^\]]*)\]\(([^)]+)\)", text)
            self.assertEqual(len(refs), text.count("!["), filename)
            self.assertEqual([url for alt, url in refs], ["./assets/" + n for n in names])
            for alt, url in refs:
                self.assertTrue(alt.strip(), filename)
                asset = ROOT / url
                self.assertTrue(asset.is_file(), url)
                header = asset.read_bytes()[:12]
                self.assertEqual(header[:4], b"RIFF")
                self.assertEqual(header[8:12], b"WEBP")
                seen.add(asset.name)
        self.assertEqual(seen, {p.name for p in (ROOT / "assets").glob("*.webp")})
        self.assertEqual(len(seen), 7)

    def test_no_browser_links_for_lab_http(self):
        # Remove fenced code blocks and inline code; no bare HTTP URL in prose.
        for path in [*ROOT.glob("step*.md"), ROOT/"intro.md", ROOT/"challenge.md", ROOT/"finish.md"]:
            text = path.read_text()
            prose = re.sub(r"```[^\n]*\n.*?```", "", text, flags=re.S)
            prose = re.sub(r"`[^`\n]+`", "", prose)
            self.assertNotRegex(prose, r"https?://", path.name)

    def test_isolation_inherited(self):
        for needle in ('lf0207-nacht', 'lf0207-dach', 'lf0207-hafen',
                       'host_snapshot', 'ip netns exec', '10.26.2.26 status.xebico.example',
                       '10.26.2.26 xebico.example', 'user=xebico-svc',
                       'chmod 0644 "$config/hosts"', 'no-resolv', 'no-hosts',
                       '10.26.2.20:4282/status', 'host-inodes', 'hosts.expected'):
            self.assertIn(needle, SETUP)
        self.assertNotIn('chmod 0664 "$config/hosts"', SETUP)
        self.assertNotIn('sudoers.d/', SETUP)
        self.assertIn('if not os.path.samestat((proc / "root/etc" / filename)', SOURCES["dienst.py"])
        self.assertIn('if active_pid(name) is None:', SOURCES["dienst.py"])
        self.assertIn('signal.pidfd_send_signal', SOURCES["dienst.py"])
        self.assertIn('read_config(name)  # Do not stop a running service', SOURCES["dienst.py"])

    def test_versions(self):
        for name in ("setup.sh", "foreground.sh", "verify.sh"):
            text = (ROOT / name).read_text()
            self.assertIn("0207-v1.0-rc1", text)
            self.assertNotIn("0206-", text)

    def test_no_repair_in_assessment(self):
        check = SOURCES["check.py"]
        for needle in ('dienst.start(', 'dienst.stop(', 'dienst.atomic_json(', 'write_text(', 'restart('):
            self.assertNotIn(needle, check)
        self.assertIn('dienst.active_pid("nachtzentrale")', check)
        self.assertIn('/nachricht', check)

class Config(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp = tempfile.TemporaryDirectory()
        path = Path(cls.temp.name)
        (path/"dienste").mkdir()
        (path/"dienst.py").write_text(SOURCES["dienst.py"])
        cls.module = load_module("config_test", path/"dienst.py")
        cls.module.ROOT = path

    @classmethod
    def tearDownClass(cls):
        cls.temp.cleanup()

    def parse(self, text):
        self.module.config_path("nachtzentrale").write_text(text)
        return self.module.read_config("nachtzentrale")

    def test_valid(self):
        self.assertEqual(self.parse(cfg(4282)), ("xebico.example", 4282))

    def test_wrong_but_formally_valid(self):
        self.assertEqual(self.parse(cfg(4283)), ("xebico.example", 4283))

    def test_comments_spaces_order(self):
        self.assertEqual(self.parse("# comment\n UPSTREAM_PORT = 4282  # ok\nUPSTREAM_HOST=xebico.example\n"),
                         ("xebico.example", 4282))

    def test_nonnumeric(self):
        with self.assertRaisesRegex(self.module.LabError, "muss eine Zahl"):
            self.parse(cfg("abc"))

    def test_range(self):
        for port in (0, 65536, 99999):
            with self.subTest(port=port), self.assertRaises(self.module.LabError):
                self.parse(cfg(port))

    def test_disallowed_destination(self):
        for text in (cfg(4282, "example.org"), cfg(80)):
            with self.subTest(text=text), self.assertRaises(self.module.LabError):
                self.parse(text)

    def test_missing(self):
        with self.assertRaises(self.module.LabError):
            self.parse("UPSTREAM_PORT=4282\n")

    def test_duplicate_and_unknown(self):
        for text in (cfg(4282)+"UPSTREAM_PORT=4282\n", cfg(4282)+"COMMAND=bad\n"):
            with self.subTest(text=text), self.assertRaises(self.module.LabError):
                self.parse(text)

    def test_oversize(self):
        with self.assertRaises(self.module.LabError):
            self.parse("#" * 8193)

def reserve():
    s = socket.socket()
    s.bind(("127.0.0.1", 0))
    return s

class Lifecycle(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.path = Path(self.tmp.name)
        for name in ("dienste", "protokolle", "laufzeit"):
            (self.path/name).mkdir()
        reservations = [reserve() for _ in range(4)]
        self.practice, self.central, self.up, self.bad = [s.getsockname()[1] for s in reservations]
        self.bad_socket = reservations[3]  # dedicated bound but not listening
        self.addCleanup(self.bad_socket.close)
        for s in reservations[:3]:
            s.close()
        # Explicit test seam: only lab paths, endpoint literals, and preflight are replaced.
        source = SOURCES["dienst.py"].replace('ROOT = Path("/home/telegrafist/nachtstation")', f"ROOT = Path({str(self.path)!r})")
        source = source.replace('PORTS = {"pruefdienst": 4280, "nachtzentrale": 4281}',
                                f'PORTS = {{"pruefdienst": {self.practice}, "nachtzentrale": {self.central}}}')
        source = source.replace('UPSTREAM = "xebico.example"', 'UPSTREAM = "127.0.0.1"')
        source = source.replace('if port not in (4282, 4283):', f'if port not in ({self.up}, {self.bad}):')
        (self.path/"dienst.py").write_text(source)
        (self.path/"context.py").write_text("def inspect_context(): pass\n")
        (self.path/"xebico-server.py").write_text(SOURCES["xebico-server.py"])
        self.remote = subprocess.Popen(["/usr/bin/python3", "-I", str(self.path/"xebico-server.py"),
                                        "--bind", "127.0.0.1", "--port", str(self.up)],
                                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        self.addCleanup(self.remote_cleanup)
        self.addCleanup(self.services_cleanup)
        for _ in range(40):
            if self.http(self.up)[0] == 200:
                break
            time.sleep(.05)
        else:
            self.fail("Remote test app did not start")

    def remote_cleanup(self):
        if self.remote.poll() is None:
            self.remote.terminate()
            self.remote.wait(timeout=3)

    def services_cleanup(self):
        for name in ("pruefdienst", "nachtzentrale"):
            self.ctl(name, "stop")

    def ctl(self, name, action):
        return subprocess.run(["/usr/bin/python3", "-I", str(self.path/"dienst.py"), name, action],
                              capture_output=True, text=True, timeout=9)

    def config(self, name, port):
        (self.path/"dienste"/(name+".conf")).write_text(cfg(port, "127.0.0.1"))

    def http(self, port, path="/status"):
        result = subprocess.run(["/usr/bin/curl", "-q", "--noproxy", "*", "--connect-timeout", "1",
                                 "--max-time", "2", "-sS", "-w", "%{http_code}", f"http://127.0.0.1:{port}{path}"],
                                capture_output=True, text=True, timeout=3)
        return int(result.stdout[-3:]) if result.stdout[-3:].isdigit() else 0, result.stdout[:-3]

    def test_invalid_start_no_listener_and_log(self):
        self.config("pruefdienst", "abc")
        self.assertEqual(self.ctl("pruefdienst", "check-config").returncode, 1)
        self.assertEqual(self.ctl("pruefdienst", "start").returncode, 1)
        self.assertIn("Prozess: nicht aktiv", self.ctl("pruefdienst", "status").stdout)
        self.assertIn("fehlgeschlagen", self.ctl("pruefdienst", "status").stdout)
        self.assertIn("UPSTREAM_PORT muss eine Zahl sein", (self.path/"protokolle/pruefdienst.log").read_text())
        self.assertEqual(self.http(self.practice)[0], 0)

    def test_corrected_practice_stops_and_restarts(self):
        self.config("pruefdienst", self.up)
        self.assertEqual(self.ctl("pruefdienst", "check-config").returncode, 0)
        self.assertEqual(self.http(self.practice)[0], 0)
        result = self.ctl("pruefdienst", "start")
        self.assertEqual(result.returncode, 0, result.stdout+result.stderr)
        self.assertIn("Prozess: aktiv", self.ctl("pruefdienst", "status").stdout)
        self.assertEqual(self.http(self.practice), (200, "XEBICO // LEITUNG BEREIT\n"))
        self.assertEqual(self.http(self.practice, "/nachricht")[0], 404)
        self.assertEqual(self.ctl("pruefdienst", "stop").returncode, 0)
        self.assertIn("kontrolliert gestoppt", self.ctl("pruefdienst", "status").stdout)
        self.assertEqual(self.http(self.practice)[0], 0)
        self.assertEqual(self.ctl("pruefdienst", "start").returncode, 0)
        self.assertEqual(self.http(self.practice)[0], 200)

    def test_central_actual_error_then_recovery_and_message(self):
        self.config("nachtzentrale", self.bad)
        self.assertEqual(self.ctl("nachtzentrale", "check-config").returncode, 0)
        result = self.ctl("nachtzentrale", "start")
        self.assertEqual(result.returncode, 0, result.stdout+result.stderr)
        self.assertIn("Prozess: aktiv", self.ctl("nachtzentrale", "status").stdout)
        self.assertEqual(self.http(self.central)[0], 502)
        self.assertIn(f":{self.bad}/status", (self.path/"protokolle/nachtzentrale.log").read_text())
        self.assertEqual(self.http(self.up)[0], 200)
        self.config("nachtzentrale", self.up)
        self.assertEqual(self.ctl("nachtzentrale", "check-config").returncode, 0)
        self.assertEqual(self.http(self.central)[0], 502)  # saved file not applied
        self.assertEqual(self.ctl("nachtzentrale", "restart").returncode, 0)
        self.assertEqual(self.http(self.central), (200, "XEBICO // LEITUNG BEREIT\n"))
        self.assertEqual(self.http(self.central, "/nachricht"), self.http(self.up, "/nachricht"))
        self.assertIn("DER BERICHT IST RICHTIG.", self.http(self.central, "/nachricht")[1])

    def test_invalid_restart_keeps_running_process(self):
        self.config("nachtzentrale", self.up)
        self.assertEqual(self.ctl("nachtzentrale", "start").returncode, 0)
        before = self.ctl("nachtzentrale", "status").stdout
        self.config("nachtzentrale", "abc")
        self.assertEqual(self.ctl("nachtzentrale", "restart").returncode, 1)
        self.assertEqual(self.ctl("nachtzentrale", "status").stdout, before)
        self.assertEqual(self.http(self.central)[0], 200)

    def test_stale_pid_never_signals_unrelated_process(self):
        self.config("nachtzentrale", self.up)
        (self.path/"laufzeit/nachtzentrale.pid.json").write_text(json.dumps({"pid": self.remote.pid, "starttime": "123"}))
        self.assertIn("Prozess: nicht aktiv", self.ctl("nachtzentrale", "status").stdout)
        self.assertEqual(self.ctl("nachtzentrale", "stop").returncode, 0)
        self.assertIsNone(self.remote.poll())
        self.assertEqual(self.http(self.up)[0], 200)

class Check(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory()
        path = Path(cls.tmp.name)
        for name in ("check.py", "dienst.py"):
            (path/name).write_text(SOURCES[name])
        (path/"context.py").write_text("def inspect_context(): pass\n")
        cls.module = load_module("check_test", path/"check.py")

    @classmethod
    def tearDownClass(cls):
        cls.tmp.cleanup()

    def setUp(self):
        self.success = True
        self.names = True
        self.listener = True
        self.receiver = True
        self.direct = True
        self.message = True
        def run(*args):
            tool = Path(args[0]).name
            if tool == "dig":
                return SimpleNamespace(returncode=0, stdout="10.26.2.26\n")
            if tool == "getent":
                return SimpleNamespace(returncode=0, stdout=("10.26.2.26" if self.names else "10.26.2.20")+" STREAM name\n")
            if tool == "ss":
                s = ""
                if self.receiver:
                    s += "LISTEN 0 8 127.0.0.1:4272 0.0.0.0:* users:((\"python3\",pid=10,fd=3))\n"
                if self.listener:
                    s += "LISTEN 0 8 127.0.0.1:4281 0.0.0.0:* users:((\"python3\",pid=123,fd=3))\n"
                return SimpleNamespace(returncode=0, stdout=s)
            raise AssertionError(args)
        def http(url, peer, expected):
            if "4282" in url:
                return self.direct
            if "/nachricht" in url:
                return self.message
            return self.success
        for target, arg in [("run", run), ("http", http)]:
            p = patch.object(self.module, target, arg)
            p.start()
            self.addCleanup(p.stop)
        self.config = patch.object(self.module.dienst, "read_config", return_value=("xebico.example", 4282)).start()
        self.pid = patch.object(self.module.dienst, "active_pid", return_value=123).start()
        self.addCleanup(patch.stopall)

    def test_positive_repeated(self):
        self.module.assess()
        self.module.assess()

    def test_wrong_port(self):
        self.config.return_value = ("xebico.example", 4283)
        with self.assertRaisesRegex(self.module.AssessmentError, "Ziel"):
            self.module.assess()

    def test_process_missing(self):
        self.pid.return_value = None
        with self.assertRaisesRegex(self.module.AssessmentError, "nicht aktiv"):
            self.module.assess()

    def test_listener_missing(self):
        self.listener = False
        with self.assertRaisesRegex(self.module.AssessmentError, "lauscht"):
            self.module.assess()

    def test_status_not_applied(self):
        self.success = False
        with self.assertRaisesRegex(self.module.AssessmentError, "Status"):
            self.module.assess()

    def test_message_invalid(self):
        self.message = False
        with self.assertRaisesRegex(self.module.AssessmentError, "Nachrichtenabruf"):
            self.module.assess()

    def test_name_invalid(self):
        self.names = False
        with self.assertRaisesRegex(self.module.AssessmentError, "Namensaufloesung"):
            self.module.assess()

    def test_receiver_missing(self):
        self.receiver = False
        with self.assertRaisesRegex(self.module.AssessmentError, "Leitung Zwei"):
            self.module.assess()

    def test_direct_unavailable(self):
        self.direct = False
        with self.assertRaisesRegex(self.module.AssessmentError, "Direkte Gegenstelle"):
            self.module.assess()

if __name__ == "__main__":
    unittest.main(verbosity=2)
