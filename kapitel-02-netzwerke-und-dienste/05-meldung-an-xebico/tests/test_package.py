import json
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest
from common import ROOT

class PackageTests(unittest.TestCase):
    def validate(self, mutate=None):
        with tempfile.TemporaryDirectory() as tmp:
            dst=Path(tmp)/"scenario"
            shutil.copytree(ROOT,dst,ignore=shutil.ignore_patterns("__pycache__"))
            if mutate: mutate(dst)
            return subprocess.run(["bash","validate-package.sh","--static-only"],cwd=dst,capture_output=True,text=True,timeout=10)
    def test_current_package(self):
        r=self.validate()
        self.assertEqual(r.returncode,0,r.stderr)
        self.assertIn("8 vollstaendige Bildreferenzen",r.stdout)
    def append(self,p,text):
        with (p/"intro.md").open("a") as f: f.write("\n"+text+"\n")
    def test_wrong_image_prefix(self):
        self.assertNotEqual(self.validate(lambda p:self.append(p,"![Alt](assets/a.webp)")).returncode,0)
    def test_missing_image(self):
        self.assertNotEqual(self.validate(lambda p:self.append(p,"![Alt](./assets/a.webp)")).returncode,0)
    def test_empty_alt(self):
        self.assertNotEqual(self.validate(lambda p:self.append(p,"![](./assets/a.webp)")).returncode,0)
    def test_malformed_reference(self):
        self.assertNotEqual(self.validate(lambda p:self.append(p,"![Alt](./assets/a.webp")).returncode,0)
    def test_orphan_asset(self):
        self.assertNotEqual(self.validate(lambda p:(p/"assets/orphan.webp").write_bytes(b"not webp")).returncode,0)
    def test_invalid_webp_header(self):
        def mutate(p):
            (p/"assets/a.webp").write_bytes(b"not webp")
            self.append(p,"![Alt](./assets/a.webp)")
        self.assertNotEqual(self.validate(mutate).returncode,0)
    def test_missing_step(self):
        self.assertNotEqual(self.validate(lambda p:(p/"step4-methode-header-und-body.md").unlink()).returncode,0)
    def test_wrong_verify_reference(self):
        def mutate(p):
            f=p/"index.json"; d=json.loads(f.read_text()); d["details"]["steps"][-1]["verify"]="setup.sh"; f.write_text(json.dumps(d))
        self.assertNotEqual(self.validate(mutate).returncode,0)
    def test_unclosed_hint(self):
        self.assertNotEqual(self.validate(lambda p:self.append(p,"<details>")).returncode,0)
    def test_missing_test(self):
        self.assertNotEqual(self.validate(lambda p:(p/"tests/test_http.py").unlink()).returncode,0)
    def test_non_executable_script(self):
        self.assertNotEqual(self.validate(lambda p:(p/"verify.sh").chmod(0o644)).returncode,0)
    def test_internal_image_reference(self):
        def mutate(p):
            f=p/"solution.md"
            with f.open("a") as out: out.write("\n![Alt](./assets/a.webp)\n")
        self.assertNotEqual(self.validate(mutate).returncode,0)
