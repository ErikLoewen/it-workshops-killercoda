"""Actual HTTP requests with curl, against the code embedded in setup.sh."""
import concurrent.futures
import json
import os
from pathlib import Path
import socket
import subprocess
import sys
import tempfile
import time
import unittest
from common import heredoc, load_module

VERSION="0205-v1.0-rc1"
SESSION="ab"*16
MSG="NACHTSTATION EMPFAENGT."
REPLY=b"NACHTSTATION // MORGAN\n\nMELDUNG EMPFANGEN.\n\nBITTE BLEIBEN SIE AUF DER LEITUNG.\n"
VERIFY=load_module("verify.sh","PYVERIFY")
VERIFY.CLIENT="127.0.0.1" # explicit fixture substitution for local loopback peer

class HTTPTests(unittest.TestCase):
    def setUp(self):
        tmp=tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root=Path(tmp.name)
        self.state=self.root/"state"
        self.state.mkdir()
        self.path=self.state/"requests.json"
        self.code=self.root/"server.py"
        self.code.write_text(heredoc("setup.sh","XEBICO"))
        self.log=self.root/"server.log"
        with self.log.open("wb") as out:
            self.proc=subprocess.Popen(
                [sys.executable,"-I",str(self.code),"--bind","127.0.0.1","--port","0",
                 "--state",str(self.path),"--session",SESSION,"--client","127.0.0.1"],
                stdin=subprocess.DEVNULL,stdout=out,stderr=subprocess.STDOUT)
        self.addCleanup(self.stop)
        deadline=time.monotonic()+4
        while time.monotonic()<deadline:
            if self.proc.poll() is not None:
                self.fail(self.log.read_text())
            lines=self.log.read_text().splitlines()
            if lines and lines[0].startswith("Xebico bereit an "):
                self.port=int(lines[0].rsplit(":",1)[1])
                break
            time.sleep(.025)
        else:
            self.fail("Server readiness timeout: "+self.log.read_text())
    def stop(self):
        if self.proc.poll() is None:
            self.proc.terminate()
            try: self.proc.wait(timeout=3)
            except subprocess.TimeoutExpired:
                self.proc.kill(); self.proc.wait(timeout=3)
    def request(self,path,*opts):
        r=subprocess.run(["curl","-q","--noproxy","*","-i","--silent","--show-error",
                          "--max-time","3",*opts,"--",f"http://127.0.0.1:{self.port}{path}"],
                         capture_output=True,timeout=5)
        self.assertEqual(r.returncode,0,r.stderr)
        raw, sep, body=r.stdout.partition(b"\r\n\r\n")
        self.assertTrue(sep,r.stdout)
        lines=raw.decode("iso-8859-1").split("\r\n")
        self.assertTrue(lines[0].startswith("HTTP/1.1 "))
        code=int(lines[0].split()[1])
        headers={k.lower():v.strip() for k,v in (x.split(":",1) for x in lines[1:])}
        if "-I" not in opts:
            self.assertEqual(int(headers["content-length"]),len(body))
        self.assertEqual(headers["connection"],"close")
        self.assertEqual(headers["content-type"],"text/plain; charset=utf-8")
        return code,headers,body
    def post(self,path,body=MSG,header="Content-Type: text/plain",*args):
        return self.request(path,"-H",header,"-d",body,*args)
    def data(self):
        return json.loads(self.path.read_text())
    def passed(self):
        return VERIFY.evaluate(self.data(),SESSION)[0]
    def test_initial_state(self):
        self.assertEqual(self.data(),{"version":VERSION,"session":SESSION,"client":"127.0.0.1",
                                      "auftrag":False,"meldung":False,"probe":False,"last_error":None})
        self.assertFalse(self.passed())
        self.assertEqual(self.path.stat().st_mode & 0o777,0o644)
    def test_status_read_only(self):
        before=self.path.read_bytes()
        code, h, body=self.request("/status")
        self.assertEqual((code,body),(200,b"XEBICO // LEITUNG BEREIT\n"))
        self.assertEqual(before,self.path.read_bytes())
        self.assertFalse(self.passed())
    def test_status_verbose(self):
        r=subprocess.run(["curl","-q","--noproxy","*","-v","--max-time","3",f"http://127.0.0.1:{self.port}/status"],capture_output=True,timeout=5)
        self.assertEqual(r.returncode,0)
        self.assertIn(b"> GET /status HTTP/1.1",r.stderr)
        self.assertIn(b"< HTTP/1.1 200 OK",r.stderr)
        self.assertEqual(r.stdout,b"XEBICO // LEITUNG BEREIT\n")
    def test_closed_port(self):
        with socket.socket() as sock:
            sock.bind(("127.0.0.1",0))
            p=sock.getsockname()[1] # held bound, not listening
            r=subprocess.run(["curl","-q","--noproxy","*","-i","--max-time","3",f"http://127.0.0.1:{p}/status"],capture_output=True,timeout=5)
        self.assertEqual(r.returncode,7)
        self.assertEqual(r.stdout,b"")
    def test_unknown_path(self):
        code,_,body=self.request("/archiv")
        self.assertEqual(code,404); self.assertIn(b"RESSOURCE",body)
        self.assertEqual(self.data()["last_error"],"path")
        self.assertFalse(self.passed())
    def test_method_probe(self):
        code,h,body=self.request("/probe")
        self.assertEqual(code,405); self.assertEqual(h["allow"],"POST")
        self.assertEqual(self.data()["last_error"],"method")
        self.assertNotIn(b"MORGAN",body)
    def test_method_meldung(self):
        self.request("/auftrag")
        code,h,body=self.request("/meldung")
        self.assertEqual(code,405); self.assertEqual(h["allow"],"POST")
        self.assertFalse(self.passed())
        self.assertNotIn(b"MORGAN",body)
    def test_method_status(self):
        code,h,_=self.post("/status")
        self.assertEqual(code,405); self.assertEqual(h["allow"],"GET")
    def test_wrong_content_type(self):
        code,_,body=self.request("/probe","-d","PRUEFMELDUNG")
        self.assertEqual(code,415); self.assertIn(b"CONTENT-TYPE",body)
        self.assertEqual(self.data()["last_error"],"type")
        self.assertFalse(self.data()["probe"])
    def test_missing_content_type(self):
        self.request("/auftrag")
        code,_,_=self.request("/meldung","-H","Content-Type:","-d",MSG)
        self.assertEqual(code,415); self.assertFalse(self.passed())
    def test_wrong_charset(self):
        code,_,_=self.post("/meldung",MSG,"Content-Type: text/plain; charset=iso-8859-1")
        self.assertEqual(code,415); self.assertFalse(self.data()["meldung"])
    def test_wrong_body(self):
        self.request("/auftrag")
        code,_,body=self.post("/meldung","TEST")
        self.assertEqual(code,400); self.assertIn(b"ENTSPRICHT NICHT",body)
        self.assertEqual(self.data()["last_error"],"body")
        self.assertFalse(self.passed())
    def test_empty_body(self):
        self.request("/auftrag")
        code,_,body=self.post("/meldung","")
        self.assertEqual(code,400); self.assertIn(b"FEHLT",body)
        self.assertEqual(self.data()["last_error"],"missing")
        self.assertFalse(self.passed())
    def test_missing_content_length(self):
        code,_,_=self.request("/meldung","-X","POST","-H","Content-Type: text/plain")
        self.assertEqual(code,400); self.assertFalse(self.passed())
    def test_body_case_sensitive(self):
        self.request("/auftrag")
        code,_,_=self.post("/meldung",MSG.lower())
        self.assertEqual(code,400); self.assertFalse(self.passed())
    def test_body_whitespace_sensitive(self):
        self.request("/auftrag")
        code,_,_=self.post("/meldung"," "+MSG)
        self.assertEqual(code,400); self.assertFalse(self.passed())
    def test_size_bound(self):
        code,_,_=self.post("/meldung","x"*1025)
        self.assertEqual(code,413); self.assertFalse(self.data()["meldung"])
    def test_training_then_wrong_and_correct(self):
        code,_,body=self.post("/probe","PRUEFMELDUNG")
        self.assertEqual((code,body),(200,b"XEBICO // PRUEFMELDUNG EMPFANGEN\n"))
        self.assertTrue(self.data()["probe"]); self.assertFalse(self.passed())
        self.assertEqual(self.post("/probe","TEST")[0],400)
        self.assertEqual(self.post("/probe","PRUEFMELDUNG")[0],200)
        self.assertFalse(self.passed())
    def test_order(self):
        code,_,body=self.request("/auftrag")
        self.assertEqual(code,200)
        for expected in [b"Methode: POST",b"Ressource: /meldung",b"Content-Type: text/plain",MSG.encode()]:
            self.assertIn(expected,body)
        self.assertNotIn(b"MORGAN",body)
        self.assertTrue(self.data()["auftrag"]); self.assertFalse(self.passed())
    def test_challenge(self):
        self.request("/auftrag")
        code,_,body=self.post("/meldung")
        self.assertEqual((code,body),(200,REPLY))
        self.assertTrue(self.passed())
        before=self.path.read_bytes()
        self.assertTrue(self.passed())
        self.assertEqual(self.path.read_bytes(),before)
    def test_full_learning_path(self):
        # A fresh service, with the same API and order of actions as the lesson.
        self.assertFalse(self.passed())
        self.assertEqual(self.request("/status")[0],200)
        self.assertEqual(self.request("/archiv")[0],404)
        self.assertEqual(self.request("/probe")[0],405)
        self.assertEqual(self.request("/probe","-d","PRUEFMELDUNG")[0],415)
        self.assertEqual(self.post("/probe","PRUEFMELDUNG")[0],200)
        self.assertEqual(self.post("/probe","TEST")[0],400)
        self.assertEqual(self.post("/probe","PRUEFMELDUNG")[0],200)
        self.assertFalse(self.passed())
        self.assertEqual(self.request("/auftrag")[0],200)
        self.assertFalse(self.passed())
        self.assertEqual(self.post("/meldung","TEST")[0],400)
        self.assertFalse(self.passed())
        self.assertEqual(self.post("/meldung")[2],REPLY)
        self.assertTrue(self.passed())
    def test_alternative_long_options(self):
        self.request("/auftrag")
        code,_,body=self.request("/meldung","--request","POST","--header","content-type: TEXT/PLAIN; charset=UTF-8","--data",MSG)
        self.assertEqual((code,body),(200,REPLY)); self.assertTrue(self.passed())
    def test_alternative_lf(self):
        self.request("/auftrag")
        self.assertEqual(self.post("/meldung",MSG+"\n")[0],200)
        self.assertTrue(self.passed())
    def test_alternative_crlf(self):
        self.request("/auftrag")
        self.assertEqual(self.post("/meldung",MSG+"\r\n")[0],200)
        self.assertTrue(self.passed())
    def test_more_than_one_newline_rejected(self):
        self.request("/auftrag")
        self.assertEqual(self.post("/meldung",MSG+"\n\n")[0],400)
        self.assertFalse(self.passed())
    def test_reverse_order(self):
        self.post("/meldung")
        self.assertTrue(self.data()["meldung"])
        self.assertFalse(self.passed())
        self.request("/auftrag")
        self.assertTrue(self.passed())
    def test_later_error_not_invalidating_delivered_message(self):
        self.request("/auftrag"); self.post("/meldung")
        self.post("/meldung","FALSCH")
        self.assertTrue(self.passed())
        self.request("/auftrag")
        self.assertTrue(self.passed())
    def test_wrong_source_ignored(self):
        before=self.path.read_bytes()
        self.assertEqual(self.request("/auftrag","--interface","127.0.0.2")[0],200)
        self.assertEqual(self.request("/meldung","--interface","127.0.0.2","-H","Content-Type: text/plain","-d",MSG)[0],200)
        self.assertEqual(before,self.path.read_bytes())
    def test_forwarded_header_not_trusted(self):
        before=self.path.read_bytes()
        self.request("/auftrag","--interface","127.0.0.2","-H","X-Forwarded-For: 127.0.0.1")
        self.assertEqual(before,self.path.read_bytes())
    def test_parallel_updates(self):
        with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
            jobs=[pool.submit(self.request,"/auftrag") for _ in range(3)]
            jobs.extend(pool.submit(self.post,"/meldung") for _ in range(3))
            self.assertTrue(all(j.result()[0]==200 for j in jobs))
        self.assertTrue(self.passed())
        self.assertEqual(list(self.state.iterdir()),[self.path])
    def test_invalid_framing(self):
        with socket.create_connection(("127.0.0.1",self.port),timeout=3) as sock:
            sock.sendall(b"POST /meldung HTTP/1.1\r\nHost: local\r\nContent-Type: text/plain\r\nContent-Length: 1\r\nContent-Length: 2\r\n\r\nA")
            chunks=[]
            while True:
                data=sock.recv(4096)
                if not data: break
                chunks.append(data)
        self.assertTrue(b"".join(chunks).startswith(b"HTTP/1.1 400"))
        self.assertEqual(self.data()["last_error"],"framing")
        self.assertFalse(self.passed())
    def test_utf8_error(self):
        bad=self.root/"bad.txt"; bad.write_bytes(b"\xff")
        code,_,_=self.request("/meldung","-H","Content-Type: text/plain","--data-binary","@"+str(bad))
        self.assertEqual(code,400); self.assertFalse(self.data()["meldung"])
    @unittest.skipIf(os.geteuid()==0,"File mode negative test requires non-root local executor")
    def test_evidence_write_failure_not_success(self):
        self.request("/auftrag")
        self.state.chmod(0o555)
        try:
            self.assertEqual(self.post("/meldung")[0],500)
            self.assertFalse(self.passed())
        finally:
            self.state.chmod(0o755)
