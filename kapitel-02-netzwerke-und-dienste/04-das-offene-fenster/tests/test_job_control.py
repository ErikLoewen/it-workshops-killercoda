"""Live Bash PTY + HTTP on local loopback; does not emulate Killercoda UI."""
import errno
import os
import pathlib
import pty
import select
import shlex
import signal
import socket
import tempfile
import time
import unittest
from test_verify import V
from test_http import get

class JobControlTest(unittest.TestCase):
    def test_background_foreground_interrupt(self):
        with tempfile.TemporaryDirectory() as temp:
            pathlib.Path(temp,"status.txt").write_bytes(V.EXPECTED)
            with socket.socket() as sock:
                sock.bind(("127.0.0.1",0)); port=sock.getsockname()[1]
            child,fd=pty.fork()
            if child==0:
                os.chdir(temp)
                os.execve("/bin/bash",["bash","--noprofile","--norc","-i"],
                          {"PATH":"/usr/bin:/bin","HOME":temp,"PS1":"LF0204> ","TERM":"dumb","LC_ALL":"C"})
            buf=b""
            def expect(needle,seconds=4):
                nonlocal buf
                deadline=time.monotonic()+seconds
                while needle not in buf:
                    remaining=deadline-time.monotonic()
                    if remaining<=0: self.fail(f"PTY timeout {needle!r}: {buf!r}")
                    if select.select([fd],[],[],remaining)[0]:
                        try: new=os.read(fd,4096)
                        except OSError as exc:
                            if exc.errno==errno.EIO: self.fail(f"PTY closed: {buf!r}")
                            raise
                        if not new: self.fail(f"PTY EOF: {buf!r}")
                        buf+=new
                _,buf=buf.split(needle,1)
            try:
                expect(b"LF0204> ")
                command=f"/usr/bin/python3 -m http.server {port} --bind 127.0.0.1 --directory {shlex.quote(temp)} &"
                os.write(fd,command.encode()+b"\n")
                # The prompt and start line can appear in either order; wait
                # until actual response rather than relying on terminal timing.
                expect(b"Serving HTTP on")
                self.assertEqual(get("127.0.0.1",port),V.Probe(0,200,V.EXPECTED))
                os.write(fd,b"fg\n")
                # fg echoes the original command, proving it resumed the job.
                expect(b"fg")
                expect(b"/usr/bin/python3 -m http.server")
                # Bash prints the fg command before assigning the terminal's
                # foreground process group. Wait for the actual handover.
                deadline=time.monotonic()+3
                while time.monotonic()<deadline:
                    fg_group=os.tcgetpgrp(fd)
                    if fg_group>0 and fg_group!=child: break
                    time.sleep(.02)
                else: self.fail("Foreground process group did not change")
                os.write(fd,b"\x03")
                expect(b"LF0204> ")
                self.assertEqual(get("127.0.0.1",port),V.Probe(7,0,b""))
                os.write(fd,b"exit\n")
                deadline=time.monotonic()+3
                while time.monotonic()<deadline:
                    pid,status=os.waitpid(child,os.WNOHANG)
                    if pid:
                        self.assertTrue(os.WIFEXITED(status))
                        child=0
                        break
                    time.sleep(.02)
                else: self.fail("Shell did not exit")
            finally:
                # Closing the PTY sends hangup; no global/process-name kill.
                os.close(fd)
                if child:
                    try: os.kill(child,signal.SIGKILL)
                    except ProcessLookupError: pass
                    try: os.waitpid(child,0)
                    except ChildProcessError: pass

if __name__=="__main__": unittest.main()
