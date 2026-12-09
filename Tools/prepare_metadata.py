"""Update installer templates for the guarded release; never touches a manager."""
from pathlib import Path
import json
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
version = '2.1.1'
nexus_id = 197784
website = f'https://www.nexusmods.com/skyrimspecialedition/mods/{nexus_id}'
summary = 'Native idle loop and initialization recovery for SkyClimb, with crafting-menu and text-input protection.'
description = (summary + '\n\n'
    'Blocks ledge detection and climbing while the Crafting Menu is open, text input is enabled, '
    'or the player is using furniture. Discards cached ledges and checks the input state again '
    'immediately before animation activation.\n\n'
    'Requires SKSE64 matching the installed game, Address Library for that runtime, SkyClimb '
    'with a compatible base SkyClimb.dll (for example from SkyClimb NG, Nexus 124203), '
    'EVG Animated Traversal, Papyrus Extender, Animation Motion Revolution and Open Animation Replacer. '
    'One common installer; no exact game-version allowlist or numeric SKSE minimum.\n\n'
    'Updating from Native Loop 2.1.0 preserves all saved quest variables and properties; '
    'no new game is required for this update. Quit the game completely before replacing the DLL '
    'and both scripts together. Do not update during an active traversal. '
    'The earlier new-game requirement for migration from published 2.0.1 or older remains.\n\n'
    'Version 2.1.1 passed offline native, emitted-script and packaging checks; in-game validation is pending.')
path = ROOT/'Installer/fomod/info.xml'
tree = ET.parse(path)
tree.find('Version').text = version
tree.find('Version').set('MachineVersion', version)
tree.find('Description').text = description
for key, value in {'Id':str(nexus_id), 'Website':website}.items():
    node = tree.find(key)
    if node is None:
        node = ET.SubElement(tree.getroot(), key)
    node.text = value
tree.write(path, encoding='utf-8', xml_declaration=True)
path = ROOT/'Installer/vortex_override_instructions.json'
instructions = json.loads(path.read_text(encoding='utf-8'))
values = {'source':'nexus', 'modId':nexus_id,
          'version': version, 'logicalFileName': 'SkyClimb-Native-Loop-'+version+'.zip',
          'shortDescription': summary, 'description': description}
for instruction in instructions:
    if instruction['key'] in values:
        instruction['value'] = values[instruction['key']]
assert {i['key']:i['value'] for i in instructions}['source'] == 'nexus'
assert {i['key']:i['value'] for i in instructions}['modId'] == nexus_id
path.write_text(json.dumps(instructions, indent=2, ensure_ascii=False)+'\n', encoding='utf-8')
