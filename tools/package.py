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
names=['manifest.ini','README.md','main.lua','profiles.lua','sky.lua']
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
checksum=hashlib.sha256(out.read_bytes()).hexdigest()+'  '+out.name
out.with_suffix('.zip.sha256').write_bytes((checksum+'\n').encode())
print(checksum)
