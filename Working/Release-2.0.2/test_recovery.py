"""Execute the final PEX instructions with explicit engine mocks, never source logic."""
import json
from pathlib import Path
from pex_vm import VM

WORK = Path(__file__).resolve().parent
ROOT = WORK.parents[1]
FINAL = WORK / 'Package/Scripts/SkyClimbQuestScript.pex'
BASE = ROOT / 'Source/Release-2.0.2/Installed/Scripts/SkyClimbQuestScript.pex'
SLOTS = ['vaultActivator', 'vaultMarker', 'medActivator', 'medMarker',
         'highActivator', 'highMarker', 'indicator']

class Ref:
    def __init__(self, label):
        self.label = label
        self.deleted = False
        self.disabled = False
        self.linked = None
    def __repr__(self):
        return self.label

class Harness(VM):
    def __init__(self, path=FINAL):
        super().__init__(path)
        self.player = Ref('player')
        self.player_available = self.cell_ready = self.loaded3d = True
        self.menu = False
        self.fail = set()
        self.failed_link = False
        self.disable_ready = True
        self.created = []
        self.spawn_calls = []
        self.links = []
        self.errors = []
        self.trace = []
        self.configs = []
        self.configured = False
        self.registrations = []
        self.hook = None
        for slot in SLOTS:
            self.vars[self.propkey(slot)] = slot
        self.vars['::enableledges_var'] = True
        self.vars['::enablevaulting_var'] = True
        self.vars['::usejumpkey_var'] = True
    @staticmethod
    def propkey(slot):
        return '::indicatorobject_var' if slot == 'indicator' else '::' + slot.lower() + 'prop_var'
    @staticmethod
    def refkey(slot):
        return '::' + slot.lower() + 'ref_var'
    def signal(self, label):
        if self.hook:
            callback = self.hook
            callback(label)
    def static(self, cls, name, args):
        key = (cls + '.' + name).lower()
        self.native_calls.append((key, args))
        if key == 'game.getplayer':
            result = self.player if self.player_available else None
        elif key == 'utility.isinmenumode':
            result = self.menu
        elif key == 'input.getmappedkey':
            result = 57
        elif key == 'debug.trace':
            self.trace.append(args[0]); result = None
        elif key == 'skyclimbidlenative.suspend':
            self.configured = False; result = None
        elif key == 'skyclimbidlenative.configure':
            self.configs.append(tuple(args)); self.configured = all(args[:4]); result = None
        elif key == 'skyclimbidlenative.options':
            result = None
        elif key == 'po3_sksefunctions.setlinkedref':
            source, target = args[:2]
            if source is None or target is None:
                self.errors.append('None linked reference')
            elif not self.failed_link:
                source.linked = target
            self.links.append((source, target)); result = None
        else:
            return super().static(cls, name, args)
        self.signal(key)
        return result
    def native(self, name, args):
        key = name.lower()
        if key in ['registerformodevent', 'registerformenu']:
            self.registrations.append((key, args)); result = None
        else:
            if key == 'registerforsingleupdate':
                assert args == [0.5], args
            result = super().native(name, args)
        self.signal(key)
        return result
    def object_native(self, obj, name, args):
        key = name.lower()
        if key == 'getparentcell':
            result = 'Cell' if self.cell_ready else None
        elif key == 'is3dloaded':
            result = self.loaded3d
        elif key == 'isdeleted':
            result = obj.deleted
        elif key == 'placeatme':
            base = args[0]
            assert base is not None and args[1:] == [1, 1, 0], args
            self.spawn_calls.append(base)
            if base in self.fail:
                result = None
            else:
                result = Ref(base + '#' + str(len(self.created)))
                self.created.append(result)
        elif key in ['disable', 'disablenowait']:
            if self.disable_ready:
                obj.disabled = True
            result = None
        elif key == 'isdisabled':
            result = obj.disabled
        elif key == 'delete':
            obj.deleted = True; result = None
        elif key == 'getlinkedref':
            result = obj.linked
        else:
            raise AssertionError(('unmocked object native', name, obj, args))
        self.signal(key)
        return result
    def tick(self):
        assert self.pending, 'No scheduled repair'
        self.pending = False
        self.call('OnUpdate')
    def fill(self):
        for slot in SLOTS:
            self.vars[self.refkey(slot)] = Ref('existing-' + slot)
    def ready(self):
        assert self.configured and not self.pending
        assert not self.vars['nlrecoverypending'] and self.vars['nlrecoveryowner'] == 0
        assert self.call('NLMask') == 127
        for a, b in [('vaultActivator', 'vaultMarker'), ('medActivator', 'medMarker'), ('highActivator', 'highMarker')]:
            assert self.vars[self.refkey(a)].linked is self.vars[self.refkey(b)]
        assert self.vars[self.refkey('indicator')].disabled
        assert not self.errors

results = []
def passed(name):
    results.append(name)

# Negative control: execute the actual old PEX, reproducing the observed five None refs.
v = Harness(BASE)
for slot in ['highMarker', 'indicator']:
    v.vars[v.refkey(slot)] = Ref('saved-' + slot)
v.fail = set(SLOTS[:5])
v.call('Maintenance')
assert not v.configured and not v.pending and len(v.errors) == 3
v.fail.clear()
for _ in range(5):
    v.call('OnUpdate')
assert not v.configured and not v.pending
passed('2.0.1 negative control: five missing refs never self-recover')

v = Harness()
for slot in ['highMarker', 'indicator']:
    v.vars[v.refkey(slot)] = Ref('saved-' + slot)
v.fail = set(SLOTS[:5]); v.call('Maintenance'); v.tick()
assert not v.configured and v.pending and not v.links
v.fail.clear(); v.tick(); v.ready()
assert len(v.created) == 5 and len(v.configs) == 1
passed('observed Save2 shape: five missing refs retry successfully without a reload')

for attr, bad, good in [('player_available', False, True), ('cell_ready', False, True),
                        ('loaded3d', False, True), ('menu', True, False)]:
    v = Harness(); setattr(v, attr, bad); v.call('OnInit')
    for _ in range(3):
        v.tick()
    assert not v.spawn_calls and not v.configured and v.pending
    assert len(v.trace) == 2, v.trace
    setattr(v, attr, good); v.tick(); v.ready()
    passed('readiness: ' + attr)

v = Harness(); v.call('Maintenance'); v.tick(); v.ready()
assert len(v.created) == 7
old = (len(v.spawn_calls), len(v.configs), len(v.trace))
for _ in range(20):
    v.call('OnUpdate')
assert old == (len(v.spawn_calls), len(v.configs), len(v.trace)) and not v.pending
passed('healthy initialization stops retries; stale updates do no work')

v = Harness(); v.fill(); oldrefs = {s: v.vars[v.refkey(s)] for s in SLOTS}
v.call('Maintenance'); v.tick(); v.ready()
assert not v.spawn_calls
assert all(v.vars[v.refkey(s)] is oldrefs[s] for s in SLOTS)
passed('existing save reuses all valid refs without duplicating objects')

v = Harness(); v.fill(); v.vars[v.refkey('highActivator')] = None
v.fail = {'highActivator'}; v.call('Maintenance'); v.tick()
assert v.pending and not v.configured and not v.links
v.fail.clear(); v.tick(); v.ready()
assert len(v.created) == 1
passed('activator-only failure blocks Configure until all seven refs exist')

v = Harness(); v.fill(); deleted = v.vars[v.refkey('medMarker')]; deleted.deleted = True
v.call('OnNativeRecover', '', '', 0.0, None); v.tick(); v.ready()
assert v.vars[v.refkey('medMarker')] is not deleted and len(v.created) == 1
passed('later recovery replaces a deleted reference and repairs links')

v = Harness(); v.failed_link = True; v.call('Maintenance'); v.tick()
assert v.pending and not v.configured
v.failed_link = False; v.tick(); v.ready()
assert len(v.created) == 7
passed('failed link writes are checked and retried without respawning objects')

v = Harness(); v.disable_ready = False; v.call('Maintenance'); v.tick()
assert v.pending and not v.configured
v.disable_ready = True; v.tick(); v.ready()
passed('deferred indicator disable is checked before Configure')

v = Harness(); v.vars[v.propkey('vaultMarker')] = None; v.call('Maintenance')
for _ in range(50):
    v.tick()
assert v.pending and not v.configured and len(v.created) == 6 and len(v.trace) == 2
v.vars[v.propkey('vaultMarker')] = 'vaultMarker'; v.tick(); v.ready()
passed('persistent missing base form has bounded scheduling and no trace spam')

v = Harness(); v.call('Maintenance')
def duplicate(label):
    if label == 'placeatme':
        v.hook = None; v.call('OnUpdate')
v.hook = duplicate; v.tick(); v.ready()
assert len(v.created) == 7 and len(v.configs) == 1
passed('duplicate update cannot enter an already owned repair attempt')

for point in ['placeatme', 'po3_sksefunctions.setlinkedref', 'disablenowait']:
    v = Harness(); v.call('Maintenance'); oldgen = v.vars['nlrecoverygeneration']
    def supersede(label):
        if label == point:
            v.hook = None; v.call('Maintenance')
    v.hook = supersede; v.tick()
    assert v.vars['nlrecoverygeneration'] != oldgen and v.pending and not v.configured
    assert not v.configs
    if point == 'placeatme':
        assert v.created[0].deleted and v.vars[v.refkey('vaultActivator')] is None
    v.tick(); v.ready()
    assert len(v.configs) == 1
    passed('superseded generation at ' + point + ' cannot publish/Configure')

v = Harness(); v.call('Maintenance')
v.vars['nlrecoveryowner'] = v.vars['nlrecoverygeneration']
v.call('Maintenance'); v.tick(); v.ready()
passed('load Maintenance clears saved in-progress ownership and restarts repair')

v = Harness(); v.call('Maintenance'); v.tick(); v.ready()
v.vars[v.refkey('vaultMarker')] = None
v.call('OnNativeRecover', '', '', 0.0, None)
v.call('OnNativeRecover', '', '', 0.0, None)
v.tick(); v.ready()
assert len(v.created) == 8 and len(v.configs) == 2
passed('repeated native recovery requests converge to one successful attempt')

v = Harness(); v.vars['::usejumpkey_var'] = False; v.vars['::climbkey_var'] = 49
v.vars['::enablevaulting_var'] = False; v.call('Maintenance'); v.tick(); v.ready()
assert v.registered == {49} and v.configs[-1][-3:] == (False, False, True)
passed('custom key and MCM options survive recovery')

v = Harness(); v.vars['nlrecoverygeneration'] = -1; v.call('Maintenance'); v.tick(); v.ready()
assert v.vars['nlrecoverygeneration'] == 1
passed('nonpositive generation resets to a usable owner token')

output = {'passed': len(results), 'tests': results, 'executed': 'Final shipped PEX instructions',
          'engineNatives': 'explicit mocks', 'gameTested': False,
          'limits': 'Synthetic reentry probes exceed normal single-script execution and do not reproduce engine scheduling, real save deserialization, rendering or climbing.'}
(ROOT / 'Notes/Release-2.0.2/recovery-tests.json').write_text(json.dumps(output, indent=2), encoding='utf-8')
print(json.dumps(output, indent=2))
