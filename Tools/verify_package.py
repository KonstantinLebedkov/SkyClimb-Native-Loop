"""Read the final ZIP, compare its payload and validate saved script structure."""
from pathlib import Path
import argparse
import hashlib
import json
import sys
import zipfile
import xml.etree.ElementTree as ET

WORK = Path(__file__).resolve().parents[1]
ROOT = WORK
VALIDATION = ROOT/'build/validation'
VALIDATION.mkdir(parents=True,exist_ok=True)
sys.path.insert(0,str(WORK/'Working/Release-2.0.2'))
from pex_writer import Pex

p = argparse.ArgumentParser()
p.add_argument('--dll', type=Path, required=True)
p.add_argument('--reference', type=Path, help='Optionally require byte-identical ZIP reproduction')
a = p.parse_args()
archive = ROOT/'Output/Optimization-SkyClimb-Native-Loop-2.1.1.zip'
game = ['SKSE/Plugins/SkyClimbIdleNative.dll',
        'Scripts/SkyClimbIdleNative.pex', 'Scripts/SkyClimbQuestScript.pex']
expected = game + ['fomod/info.xml','fomod/ModuleConfig.xml','vortex_override_instructions.json']
with zipfile.ZipFile(archive) as z:
    assert z.testzip() is None
    assert sorted(z.namelist()) == sorted(expected)
    data = {n: z.read(n) for n in expected}
    assert data[game[0]] == a.dll.read_bytes()
    for n in game[1:]:
        assert data[n] == (WORK/'Output'/n).read_bytes()
    info = ET.fromstring(data['fomod/info.xml'])
    assert info.findtext('Name') == 'Optimization: SkyClimb - Native Loop'
    assert info.findtext('Version') == info.find('Version').get('MachineVersion') == '2.1.1'
    assert info.findtext('Id') == '197784'
    assert info.findtext('Website') == 'https://www.nexusmods.com/skyrimspecialedition/mods/197784'
    assert '{{' not in data['fomod/info.xml'].decode('utf-8')
    config = ET.fromstring(data['fomod/ModuleConfig.xml'])
    files = config.find('requiredInstallFiles').findall('file')
    assert sorted(f.get('destination').replace('\\','/') for f in files) == sorted(game)
    assert all(f.get('source') == f.get('destination') for f in files)
    assert config.find('moduleDependencies') is None
    attrs = {i['key']: i['value'] for i in json.loads(data['vortex_override_instructions.json'])}
    assert attrs['version'] == '2.1.1' and attrs['category'] == '84'
    assert attrs['modId'] == 197784 and attrs['customFileName'] == info.findtext('Name')
    assert attrs['source'] == 'nexus'
    assert attrs['description'] == info.findtext('Description')
    z.extractall(VALIDATION/'Package')

old = Pex(ROOT/'Output/Baseline-2.1.0/Scripts/SkyClimbQuestScript.pex')
new = Pex(VALIDATION/'Package/Scripts/SkyClimbQuestScript.pex')
assert old.objects[0]['vars'] == new.objects[0]['vars']
assert old.objects[0]['props'] == new.objects[0]['props']
fa, fb = ({n:f for state, fs in p.objects[0]['states'] for n,f in fs} for p in (old,new))
assert fa.keys() == fb.keys()
assert [n for n in fa if fa[n] != fb[n]] == ['OnKeyDown']
assert fa['OnKeyDown']['params'] == fb['OnKeyDown']['params']
assert fb['OnKeyDown']['locals'][:-1] == fa['OnKeyDown']['locals']
assert fb['OnKeyDown']['locals'][-1] == ('nlInputAllowed','Bool')
api = Pex(VALIDATION/'Package/Scripts/SkyClimbIdleNative.pex')
f = dict(api.objects[0]['states'][0][1])['ValidateClaim']
assert f['type'] == 'Bool' and f['params'] == [('token','Int')] and not f['ops']
assert f['flags'] == dict(api.objects[0]['states'][0][1])['Claim']['flags']
report = {
    'name': info.findtext('Name'), 'version':'2.1.1', 'crcReadback':True,
    'packages':[{'runtime':'universal','path':str(archive),'gameFiles':game}],
    'files':{n:hashlib.sha256(b).hexdigest() for n,b in data.items()},
    'savedQuestLayoutPreserved':True, 'changedQuestFunctions':['OnKeyDown'],
    'gameTested':False, 'installed':False,
}
if a.reference:
    assert archive.read_bytes() == a.reference.read_bytes(), 'ZIP differs from reference package'
    report['referenceZipByteIdentical'] = True
(VALIDATION/'package-validation.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
print('PASS ZIP readback, exact payload, installer metadata, saved quest layout, new native API')
