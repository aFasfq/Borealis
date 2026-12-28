"""Build a reproducible alpha ZIP. Refuse stable versions or HUD dependencies."""
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
import hashlib, re

root=Path(__file__).resolve().parents[1]
mod=root/'scripts/Borealis'
version=re.search(r'^version = (\d+\.\d+\.\d+-alpha\.\d+)$',(mod/'manifest.ini').read_text(),re.M)
if not version:
    raise ValueError('Alpha version required')
out=root/'dist'/('Borealis-'+version[1]+'.zip')
out.parent.mkdir(exist_ok=True)
names=['manifest.ini','README.md','main.lua','profiles.lua','sky.lua','editor.lua','engine.lua']
def payload(name):
    data=(mod/name).read_bytes().replace(b'\r\n',b'\n')
    if not data or (name.endswith('.lua') and re.search(rb'vh\.(draw|texture|screen|pixels)\b',data)):
        raise ValueError('Empty file or HUD dependency in '+name)
    return data
with ZipFile(out,'w') as z:
    for name in names:
        z.writestr(ZipInfo('scripts/Borealis/'+name),payload(name),compress_type=ZIP_DEFLATED)
with ZipFile(out) as z:
    assert z.testzip() is None and len(z.namelist())==len(names)
    for name in names:
        assert z.read('scripts/Borealis/'+name)==payload(name)
# Bundle modules into lexical scopes for installation without require or a manifest.
source=payload("main.lua").decode()
for name in ("sky","profiles","editor","engine"):
    pattern='require("'+name+'")'
    assert source.count(pattern)==1
    source=source.replace(pattern,"(function()\n"+payload(name+".lua").decode()+"\nend)()")
assert "require(" not in source
standalone=out.parent/"main.lua"
standalone.write_bytes(("-- Borealis "+version[1]+" | github.com/aFasfq/Borealis | standalone\n"+source).encode())
checks=[]
for file in (out,standalone):
    checks.append(hashlib.sha256(file.read_bytes()).hexdigest()+'  '+file.name)
out.with_suffix('.sha256').write_bytes(('\n'.join(checks)+'\n').encode())
print(*checks,sep='\n')
