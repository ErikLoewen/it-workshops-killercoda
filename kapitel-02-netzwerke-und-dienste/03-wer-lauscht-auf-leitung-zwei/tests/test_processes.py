"""Real same-user process/socket checks; no full namespace or Killercoda test."""
import fcntl
import os
import pathlib
import pty
import re
import struct
import subprocess
import tempfile
import termios
import unittest

from test_services import CODE

ROOT = pathlib.Path(__file__).resolve().parents[1]
SETUP = (ROOT / "setup.sh").read_text()
RCFILE = SETUP.split("<<'BASHRC'\n", 1)[1].split("\nBASHRC\n", 1)[0]
HELPER = next(line for line in RCFILE.splitlines() if line.startswith("ps()"))


class ProcessTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix="labforge-process-")
        self.addCleanup(self.tmp.cleanup)
        # Match the long absolute command line used by setup, on a free port.
        script = pathlib.Path(self.tmp.name) / "programs" / "leitung-zwei.py"
        script.parent.mkdir()
        script.write_text(
            CODE.split('if __name__ == "__main__":', 1)[0]
            + '\nsock = tcp_listener("127.0.0.1", 0)\n'
            + 'print(sock.getsockname()[1], flush=True)\nserve_tcp(sock)\n'
        )
        self.process = subprocess.Popen(
            ["/usr/bin/python3", "-I", str(script)],
            stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True,
        )
        self.addCleanup(self.stop_process)
        # Bound startup and surface service errors rather than hanging.
        import select
        self.assertTrue(select.select([self.process.stdout], [], [], 5)[0])
        self.port = int(self.process.stdout.readline())
        self.script = str(script)

    def stop_process(self):
        self.process.terminate()
        try:
            self.process.wait(timeout=3)
        except subprocess.TimeoutExpired:
            self.process.kill()
            self.process.wait(timeout=3)
        self.process.stdout.close()
        self.process.stderr.close()

    def terminal(self, command, width, helper=True):
        master, slave = pty.openpty()
        try:
            fcntl.ioctl(slave, termios.TIOCSWINSZ,
                        struct.pack("HHHH", 24, width, 0, 0))
            result = subprocess.run(
                ["/bin/bash", "-c", (HELPER + "\n" if helper else "") + command],
                stdin=slave, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                env=dict(os.environ, COLUMNS=str(width)), text=True, timeout=5,
            )
            self.assertEqual(result.returncode, 0, result.stderr)
            return result.stdout
        finally:
            os.close(slave)
            os.close(master)

    def test_plain_ps_detail_truncates_long_script(self):
        output = self.terminal(f"ps -fp {self.process.pid}", 80, helper=False)
        self.assertNotIn(self.script, output)

    def test_overview_keeps_full_script_at_narrow_widths(self):
        for width in (60, 80, 120):
            with self.subTest(width=width):
                output = self.terminal("ps aux", width)
                rows = [line.split(None, 10) for line in output.splitlines()[1:]]
                row = next(r for r in rows if r[1] == str(self.process.pid))
                self.assertIn(self.script, row[10])

    def test_filtered_search_finds_python_pid(self):
        for width in (60, 80, 120):
            with self.subTest(width=width):
                output = self.terminal("ps aux | grep leitung-zwei.py", width)
                rows = [line.split(None, 10) for line in output.splitlines()]
                row = next(r for r in rows if r[1] == str(self.process.pid))
                self.assertIn(self.script, row[10])
                self.assertIn("python3", row[10])

    def test_optional_details_keep_full_script(self):
        output = self.terminal(f"ps -fp {self.process.pid}", 80)
        self.assertIn(self.script, output)

    def test_socket_and_process_pid_match(self):
        result = subprocess.run(
            ["ss", "-ltnp"], capture_output=True, text=True, timeout=5, check=True,
        )
        rows = [line for line in result.stdout.splitlines()
                if f"127.0.0.1:{self.port}" in line]
        self.assertEqual(len(rows), 1)
        self.assertIn(str(self.process.pid), re.findall(r"\bpid=(\d+)", rows[0]))
        self.assertEqual(pathlib.Path(f"/proc/{self.process.pid}").stat().st_uid,
                         os.getuid())
