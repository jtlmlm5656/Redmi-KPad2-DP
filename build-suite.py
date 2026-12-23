from pathlib import Path
import zipfile
root=Path("suite")
with zipfile.ZipFile("../KPad2-Suite-2.2.1.zip","w",zipfile.ZIP_DEFLATED) as z:
 for p in root.rglob("*"):
  if p.is_file() and p != root/"framework/services.jar": z.write(p,p.relative_to(root))
 z.write("module/system/vendor/lib64/hw/hwcomposer.mtk_common.so","hwcomposer.mtk_common.so")
 with zipfile.ZipFile("experimental/KPad-Framework-Recovery-0.2-lab.zip") as framework:
  z.writestr("framework/services.jar",framework.read("services.jar"))
 z.writestr("skip_mount","")
