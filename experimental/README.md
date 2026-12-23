# DP 主屏交换实验版

适用本机 yili、OS4.0.4.0.XAKCNXM。保留投屏助手 2.1。此处包含已测试的主屏交换和可重复热拔框架补丁。

安装两个 ZIP，先恢复双屏，拔掉 DP 后重启，解锁横屏后接回。两个模块仅一次开机加载实验配置，下次完整重启恢复原框架与布局。重启前必须拔掉 DP。

- [主屏交换模块](KPad-Primary-0.7-lab.zip)
- [框架恢复补丁](KPad-Framework-Recovery-0.2-lab.zip)
- [校验文件](SHA256SUMS.txt)

在 KernelSU 的 KPad2 主屏交换模块执行，可在主屏接管后手动启动键鼠映射。若映射已经运行，先退出再启动。

本机可使用下面的命令自动启动已安装的 shushu。脚本按 PID 文件和可执行文件核对进程，已运行时拒绝重复启动。

~~~sh
adb shell su -c 'sh /data/adb/modules/kpad_primary_lab/action.sh start-shushu'
~~~

会话最长 150 秒，按一次平板实体音量键、再次执行模块操作或拔线可恢复。此实验的单次音量键退出规则与正式版三次按键规则不同。

已完成同次开机两轮主动交换恢复、三轮真实热拔重连、三轮屏幕休眠唤醒。保持 165 Hz、左右黑边和键鼠映射。状态栏图标可能偏左，这个问题暂时保留。屏幕休眠测试保留 USB 调试，未验证整机深度休眠。

回滚时恢复内屏，停用 kpad_primary_lab 和 kpad_framework_recovery，拔掉 DP 后重启。原框架备份位于 /data/adb/kpad-framework-backup/services-original.jar，框架模块内也有原始副本。未写系统分区。未对不同固件或显示器验收。
