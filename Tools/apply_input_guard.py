"""Patch typed PEX instructions after rebuilding the unchanged recovery overlay.

No saved variables or properties change. All original branch targets are relocated;
the only quest function changed here is OnKeyDown. Run through rebuild_scripts.py.
"""
import copy
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'Working/Release-2.0.2'))
from pex_writer import Pex, ID, INT, BOOL, NONE

out = ROOT / 'Output/Scripts'
quest_path = out / 'SkyClimbQuestScript.pex'
quest = Pex(quest_path)
assert quest.write() == quest_path.read_bytes()
before = copy.deepcopy(quest.objects)
funcs = dict(quest.objects[0]['states'][0][1])
f = funcs['OnKeyDown']
assert not any(name.lower() == 'nlinputallowed' for name, typ in f['locals'])
f['locals'].append(('nlInputAllowed', 'Bool'))
old = copy.deepcopy(f['ops'])
ops, locations, originals = [], {}, []
activation_count = 0
for index, (op, args) in enumerate(old):
    locations[index] = len(ops)
    if op == 23 and args[0][1].lower() == 'activate':
        activation_count += 1
        activator = args[1][1]
        marker = activator.replace('Activator', 'Marker')
        assert marker != activator
        ops.extend([
            (25, [ID('SkyClimbIdleNative'), ID('ValidateClaim'), ID('nlInputAllowed'), ID('claimToken')]),
            (21, [ID('nlInputAllowed'), INT(5)]),
            (23, [ID('DisableNoWait'), ID(marker), ID('::NoneVar')]),
            (13, [ID('climbStarted'), BOOL(False)]),
            (25, [ID('SkyClimbIdleNative'), ID('Finish'), ID('::NoneVar'), ID('claimToken')]),
            (26, [NONE]),
        ])
    originals.append((index, len(ops)))
    ops.append((op, copy.deepcopy(args)))
locations[len(old)] = len(ops)
assert activation_count == 4
for old_index, new_index in originals:
    op, args = ops[new_index]
    if op in (20, 21, 22):
        position = 0 if op == 20 else 1
        target = old_index + args[position][1]
        assert target in locations
        args[position] = INT(locations[target] - new_index)
f['ops'] = ops
quest.debug = [d for d in quest.debug if d[2].lower() != 'onkeydown']
quest_path.write_bytes(quest.write())
checked = Pex(quest_path)
assert checked.objects[0]['vars'] == before[0]['vars']
assert checked.objects[0]['props'] == before[0]['props']
for state, state_funcs in before[0]['states']:
    current = dict(checked.objects[0]['states'][0][1])
    for name, old_function in state_funcs:
        if name != 'OnKeyDown':
            assert old_function == current[name], name

api_path = out / 'SkyClimbIdleNative.pex'
api = Pex(api_path)
api_funcs = api.objects[0]['states'][0][1]
assert 'ValidateClaim' not in dict(api_funcs)
prototype = copy.deepcopy(dict(api_funcs)['ClaimToken'])
prototype.update(type='Bool', params=[('token', 'Int')], locals=[], ops=[])
api_funcs.append(('ValidateClaim', prototype))
api_path.write_bytes(api.write())
assert Pex(api_path).write() == api_path.read_bytes()

# The existing recovery harness also executes the final guarded PEX.
target = ROOT / 'Working/Release-2.0.2/Package/Scripts'
for name in ('SkyClimbQuestScript.pex', 'SkyClimbIdleNative.pex'):
    (target / name).write_bytes((out / name).read_bytes())
notes = ROOT / 'build/validation'
notes.mkdir(parents=True, exist_ok=True)
(notes / 'script-structure.json').write_text(json.dumps({
    'version': '2.1.1', 'changedQuestFunctions': ['OnKeyDown'],
    'activationGuards': activation_count, 'savedVariablesUnchanged': True,
    'propertiesUnchanged': True, 'otherQuestFunctionsUnchanged': True,
    'newNativeFunction': 'Bool ValidateClaim(Int token)',
}, indent=2), encoding='utf-8')
print('Input guard inserted before all four Activate calls; saved layout preserved')
