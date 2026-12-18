import shutil
import subprocess
import threading
import unittest
from common import module

server_mod = module("HTTPPY")
check_mod = module("CHECKPY")

@unittest.skipUnless(shutil.which("curl"), "curl fehlt")
class HTTPTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.server = server_mod.Server(("127.0.0.1", 0), server_mod.Handler)
        cls.thread = threading.Thread(target=cls.server.serve_forever, daemon=True)
        cls.thread.start()

    @classmethod
    def tearDownClass(cls):
        cls.server.shutdown()
        cls.server.server_close()
        cls.thread.join(timeout=3)

    def request(self, name, path, *args):
        port = self.server.server_address[1]
        # Real HTTP requests on a temporary loopback port. --resolve is
        # deliberately used only here, not in the Lab CHECK.
        result = subprocess.run(["curl", "-q", "--noproxy", "*", "--max-time", "3", "-sS",
                                 "--resolve", f"{name}:{port}:127.0.0.1", *args,
                                 "-w", "%{http_code} %{remote_ip}", f"http://{name}:{port}{path}"],
                                capture_output=True, text=True, timeout=5, check=True)
        return result.stdout

    def test_status(self):
        self.assertEqual(self.request("status.xebico.example", "/status"), check_mod.STATUS + "200 127.0.0.1")

    def test_register(self):
        self.assertEqual(self.request("xebico.example", "/register"), check_mod.REGISTER + "200 127.0.0.1")

    def test_unknown_resource(self):
        self.assertEqual(self.request("xebico.example", "/archiv"), "RESSOURCE NICHT GEFUNDEN\n404 127.0.0.1")

    def test_wrong_method(self):
        self.assertEqual(self.request("xebico.example", "/register", "-X", "POST"), "METHODE NICHT ERLAUBT\n405 127.0.0.1")

    def test_no_mutating_state(self):
        first = self.request("xebico.example", "/register")
        self.request("xebico.example", "/status")
        self.assertEqual(first, self.request("xebico.example", "/register"))
