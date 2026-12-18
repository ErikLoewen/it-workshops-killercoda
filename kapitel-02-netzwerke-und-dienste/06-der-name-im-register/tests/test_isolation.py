import os
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from types import SimpleNamespace
from common import ROOT, SETUP, module, source

ctx = module("CONTEXT")

class IsolationTests(unittest.TestCase):
    def test_same_inode_test(self):
        with tempfile.TemporaryDirectory() as t:
            p = Path(t) / "a"
            q = Path(t) / "b"
            p.write_text("test")
            os.link(p, q)
            self.assertEqual(ctx.identity(p), ctx.identity(q))
            q.unlink()
            q.write_text("test")
            self.assertNotEqual(ctx.identity(p), ctx.identity(q))

    def test_root_context_rejected(self):
        with patch.object(ctx.os, "getuid", return_value=0), patch.object(ctx.pwd, "getpwnam", return_value=SimpleNamespace(pw_uid=1000)):
            with self.assertRaisesRegex(ValueError, "Teilnehmerbenutzer"):
                ctx.inspect_context()

    def test_wrong_namespace_rejected(self):
        with patch.object(ctx.os, "getuid", return_value=1000), patch.object(ctx.pwd, "getpwnam", return_value=SimpleNamespace(pw_uid=1000)), patch.object(ctx, "identity", side_effect=["a", "b"]):
            with self.assertRaisesRegex(ValueError, "Netzwerk-Namespace"):
                ctx.inspect_context()

    def test_protection_and_mount_guards(self):
        src = source("CONTEXT")
        self.assertIn("identity(view) != identity(source)", src)
        self.assertIn("identity(view) == original[i]", src)
        self.assertIn("os.access(path, os.W_OK)", src)
        self.assertIn("os.access(CONFIG, os.W_OK)", src)
        self.assertIn("/run/nscd/socket", src)
        self.assertIn('chown root:"$lab_user" "$config/hosts"', SETUP)
        self.assertIn('chmod 0664 "$config/hosts"', SETUP)

    def test_no_host_resolver_rewrites(self):
        # Restricted static assertion, not a live mount proof.
        for forbidden in ('> /etc/hosts', '> /etc/resolv.conf', '> /etc/nsswitch.conf',
                          'systemctl restart', 'systemctl stop', 'iptables', 'ip link add veth'):
            self.assertNotIn(forbidden, SETUP)
        self.assertIn('host_before=$(host_snapshot)', SETUP)
        self.assertIn('[[ "$(host_snapshot)" == "$host_before" ]]', SETUP)

    def test_check_runs_as_participant(self):
        verify = (ROOT / "verify.sh").read_text()
        self.assertIn('netns exec "$station" /usr/sbin/runuser -u telegrafist', verify)
        self.assertIn("context.py", verify)
        self.assertIn("check.py", verify)
        self.assertNotIn("setup.sh", verify)
