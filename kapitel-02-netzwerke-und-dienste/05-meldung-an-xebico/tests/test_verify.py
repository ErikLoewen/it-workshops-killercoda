import unittest
from common import load_module

v=load_module("verify.sh","PYVERIFY")
SESSION="ab"*16
def fixture(**updates):
    return dict(version=v.VERSION,session=SESSION,client=v.CLIENT,auftrag=False,meldung=False,probe=False,last_error=None)|updates
class VerifyTests(unittest.TestCase):
    def test_empty(self):
        ok,msg=v.evaluate(fixture(),SESSION)
        self.assertFalse(ok); self.assertIn("/auftrag",msg)
    def test_order_only(self):
        ok,msg=v.evaluate(fixture(auftrag=True),SESSION)
        self.assertFalse(ok); self.assertIn("Meldung",msg)
    def test_probe_only(self):
        self.assertFalse(v.evaluate(fixture(probe=True),SESSION)[0])
    def test_meldung_only(self):
        self.assertFalse(v.evaluate(fixture(meldung=True),SESSION)[0])
    def test_correct(self):
        self.assertTrue(v.evaluate(fixture(auftrag=True,meldung=True),SESSION)[0])
    def test_correct_with_later_error(self):
        self.assertTrue(v.evaluate(fixture(auftrag=True,meldung=True,last_error="body"),SESSION)[0])
    def test_each_error(self):
        for error,hint in v.ERROR_HINTS.items():
            with self.subTest(error=error):
                self.assertEqual(v.evaluate(fixture(auftrag=True,last_error=error),SESSION),(False,hint))
    def test_stale_session(self):
        with self.assertRaises(v.LabError): v.evaluate(fixture(session="aa"*16),SESSION)
    def test_old_version(self):
        with self.assertRaises(v.LabError): v.evaluate(fixture(version="old"),SESSION)
    def test_other_client(self):
        with self.assertRaises(v.LabError): v.evaluate(fixture(client="10.26.2.20"),SESSION)
    def test_false_type(self):
        with self.assertRaises(v.LabError): v.evaluate(fixture(auftrag=1),SESSION)
    def test_corrupt_last_error(self):
        with self.assertRaises(v.LabError): v.evaluate(fixture(last_error=[]),SESSION)
    def test_unknown_last_error(self):
        with self.assertRaises(v.LabError): v.evaluate(fixture(last_error="fake"),SESSION)
    def test_missing_field(self):
        d=fixture(); del d["meldung"]
        with self.assertRaises(v.LabError): v.evaluate(d,SESSION)
    def test_non_object(self):
        with self.assertRaises(v.LabError): v.evaluate([],SESSION)
    def test_read_only(self):
        d=fixture(auftrag=True,meldung=True); before=d.copy()
        self.assertEqual(v.evaluate(d,SESSION),v.evaluate(d,SESSION))
        self.assertEqual(d,before)
