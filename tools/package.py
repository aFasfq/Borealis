"""Build from a fixed allowlist so runtime settings never ship."""
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
import re, hashlib
root=Path(__file__).resolve().parents[1]
mod=root/'scripts/Borealis'
version=re.search(r'^version = (\d+\.\d+\.\d+)$',(mod/'manifest.ini').read_text(),re.M)[1]
files=['main.lua','sky.lua','manifest.ini','README.md']
files += [n+'.bin' for n in 'disc nucleus dust0 dust1 flare glow ray veil vapor0 vapor1 rim0 rim1'.split()]
out=root/'dist'/f'Borealis-{version}.zip'
out.parent.mkdir(exist_ok=True)
with ZipFile(out,'w') as z:
    for name in sorted(files):
        data=(mod/name).read_bytes()
        assert data
        z.writestr(ZipInfo('scripts/Borealis/'+name),data,compress_type=ZIP_DEFLATED)
with ZipFile(out) as z:
    assert z.testzip() is None and len(z.namelist())==len(files)
    for name in z.namelist():
        assert z.read(name)==(root/name).read_bytes()
print(out.name,hashlib.sha256(out.read_bytes()).hexdigest())
