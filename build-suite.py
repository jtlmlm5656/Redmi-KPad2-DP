from pathlib import Path
import zipfile
root=Path("suite")
for edition in ("reload", "no-reload"):
 target=Path("../KPad2-Suite-2.3.0-"+edition+".zip")
 with zipfile.ZipFile(target,"w",zipfile.ZIP_DEFLATED) as z:
  for p in sorted(root.rglob("*")):
   if not p.is_file() or p.relative_to(root).as_posix() in ("framework/services.jar","module.prop","mapper.mode","shushuys.path"):
    continue
   z.write(p,p.relative_to(root))
  prop=(root/"module.prop").read_text(encoding="utf8")
  label="自动重载版" if edition=="reload" else "不重载版"
  prop=prop.replace("name=KPad2 投屏助手","name=KPad2 投屏助手 · "+label)
  prop=prop.replace("version=2.3.0","version=2.3.0-"+edition)
  z.writestr("module.prop",prop.encode())
  z.writestr("mapper.mode",("reload" if edition=="reload" else "none")+"\n")
  if edition=="reload":z.write(root/"shushuys.path","shushuys.path")
  z.write("module/system/vendor/lib64/hw/hwcomposer.mtk_common.so","hwcomposer.mtk_common.so")
  with zipfile.ZipFile("experimental/KPad-Framework-Recovery-0.2-lab.zip") as framework:
   z.writestr("framework/services.jar",framework.read("services.jar"))
  z.writestr("skip_mount","")
 print(target)
