"""Regression tests for the actual package validator, without creating pictures."""
import pathlib
import re
import shutil
import subprocess
import tempfile
import unittest

ROOT=pathlib.Path(__file__).resolve().parents[1]
class ValidatorTests(unittest.TestCase):
    def validate(self, change=None):
        with tempfile.TemporaryDirectory() as temp:
            path=pathlib.Path(temp)/"scenario"
            shutil.copytree(ROOT,path,ignore=shutil.ignore_patterns("__pycache__"))
            if change:
                # The negative fixtures are explicitly bildlos, also after
                # later integration of the real seven assets.
                for asset in (path/"assets").iterdir():
                    if asset.is_file(): asset.unlink()
                for md in path.glob("*.md"):
                    md.write_text(re.sub(r"!\[[^\]]*\]\([^)]+\)", "", md.read_text()))
                change(path)
            return subprocess.run(["bash","validate-package.sh","--static-only"],cwd=path,capture_output=True,text=True,timeout=10)
    @staticmethod
    def append(path,line):
        with (path/"intro.md").open("a") as f: f.write("\n"+line+"\n")
    def test_current_package(self):
        r=self.validate()
        self.assertEqual(r.returncode,0,r.stderr)
    def test_bad_image_prefix(self):
        r=self.validate(lambda p:self.append(p,"![Alt-Text](assets/0204-01-offenes-fenster.webp)"))
        self.assertNotEqual(r.returncode,0)
        self.assertIn("Bildpfad muss ./assets/",r.stderr)
    def test_missing_image(self):
        r=self.validate(lambda p:self.append(p,"![Alt-Text](./assets/0204-01-offenes-fenster.webp)"))
        self.assertNotEqual(r.returncode,0)
        self.assertIn("Bild fehlt",r.stderr)
    def test_empty_alt(self):
        r=self.validate(lambda p:self.append(p,"![](./assets/0204-01-offenes-fenster.webp)"))
        self.assertNotEqual(r.returncode,0)
        self.assertIn("Alt-Text fehlt",r.stderr)
    def test_malformed_reference(self):
        r=self.validate(lambda p:self.append(p,"![Alt text](./assets/0204-01-offenes-fenster.webp"))
        self.assertNotEqual(r.returncode,0)
        self.assertIn("Ungueltige Bildreferenz",r.stderr)
    def test_orphan_asset(self):
        # A non-image placeholder byte sequence, temporary, not a workshop image.
        r=self.validate(lambda p:(p/"assets"/"0204-01-offenes-fenster.webp").write_bytes(b"not an image"))
        self.assertNotEqual(r.returncode,0)
        self.assertIn("Unvollstaendige",r.stderr)
    def test_invalid_webp_header(self):
        def change(p):
            (p/"assets"/"0204-01-offenes-fenster.webp").write_bytes(b"not an image")
            self.append(p,"![Alt-Text](./assets/0204-01-offenes-fenster.webp)")
        r=self.validate(change)
        self.assertNotEqual(r.returncode,0)
        self.assertIn("WebP-Header",r.stderr)
    def test_missing_index_reference(self):
        r=self.validate(lambda p:(p/"step4-bind-adressen.md").unlink())
        self.assertNotEqual(r.returncode,0)
        self.assertIn("step4-bind-adressen.md",r.stderr)
if __name__=="__main__": unittest.main()
