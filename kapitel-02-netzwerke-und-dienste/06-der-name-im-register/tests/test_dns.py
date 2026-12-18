import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path
from common import source

class DNSConfigTests(unittest.TestCase):
    def setUp(self):
        self.config = source("DNSCONF").splitlines()

    def test_isolated_dns(self):
        for line in ("port=53", "listen-address=10.26.2.20", "bind-interfaces",
                     "no-resolv", "no-hosts", "no-poll", "local=/example/", "local-ttl=0",
                     "pid-file=/var/lib/labforge-0206/dnsmasq.pid", "user=xebico-svc", "group=xebico-svc"):
            self.assertIn(line, self.config)
        self.assertFalse(any(line.startswith(("server=", "dhcp-range=", "resolv-file=", "conf-dir=")) for line in self.config))

    def test_records(self):
        self.assertIn("host-record=hafenrelais.example,10.26.2.20", self.config)
        self.assertIn("host-record=status.xebico.example,xebico.example,10.26.2.26", self.config)

    def test_original_hosts_and_resolver(self):
        self.assertEqual(source("HOSTS").count("10.26.2.20"), 2)
        self.assertIn("nameserver 10.26.2.20", source("RESOLV"))
        self.assertEqual(sum(s.startswith("nameserver ") for s in source("RESOLV").splitlines()), 1)

    @unittest.skipUnless(shutil.which("dnsmasq"), "dnsmasq nicht installiert")
    def test_actual_dnsmasq_config_parser(self):
        with tempfile.TemporaryDirectory() as d:
            p = Path(d) / "dnsmasq.conf"
            # Parser does not start a listener; substitute the existing local user
            # only if the parser checks account presence.
            import getpass, grp, os
            data = source("DNSCONF").replace("user=xebico-svc", "user=" + getpass.getuser())
            data = data.replace("group=xebico-svc", "group=" + grp.getgrgid(os.getgid()).gr_name)
            p.write_text(data)
            subprocess.run(["dnsmasq", "--test", "--conf-file=" + str(p)], check=True,
                           timeout=5, capture_output=True)
