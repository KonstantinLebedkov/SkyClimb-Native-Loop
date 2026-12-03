import copy
import hashlib
import json
import shutil
from pathlib import Path
from pex_reader import read
from pex_writer import Pex

WORK = Path(__file__).resolve().parent
ROOT = WORK.parents[1]
SOURCE = ROOT / 'Source/Release-2.0.2/Installed'
NOTES = ROOT / 'Notes/Release-2.0.2'
NOTES.mkdir(parents=True, exist_ok=True)
for directory in ['Scripts', 'SKSE/Plugins']:
    (WORK / 'Package' / directory).mkdir(parents=True, exist_ok=True)
basepath = SOURCE / 'Scripts/SkyClimbQuestScript.pex'
base = Pex(basepath)
assert base.write() == basepath.read_bytes(), 'Base PEX reader/writer roundtrip changed bytes'
overlay = Pex(WORK / 'Compiled/SkyClimbQuestScript.pex')
o, p = base.objects[0], overlay.objects[0]
assert o['name'] == p['name'] and o['parent'].lower() == p['parent'].lower()
existing = {v[0].lower(): v for v in o['vars']}
added_variables = []
for variable in p['vars']:
    name = variable[0].lower()
    if name in existing:
        assert existing[name][1].lower() == variable[1].lower()
    else:
        assert name.startswith('nlrecovery'), name
        o['vars'].append(copy.deepcopy(variable))
        added_variables.append(variable[0])
assert len(added_variables) == 5
replacement = {'Maintenance', 'OnUpdate'}
new = {name for state, funcs in p['states'] for name, f in funcs if name.startswith('NL')}
selected = replacement | new
patch_functions = {name: f for state, funcs in p['states'] for name, f in funcs if name in selected}
assert selected == set(patch_functions)
assert len(o['states']) == 1 and o['states'][0][0] == ''
funcs = o['states'][0][1]
base_names = {name for name, f in funcs}
assert replacement <= base_names and not (new & base_names)
for i, (name, f) in enumerate(funcs):
    if name in replacement:
        funcs[i] = (name, copy.deepcopy(patch_functions[name]))
funcs.extend((name, copy.deepcopy(patch_functions[name])) for name in sorted(new))
base.debug = [d for d in base.debug if d[2] not in selected]
base.debug.extend(copy.deepcopy(d) for d in overlay.debug if d[2] in selected)
out = WORK / 'Package/Scripts/SkyClimbQuestScript.pex'
out.write_bytes(base.write())
a, b = read(basepath), read(out)
fa, fb = ({f['name']: f for f in x['functions']} for x in (a, b))
for name in fa:
    if name not in replacement:
        assert fa[name] == fb[name], f'Unrelated function changed: {name}'
assert a['objects'][0]['properties'] == b['objects'][0]['properties']
assert b['objects'][0]['variables'][:len(a['objects'][0]['variables'])] == a['objects'][0]['variables']
for rel in ['Scripts/SkyClimbIdleNative.pex']:
    shutil.copy2(SOURCE / rel, WORK / 'Package' / rel)
result = {'packageVersion': '2.0.2', 'nativeDllVersion': '2.0.1',
          'replacedFunctions': sorted(replacement), 'newFunctions': sorted(new),
          'newVariables': added_variables, 'unchangedFunctions': sorted(set(fa) - replacement),
          'allExistingPropertiesAndVariablesPreserved': True,
          'baseRoundtripIdentical': True,
          'files': {str(p.relative_to(WORK / 'Package')).replace('\\', '/'): hashlib.sha256(p.read_bytes()).hexdigest()
                    for p in (WORK / 'Package').rglob('*') if p.is_file()}}
(NOTES / 'script-validation.json').write_text(json.dumps(result, indent=2), encoding='utf-8')
print(json.dumps(result, indent=2))
