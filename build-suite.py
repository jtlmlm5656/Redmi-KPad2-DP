from pathlib import Path
import zipfile
root=Path('suite')
with zipfile.ZipFile('../KPad2-Suite-2.1.zip','w',zipfile.ZIP_DEFLATED) as z:
 for p in root.rglob('*'):
  if p.is_file():
   z.write(p,p.relative_to(root))
 for p in [Path('module/keys.sh'),*Path('module/only').glob('*')]:
  if p.is_file(): z.write(p,p.relative_to('module'))
 z.write('module/system/vendor/lib64/hw/hwcomposer.mtk_common.so','hwcomposer.mtk_common.so')
 z.writestr('skip_mount','')
 z.writestr('global.pause','')
