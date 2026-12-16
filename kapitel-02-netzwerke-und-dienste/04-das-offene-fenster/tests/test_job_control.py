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

    def test_logged_background_http_same_terminal(self):
        for log in ("pruefdienst.log", "freigabedienst.log"):
            with self.subTest(log=log), tempfile.TemporaryDirectory() as temp:
                root=pathlib.Path(temp)
                served=root/"served"
                served.mkdir()
                (served/"status.txt").write_bytes(V.EXPECTED)
                with socket.socket() as sock:
                    sock.bind(("127.0.0.1",0)); port=sock.getsockname()[1]
                child,fd=pty.fork()
                if child==0:
                    os.chdir(temp)
                    os.execve("/bin/bash",["bash","--noprofile","--norc","-i"],
                              {"PATH":"/usr/bin:/bin","HOME":temp,"PS1":"LF0204> ","TERM":"dumb","LC_ALL":"C"})
                buf=b""
                transcript=b""
                def expect(needle,seconds=5):
                    nonlocal buf,transcript
                    deadline=time.monotonic()+seconds
                    while needle not in buf:
                        remaining=deadline-time.monotonic()
                        if remaining<=0: self.fail(f"PTY timeout {needle!r}: {buf!r}")
                        if select.select([fd],[],[],remaining)[0]:
                            new=os.read(fd,4096)
                            if not new: self.fail("PTY EOF")
                            buf+=new
                            transcript+=new
                    _,buf=buf.split(needle,1)
                def command(text):
                    os.write(fd,text.encode()+b"\n")
                try:
                    expect(b"LF0204> ")
                    command(f"python3 -u -m http.server {port} --bind 127.0.0.1 --directory served > {log} 2>&1 &")
                    expect(b"LF0204> ")
                    self.assertEqual(os.tcgetpgrp(fd),child)
                    deadline=time.monotonic()+5
                    while time.monotonic()<deadline:
                        if (root/log).exists() and b"Serving HTTP on" in (root/log).read_bytes(): break
                        time.sleep(.02)
                    else: self.fail("Server start log absent")
                    command(f"curl --noproxy '*' --max-time 3 http://127.0.0.1:{port}/status.txt")
                    expect(V.EXPECTED.strip())
                    expect(b"LF0204> ")
                    self.assertIn(b"GET /status.txt", (root/log).read_bytes())
                    self.assertNotIn(b"Serving HTTP on",transcript)
                    self.assertNotIn(b"GET /status.txt",transcript)
                    command("jobs")
                    expect(b"Running")
                    expect(b"LF0204> ")
                    command("kill %+")
                    expect(b"LF0204> ")
                    deadline=time.monotonic()+5
                    while time.monotonic()<deadline:
                        if get("127.0.0.1",port)==V.Probe(7,0,b""): break
                        time.sleep(.02)
                    else: self.fail("Listener remains after kill")
                    self.assertEqual(os.tcgetpgrp(fd),child)
                    self.assertFalse((served/log).exists())
                    command("exit")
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
                    os.close(fd)
                    if child:
                        try: os.kill(child,signal.SIGKILL)
                        except ProcessLookupError: pass
                        try: os.waitpid(child,0)
                        except ChildProcessError: pass

if __name__=="__main__": unittest.main()
