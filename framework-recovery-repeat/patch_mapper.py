from pathlib import Path
import sys
p=Path(sys.argv[1])
s=p.read_text()
assert "kpadRecoverPrimaryLocked" not in s
s=s.replace("# instance fields", "# instance fields\n.field private mKpadSavedTrialLayout:Lcom/android/server/display/layout/Layout;",1)
a=s.index(".method private handleDisplayDeviceRemovedLocked(")
i=s.index("    .line",a)
s=s[:i]+"    invoke-direct {p0, p1}, Lcom/android/server/display/LogicalDisplayMapper;->kpadRecoverPrimaryLocked(Lcom/android/server/display/DisplayDevice;)V\n\n"+s[i:]
a=s.index(".method private transitionToPendingStateLocked()V")
needle="    iput-object v0, p0, Lcom/android/server/display/LogicalDisplayMapper;->mDeviceState:Landroid/hardware/devicestate/DeviceState;"
i=s.index(needle,a)+len(needle)
s=s[:i]+"\n    invoke-direct {p0, v0}, Lcom/android/server/display/LogicalDisplayMapper;->kpadRestoreTrialLayoutLocked(Landroid/hardware/devicestate/DeviceState;)V\n"+s[i:]
s+=Path(__file__).with_name("recovery-method.smali").read_text()
p.write_text(s)
