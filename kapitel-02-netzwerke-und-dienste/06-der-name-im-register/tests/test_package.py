import json
import re
import subprocess
import unittest
from pathlib import Path
from common import ROOT, source, SETUP

class PackageTests(unittest.TestCase):
    def test_schema(self):
        data = json.loads((ROOT / "index.json").read_text())
        self.assertEqual(data["backend"], {"imageid": "ubuntu"})
        d = data["details"]
        self.assertEqual(d["intro"], {"text": "intro.md", "background": "setup.sh", "foreground": "foreground.sh"})
        self.assertEqual([x["text"] for x in d["steps"]], [
            "step1-eine-adresse-zwei-namen.md", "step2-das-verzeichnis-der-namen.md",
            "step3-das-lokale-verzeichnis.md", "step4-den-eintrag-berichtigen.md", "challenge.md"])
        self.assertEqual(d["steps"][-1]["verify"], "verify.sh")
        self.assertTrue(all("verify" not in x for x in d["steps"][:-1]))
        self.assertEqual(d["finish"], {"text": "finish.md"})
        for obj in [d["intro"], *d["steps"], d["finish"]]:
            for k in ("text", "background", "foreground", "verify"):
                if k in obj:
                    p = Path(obj[k])
                    self.assertFalse(p.is_absolute() or ".." in p.parts)
                    self.assertTrue((ROOT / p).is_file() and not (ROOT / p).is_symlink())

    def test_markdown_and_image_mode(self):
        for f in ROOT.glob("*.md"):
            txt = f.read_text()
            self.assertEqual(txt.count("<details>"), txt.count("</details>"), f)
            self.assertEqual(txt.count("<summary>"), txt.count("</summary>"), f)
            self.assertEqual(txt.count("```") % 2, 0, f)
            self.assertNotIn("![", txt, f)
        self.assertEqual([p.name for p in (ROOT / "assets").iterdir()], [".gitkeep"])

    def test_help_ladders(self):
        for f in [*ROOT.glob("step*.md"), ROOT / "challenge.md"]:
            s = f.read_text()
            for title in ("Hinweis 1 – Konzept", "Hinweis 2 – Werkzeug",
                          "Hinweis 3 – Struktur", "Vollständiger Lösungsweg"):
                self.assertIn(title, s, f)

    def test_script_syntax_and_modes(self):
        for p in ROOT.glob("*.sh"):
            self.assertTrue(p.stat().st_mode & 0o111, p)
            subprocess.run(["bash", "-n", str(p)], check=True)
        for marker in ("CONTEXT", "CHECKPY", "HTTPPY", "RECEIVER", "PYROUTE"):
            compile(source(marker), marker, "exec")
        subprocess.run(["bash", "-n"], input=source("BASHRC"), text=True, check=True)

    def test_narrative_reply_consistent(self):
        self.assertIn("PERSONALREFERENZ: JOHN MORGAN", source("HTTPPY"))
        self.assertIn("John Morgan", SETUP)
        self.assertIn("Vor vier Tagen.", SETUP)
        self.assertIn("Vier Tage zuvor", (ROOT / "finish.md").read_text())
        self.assertNotIn("Tod aerztlich", (ROOT / "intro.md").read_text())
        self.assertIn("archiv/vorfall-H-26.txt", (ROOT / "finish.md").read_text())

    def test_no_other_scenarios_or_old_namespaces(self):
        self.assertNotIn("lf0205-", SETUP)
        self.assertFalse((ROOT / "structure.json").exists())
        self.assertFalse(any(p.name.startswith("07-") for p in ROOT.iterdir()))
