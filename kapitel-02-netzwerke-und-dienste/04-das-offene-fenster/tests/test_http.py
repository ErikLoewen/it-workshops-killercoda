"""Real Python HTTP processes, literal curl URLs, ephemeral LOOPBACK ports only.
Two loopback IPs test address-sensitive listeners, NOT the routed namespace topology.
"""
import contextlib
import pathlib
import socket
import subprocess
import tempfile
import time
import unittest
from test_verify import V

PYTHON="/usr/bin/python3"
@contextlib.contextmanager
def serve(address, content=V.EXPECTED):
    with tempfile.TemporaryDirectory() as temp:
        pathlib.Path(temp,"status.txt").write_bytes(content)
        # Test-only selection on an ephemeral port; retry if another process wins.
        with socket.socket() as sock:
            sock.bind((address,0)); port=sock.getsockname()[1]
        child=subprocess.Popen([PYTHON,"-u","-m","http.server",str(port),"--bind",address,"--directory",temp],
            stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        try:
            until=time.monotonic()+3
            while time.monotonic()<until:
                if child.poll() is not None: raise RuntimeError("Test server exited")
                try:
                    with socket.create_connection((address,port),timeout=.2): break
                except OSError: time.sleep(.04)
            else: raise RuntimeError("Test server not ready")
            yield port
        finally:
            child.terminate()
            try: child.wait(timeout=2)
            except subprocess.TimeoutExpired: child.kill(); child.wait()

def get(address,port,file="status.txt"):
    return V.probe([*V.ENV,*V.CURL,f"http://{address}:{port}/{file}"])

class LiveHTTPTests(unittest.TestCase):
    def test_loopback_bind(self):
        with serve("127.0.0.1") as port:
            self.assertEqual(get("127.0.0.1",port),V.Probe(0,200,V.EXPECTED))
            self.assertEqual(get("127.0.0.2",port),V.Probe(7,0,b""))
    def test_other_specific_bind(self):
        with serve("127.0.0.2") as port:
            self.assertEqual(get("127.0.0.2",port),V.Probe(0,200,V.EXPECTED))
            self.assertEqual(get("127.0.0.1",port),V.Probe(7,0,b""))
    def test_wrong_resource(self):
        with serve("127.0.0.1") as port:
            self.assertEqual(get("127.0.0.1",port,"missing.txt").status,404)
    def test_wrong_body(self):
        with serve("127.0.0.1",b"WRONG\n") as port:
            with self.assertRaises(V.TaskError): V.require_response(get("127.0.0.1",port),"Test")
    def test_repeated(self):
        with serve("127.0.0.1") as port:
            self.assertEqual(get("127.0.0.1",port),get("127.0.0.1",port))

if __name__=="__main__": unittest.main()
