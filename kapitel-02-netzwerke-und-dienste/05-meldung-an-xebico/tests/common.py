import re
from pathlib import Path
import types

ROOT=Path(__file__).resolve().parents[1]
def heredoc(file, marker):
    text=(ROOT/file).read_text()
    matches=re.findall(r"<<'"+re.escape(marker)+r"'[^\n]*\n(.*?)\n"+re.escape(marker)+r"\n",text,re.S)
    if len(matches)!=1:
        raise AssertionError((file,marker,len(matches)))
    return matches[0]+"\n"
def load_module(file, marker):
    src=heredoc(file,marker)
    module=types.ModuleType(marker.lower())
    exec(compile(src,str(file)+":"+marker,"exec"),module.__dict__)
    return module
