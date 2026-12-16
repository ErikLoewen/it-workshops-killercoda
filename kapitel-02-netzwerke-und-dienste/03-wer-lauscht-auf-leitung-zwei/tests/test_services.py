"""Live loopback socket tests for exact service functions; not a full lab test."""
import pathlib
import socket
import threading
import types
import unittest

ROOT=pathlib.Path(__file__).resolve().parents[1]
setup=(ROOT/"setup.sh").read_text()
CODE=setup.split('cat > "$state/programs/archivdienst.py" <<\'PY\'\n',1)[1].split("\nPY\n",1)[0]
CLIENT=setup.split('cat > "$state/programs/archiv-client.py" <<\'PY\'\n',1)[1].split("\nPY\n",1)[0]
S=types.ModuleType("services")
exec(compile(CODE,"setup.sh:dienstprogramme","exec"),S.__dict__)

class ServiceTests(unittest.TestCase):
    def test_client_syntax(self):
        compile(CLIENT,"setup.sh:archiv-client","exec")
    def test_real_tcp_loopback(self):
        # Ephemeral port on loopback only; no host configuration change.
        with S.tcp_listener("127.0.0.1",0) as listener:
            listener.settimeout(2)
            with socket.create_connection(listener.getsockname(),timeout=2) as client:
                accepted,peer=listener.accept()
                worker=threading.Thread(target=S.receive,args=(accepted,),daemon=True)
                worker.start()
                client.sendall(b"lab-check")
                self.assertEqual(peer[0],"127.0.0.1")
                self.assertTrue(worker.is_alive())
                client.shutdown(socket.SHUT_WR)
                worker.join(2)
                self.assertFalse(worker.is_alive())
                self.assertEqual(client.recv(1),b"")
    def test_real_tcp_udp_shared_number(self):
        with S.tcp_listener("127.0.0.1",0) as tcp:
            port=tcp.getsockname()[1]
            with socket.socket(socket.AF_INET,socket.SOCK_DGRAM) as udp:
                udp.bind(("127.0.0.1",port))
                udp.settimeout(2)
                with socket.socket(socket.AF_INET,socket.SOCK_DGRAM) as sender:
                    sender.sendto(b"lab-check",("127.0.0.1",port))
                    payload,peer=udp.recvfrom(1024)
                    self.assertEqual(payload,b"lab-check")
                    self.assertEqual(peer[0],"127.0.0.1")

if __name__=="__main__":
    unittest.main()
