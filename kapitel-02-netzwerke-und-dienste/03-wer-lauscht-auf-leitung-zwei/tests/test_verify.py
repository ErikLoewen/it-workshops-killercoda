"""Tests for the exact embedded verifier; ss data in these tests are fixtures."""
import os
import pathlib
import tempfile
import types
import unittest
import subprocess

ROOT = pathlib.Path(__file__).resolve().parents[1]
CODE = (ROOT / "verify.sh").read_text().split("<<'PYTHON'\n", 1)[1].rsplit("\nPYTHON", 1)[0]
V = types.ModuleType("verifier")
exec(compile(CODE, "verify.sh:embedded", "exec"), V.__dict__)
PID = 2468
ADDRESS = "127.0.0.1:4272"
LISTENER = ["LISTEN", "0", "8", ADDRESS, "0.0.0.0:*", f'users:(("python3",pid={PID},fd=3))']
ARCHIVE = ["LISTEN", "0", "8", "10.26.1.10:4101", "0.0.0.0:*", 'users:(("python3",pid=128,fd=3))']
ARCHIVE_CONN = ["ESTAB", "0", "0", "10.26.1.10:4101", "10.26.2.20:51234", 'users:(("python3",pid=128,fd=4))']
TARGET_CONN = ["ESTAB", "0", "0", ADDRESS, "127.0.0.1:51234", f'users:(("python3",pid={PID},fd=4))']
EXPECTED = dict(zip(V.FIELDS, ("leitung-zwei.py", "tcp", "127.0.0.1", "4272", str(PID), "nein")))

def rows_for(listeners=None, tcp=None):
    if listeners is None:
        listeners = [ARCHIVE, LISTENER]
    if tcp is None:
        tcp = [ARCHIVE, LISTENER, ARCHIVE_CONN]
    return lambda flag: listeners if flag == "-ltnp" else tcp

def format_doc(values=EXPECTED):
    return "\n".join(f"{key}: {value}" for key, value in values.items())

class LiveTests(unittest.TestCase):
    def live(self, listeners=None, tcp=None):
        return V.live_expected(rows_for(listeners,tcp), lambda pid: pid == PID)
    def test_correct(self):
        self.assertEqual(self.live(), EXPECTED)
    def test_other_established_ignored(self):
        self.assertEqual(self.live()["TCP-Verbindung (ESTAB)"], "nein")
    def test_target_established(self):
        self.assertEqual(self.live(tcp=[LISTENER,TARGET_CONN])["TCP-Verbindung (ESTAB)"], "ja")
    def test_other_address_same_port(self):
        other = TARGET_CONN.copy(); other[3] = "10.26.1.10:4272"
        self.assertEqual(self.live(tcp=[LISTENER,other])["TCP-Verbindung (ESTAB)"], "nein")
    def test_other_state_not_established(self):
        conn = TARGET_CONN.copy();conn[0]="CLOSE-WAIT"
        self.assertEqual(self.live(tcp=[LISTENER,conn])["TCP-Verbindung (ESTAB)"],"nein")
    def test_missing(self):
        with self.assertRaises(V.LabError): self.live(listeners=[ARCHIVE])
    def test_wrong_owner(self):
        row=LISTENER.copy();row[5]=ARCHIVE[5]
        with self.assertRaises(V.LabError): self.live(listeners=[row])
    def test_missing_process_info(self):
        with self.assertRaises(V.LabError): self.live(listeners=[LISTENER[:5]])
    def test_duplicate_listener(self):
        with self.assertRaises(V.LabError): self.live(listeners=[LISTENER,LISTENER])
    def test_wrong_local_address(self):
        row=LISTENER.copy();row[3]="10.26.1.10:4272"
        with self.assertRaises(V.LabError): self.live(listeners=[row])
    def test_wrong_port(self):
        row=LISTENER.copy();row[3]="127.0.0.1:4273"
        with self.assertRaises(V.LabError): self.live(listeners=[row])
    def test_changed_during_check(self):
        with self.assertRaises(V.LabError): self.live(tcp=[ARCHIVE])
    def test_dynamic_pid(self):
        row=LISTENER.copy();row[5]=row[5].replace(str(PID),"7890")
        expected=V.live_expected(rows_for([row],[row]),lambda pid: pid==7890)
        self.assertEqual(expected["PID"],"7890")
    def test_duplicate_pid_in_one_socket(self):
        row=LISTENER.copy();row[5]+=f",pid={PID}"
        self.assertEqual(self.live([row],[row]),EXPECTED)
    def test_ss_parser(self):
        stdout=" ".join(LISTENER)+"\n"+" ".join(ARCHIVE)+"\n"
        run=lambda *a,**k: subprocess.CompletedProcess(a,0,stdout,"")
        self.assertEqual(V.socket_rows("-ltnp",run),[LISTENER,ARCHIVE])
    def test_ss_failure(self):
        run=lambda *a,**k: subprocess.CompletedProcess(a,1,"","failed")
        with self.assertRaises(V.LabError): V.socket_rows("-ltnp",run)
    def test_ss_malformed(self):
        run=lambda *a,**k: subprocess.CompletedProcess(a,0,"unexpected","")
        with self.assertRaises(V.LabError): V.socket_rows("-ltnp",run)
    def test_ss_timeout(self):
        def run(*a,**k): raise subprocess.TimeoutExpired("ss",5)
        with self.assertRaises(V.LabError): V.socket_rows("-ltnp",run)

class DocumentTests(unittest.TestCase):
    def test_complete(self):
        self.assertEqual(V.parse_document(format_doc()),(EXPECTED,[]))
    def test_order_and_whitespace(self):
        self.assertEqual(V.parse_document("\n".join(f" {k} : {EXPECTED[k]} " for k in reversed(V.FIELDS))),(EXPECTED,[]))
    def test_empty(self):
        self.assertEqual(len(V.parse_document("")[1]),6)
    def test_missing(self):
        self.assertIn("PID: Pflichtfeld fehlt.",V.parse_document(format_doc({k:v for k,v in EXPECTED.items() if k!="PID"}))[1])
    def test_blank(self):
        self.assertIn("PID: Wert fehlt.",V.parse_document(format_doc(dict(EXPECTED, PID="")))[1])
    def test_duplicate(self):
        self.assertIn("PID: Feld mehrfach vorhanden.",V.parse_document(format_doc()+"\nPID: 1")[1])
    def test_correct_compare(self):
        self.assertEqual(V.compare(EXPECTED,EXPECTED),[])
    def test_all_wrong_individual(self):
        for key in V.FIELDS:
            with self.subTest(key=key):
                altered=EXPECTED.copy();altered[key]="wrong"
                errors=V.compare(altered,EXPECTED)
                self.assertEqual(len(errors),1)
                self.assertTrue(errors[0].startswith(key+":"))
    def test_invalid_connection(self):
        d=EXPECTED.copy();d["TCP-Verbindung (ESTAB)"]="maybe"
        self.assertIn("Nur ja oder nein",V.compare(d,EXPECTED)[0])
    def test_alternate_connection(self):
        d=EXPECTED.copy();d["TCP-Verbindung (ESTAB)"]="ja"
        self.assertEqual(V.compare(d,d),[])
    def test_regular_and_no_change(self):
        with tempfile.TemporaryDirectory() as tmp:
            p=pathlib.Path(tmp)/"doc"
            p.write_text(format_doc())
            before=p.read_bytes()
            for _ in range(2):
                self.assertEqual(V.read_document(p),format_doc())
            self.assertEqual(p.read_bytes(),before)
    def test_missing_file(self):
        with tempfile.TemporaryDirectory() as tmp:
            with self.assertRaises(V.DocumentError): V.read_document(pathlib.Path(tmp)/"missing")
    def test_directory(self):
        with tempfile.TemporaryDirectory() as tmp:
            with self.assertRaises(V.DocumentError): V.read_document(tmp)
    def test_symlink(self):
        with tempfile.TemporaryDirectory() as tmp:
            p=pathlib.Path(tmp)/"link";p.symlink_to("/etc/passwd")
            with self.assertRaises(V.DocumentError): V.read_document(p)
    def test_fifo(self):
        with tempfile.TemporaryDirectory() as tmp:
            p=pathlib.Path(tmp)/"fifo";os.mkfifo(p)
            with self.assertRaises(V.DocumentError): V.read_document(p)
    def test_oversize(self):
        with tempfile.TemporaryDirectory() as tmp:
            p=pathlib.Path(tmp)/"doc";p.write_bytes(b"x"*(V.LIMIT+1))
            with self.assertRaises(V.DocumentError): V.read_document(p)
    def test_encoding(self):
        with tempfile.TemporaryDirectory() as tmp:
            p=pathlib.Path(tmp)/"doc";p.write_bytes(b"\xff")
            with self.assertRaises(V.DocumentError): V.read_document(p)

if __name__=="__main__":
    unittest.main()
