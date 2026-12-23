#!/usr/bin/env python3
"""check_secrets.py <config.plist with real SMBIOS> <git range | --staged>

Counts the real SMBIOS values in staged changes or in every commit of a range.
Prints only counts. Exit 0 = none found, 1 = found.
"""
import base64, plistlib, subprocess, sys

cfg, what = sys.argv[1:3]
raw = open(cfg, 'rb').read()
g = plistlib.loads(raw)['PlatformInfo']['Generic']
if g['SystemSerialNumber'] == 'W00000000001':
    sys.exit('this config has placeholder values; use the one on the USB disk')
rom = g['ROM']
values = {
    'serial': [g['SystemSerialNumber'].encode()],
    'MLB': [g['MLB'].encode()],
    'UUID': [g['SystemUUID'].encode()],
    'ROM': [rom, rom.hex().encode(), base64.b64encode(rom)],
}
cmd = ['git', 'diff', '--cached'] if what == '--staged' else ['git', 'log', '-p', '-m', what]
data = subprocess.check_output(cmd + ['--text', '--no-ext-diff', '--no-textconv']).lower()
print('bytes searched:', len(data))
found = 0
for name, forms in values.items():
    if not any(v.lower() in raw.lower() for v in forms):
        sys.exit('self-check failed: ' + name + ' not found in the config itself')
    n = sum(data.count(v.lower()) for v in forms)
    print(name + ':', n)
    found += n
sys.exit(1 if found else 0)
