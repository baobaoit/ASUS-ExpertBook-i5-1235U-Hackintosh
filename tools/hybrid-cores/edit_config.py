#!/usr/bin/env python3
"""edit_config.py <in.plist> <out.plist>: disable CpuTopologyRebuild, add IntelHybridCores after it."""
import plistlib, sys
src, dst = sys.argv[1:3]
raw = open(src, 'rb').read()
nl = b'\r\n' if b'\r\n' in raw else b'\n'
if nl == b'\r\n' and raw.count(b'\n') != raw.count(b'\r\n'): sys.exit('mixed line endings')
t = raw.replace(b'\r\n', b'\n').decode('utf-8')
if 'IntelHybridCores.kext' in t: sys.exit('IntelHybridCores.kext already present')
COMMENT = 'Disabled: its default mode turns IntelHybridCores scheduling off. Re-enable only if IntelHybridCores is disabled'
def entry(arch, path, comment, on, exe, mx, mn):
    T = '\t' * 4
    body = ''.join(f'{T}<key>{k}</key>\n{T}{v}\n' for k, v in [
        ('Arch', f'<string>{arch}</string>'), ('BundlePath', f'<string>{path}</string>'),
        ('Comment', f'<string>{comment}</string>'), ('Enabled', '<true/>' if on else '<false/>'),
        ('ExecutablePath', f'<string>{exe}</string>'), ('MaxKernel', f'<string>{mx}</string>'),
        ('MinKernel', f'<string>{mn}</string>'), ('PlistPath', '<string>Contents/Info.plist</string>')])
    return '\t\t\t<dict>\n' + body + '\t\t\t</dict>\n'
CTR = ('Any', 'CpuTopologyRebuild.kext')
old = entry(*CTR, 'CpuTopologyRebuild 2.0.2 - Alder Lake P+E core topology', True, 'Contents/MacOS/CpuTopologyRebuild', '', '')
if t.count(old) != 1: sys.exit(f'anchor found {t.count(old)} times')
new = entry(*CTR, COMMENT, False, 'Contents/MacOS/CpuTopologyRebuild', '', '')
ihc = entry('x86_64', 'IntelHybridCores.kext', 'IntelHybridCores 0.5.1 - P/E core scheduling and labels; not with CpuTopologyRebuild enabled',
            True, 'Contents/MacOS/IntelHybridCores', '25.99.99', '25.0.0')
out = t.replace(old, new + ihc).encode('utf-8').replace(b'\n', nl)
a, b = plistlib.loads(raw), plistlib.loads(out)
x, y = a['Kernel']['Add'], b['Kernel']['Add']
i = [e['BundlePath'] for e in x].index('CpuTopologyRebuild.kext')
assert y[i+1]['BundlePath'] == 'IntelHybridCores.kext' and y[i]['Enabled'] is False and y[i+1]['Enabled'] is True
assert set(y[i+1]) == set(x[i])
y.pop(i+1); y[i] = dict(y[i], Enabled=True, Comment=x[i]['Comment'])
assert a == b, 'other differences'
open(dst, 'wb').write(out)
print('ok, only the two entries changed;', 'CRLF' if nl == b'\r\n' else 'LF')
