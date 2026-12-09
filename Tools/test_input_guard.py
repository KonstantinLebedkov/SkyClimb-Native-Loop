"""Execute released OnKeyDown bytecode, including UI opening during latent waits."""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT/'Working/Release-2.0.2'))
from pex_vm import VM

class Harness(VM):
    def __init__(self, climb_type, block=None, after_wait=False, path=None):
        super().__init__(path or ROOT/'Output/Scripts/SkyClimbQuestScript.pex')
        self.climb_type, self.block, self.after_wait = climb_type, block, after_wait
        self.waited = False
        self.busy = False
        self.activated, self.disabled, self.finished = [], [], []
        self.token = 7
        for kind in ('med', 'high', 'vault'):
            self.vars['::'+kind+'markerref_var'] = kind+'-marker'
            self.vars['::'+kind+'activatorref_var'] = kind+'-activator'
    def blocked(self):
        return bool(self.block) and (not self.after_wait or self.waited)
    def static(self, cls, name, args):
        key = (cls+'.'+name).lower()
        if key == 'skyclimbidlenative.options': return None
        if key == 'skyclimbidlenative.claim':
            if self.blocked(): return -1
            self.busy = True
            return self.climb_type
        if key == 'skyclimbidlenative.claimtoken': return self.token if self.busy else 0
        if key == 'skyclimbidlenative.validateclaim':
            assert args == [self.token]
            return self.busy and not self.blocked()
        if key == 'skyclimbidlenative.finish':
            assert args == [self.token]
            self.busy = False; self.finished.append(args[0]); return None
        if key == 'utility.wait': self.waited = True; return None
        if key == 'game.getplayer': return 'player'
        if key == 'skyclimbpapyrus.endanimationearly': return None
        return super().static(cls, name, args)
    def object_native(self, obj, name, args):
        if name.lower() == 'activate': self.activated.append(obj); return True
        if name.lower() in ('disable', 'disablenowait'): self.disabled.append(obj); return None
        if name.lower() == 'enable': return None
        raise AssertionError((obj, name, args))

results = []
for climb_type in (1, 2, 3, 4):
    normal = Harness(climb_type)
    normal.call('OnKeyDown', 30)
    assert len(normal.activated) == 1 and not normal.busy
    assert not normal.vars['climbstarted']
    results.append(f'type {climb_type}: normal activation and finish')
    for block in ('crafting', 'text', 'furniture', 'menu'):
        initial = Harness(climb_type, block)
        initial.call('OnKeyDown', 30)
        assert not initial.activated and not initial.busy
        results.append(f'type {climb_type}: blocked at Claim ({block})')
        race = Harness(climb_type, block, after_wait=True)
        race.call('OnKeyDown', 30)
        assert not race.activated and not race.busy
        assert len(race.disabled) == 1 and len(race.finished) == 1
        assert not race.vars['climbstarted']
        results.append(f'type {climb_type}: blocked after Wait ({block})')

# Negative control: actual unpatched PEX still activates when UI opens after Claim.
old = Harness(1, 'crafting', after_wait=True,
              path=ROOT/'Output/Baseline-2.1.0/Scripts/SkyClimbQuestScript.pex')
old.call('OnKeyDown', 30)
assert len(old.activated) == 1
results.append('2.1.0 negative control: activates if crafting starts after Claim')
(ROOT/'build/validation/input-guard-pex-tests.json').write_text(
    json.dumps({'passed': len(results), 'scenarios': results}, indent=2), encoding='utf-8')
print(f'{len(results)} final-PEX input/activation scenarios passed (engine mocks)')
