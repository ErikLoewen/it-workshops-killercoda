"""Extract the actual runtime payload from setup.sh, not a separate copy."""
import re
import types
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SETUP = (ROOT / "setup.sh").read_text(encoding="utf-8")

def source(marker):
    pieces = re.findall(r"<<'" + marker + r"'[^\n]*\n(.*?)\n" + marker + r"\n", SETUP, re.S)
    assert len(pieces) == 1, (marker, len(pieces))
    return pieces[0] + "\n"

def module(marker):
    m = types.ModuleType(marker)
    exec(compile(source(marker), f"setup.sh:{marker}", "exec"), m.__dict__)
    return m
