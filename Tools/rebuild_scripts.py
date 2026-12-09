"""Emit PEX from typed instructions, then apply the Papyrus recovery overlay."""
from pathlib import Path
import json, subprocess, sys

ROOT = Path(__file__).resolve().parents[1]
WORK = ROOT/'Working/Release-2.0.2'
sys.path.insert(0,str(WORK))
from pex_writer import Pex

def decode(value):
    if isinstance(value,dict):
        if set(value)=={'$bytes'}: return bytes.fromhex(value['$bytes'])
        return {k:decode(v) for k,v in value.items()}
    if isinstance(value,list): return [decode(v) for v in value]
    return value

def emit(name, target):
    obj=Pex.__new__(Pex)
    obj.__dict__.update(decode(json.loads((ROOT/'Papyrus'/f'{name}.pex.json').read_text(encoding='utf-8'))))
    target.parent.mkdir(parents=True,exist_ok=True)
    target.write_bytes(obj.write())

BASE=ROOT/'Source/Release-2.0.2/Installed'
emit('quest-baseline',BASE/'Scripts/SkyClimbQuestScript.pex')
emit('quest-overlay',WORK/'Compiled/SkyClimbQuestScript.pex')
emit('native-api',BASE/'Scripts/SkyClimbIdleNative.pex')
for script in ['build.py','test_recovery.py']:
    subprocess.run([sys.executable,str(WORK/script)],check=True)
out=ROOT/'Output/Scripts'
out.mkdir(parents=True,exist_ok=True)
for name in ['SkyClimbQuestScript.pex','SkyClimbIdleNative.pex']:
    data=(WORK/'Package/Scripts'/name).read_bytes()
    baseline=ROOT/'Output/Baseline-2.1.0/Scripts'/name
    baseline.parent.mkdir(parents=True,exist_ok=True)
    baseline.write_bytes(data)
    (out/name).write_bytes(data)
print('Generated both scripts in',out)
subprocess.run([sys.executable,str(ROOT/'Tools/apply_input_guard.py')],check=True)
subprocess.run([sys.executable,str(WORK/'test_recovery.py')],check=True)
subprocess.run([sys.executable,str(ROOT/'Tools/test_input_guard.py')],check=True)
