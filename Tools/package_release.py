"""Build a release ZIP from compiled files and the versioned installer templates."""
from pathlib import Path
import argparse, zipfile

ROOT=Path(__file__).resolve().parents[1]
p=argparse.ArgumentParser()
p.add_argument('--dll',type=Path,required=True)
p.add_argument('--scripts',type=Path,default=ROOT/'Output/Scripts')
a=p.parse_args()
entries={'SKSE/Plugins/SkyClimbIdleNative.dll':a.dll.read_bytes()}
for name in ['SkyClimbIdleNative.pex','SkyClimbQuestScript.pex']:
    entries['Scripts/'+name]=(a.scripts/name).read_bytes()
template=ROOT/'Installer'
for name in ['fomod/info.xml','fomod/ModuleConfig.xml','vortex_override_instructions.json']:
    entries[name]=(template/name).read_bytes()
out=ROOT/'Output'/'Optimization-SkyClimb-Native-Loop-2.1.1.zip'
out.parent.mkdir(parents=True,exist_ok=True)
with zipfile.ZipFile(out,'w',zipfile.ZIP_DEFLATED,compresslevel=9) as z:
    for name,data in sorted(entries.items()):
        info=zipfile.ZipInfo(name,(2026,12,9,0,0,0))
        info.compress_type=zipfile.ZIP_DEFLATED
        z.writestr(info,data,compresslevel=9)
with zipfile.ZipFile(out) as z: assert z.testzip() is None
print(out)
