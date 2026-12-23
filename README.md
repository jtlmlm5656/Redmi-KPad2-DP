# Redmi KPad2 DP 投屏助手

**KernelSU 模块「KPad2 投屏助手 2.3.0」**

[发布说明与下载](https://github.com/jtlmlm5656/Redmi-KPad2-DP/releases/tag/v2.7.0) · [SHA-256 校验](SHA256SUMS.txt)

| 版本 | 下载 | 切换主屏时的行为 |
| --- | --- | --- |
| 自动重载版 | [KPad2-Suite-2.3.0-reload.zip](downloads/KPad2-Suite-2.3.0-reload.zip) | 自动退出并重新启动配置地址中的 shushuys |
| 不重载版 | [KPad2-Suite-2.3.0-no-reload.zip](downloads/KPad2-Suite-2.3.0-no-reload.zip) | 不停止、不启动 shushuys，映射由用户自行处理 |

两版共用投屏助手 UI、主屏交换、165 Hz 输出和回滚功能，模块 ID 均为 kpad_dp_suite，选择一个安装。可以覆盖切换版本，不能同时安装。


一个模块管理仅第二屏幕、全屏适配、刷新率和绘制同步，保留平板扬声器输出。实测外屏 **2560 × 1440 @ 165 Hz**。WebUI 读取驱动报告的输出刷新率，游戏帧率仍受应用和设备性能限制。

> [!WARNING]
> 刷写和重启前先拔掉 DP 线，进入系统并解锁后再接回。带线启动可能导致循环重启。仅在下列环境验证过，请勿跨机型、跨系统版本刷写。

## 适用环境

| 项目 | 实测配置 |
| --- | --- |
| 设备 | Redmi KPad2 · yili · MT6993 |
| 系统 | HyperOS OS4.0.4.0.XAKCNXM · 内核 6.12.69 |
| 前提 | 已解锁 Bootloader，KernelSU 已正常运行，设备允许加载修改后的 vendor_boot |
| 外接设备 | 支持 2560 × 1440、165 Hz 的显示器和 DP 链路 |

## 已安装用户升级

1. 恢复双屏，取消全屏，拔掉 DP。已刷本项目 v2 补丁镜像的设备无需重复刷分区。
2. 停用或移除独立版 kpad2_dp 和测试模块 kpad_only、kpad_primary_lab。已有投屏助手的用户覆盖升级 kpad_dp_suite。移除独立的 kpad_primary_lab 和 kpad_framework_recovery，全部功能已合入同一个助手。
3. 在 KernelSU 安装上方 ZIP，保持断线重启，解锁后接回 DP。GitHub 自动生成的 Source code 压缩包不能直接刷入。

## 使用

打开 **KernelSU → 模块 → KPad2 投屏助手 → WebUI**。

| 功能 | 操作与效果 |
| --- | --- |
| 仅第二屏幕 | 取消全屏，解锁并横置平板，再开启开关。DP 接管逻辑主屏 0，关闭内屏面板，保留 3008 × 1880 逻辑画面，2K 外屏左右各留 128 像素黑边。 |
| 恢复双屏 | 连续按三次平板实体音量键、关闭开关或拔掉 DP 线。 |
| 全屏适配 | 恢复双屏后可开启。拔线恢复原布局，重连沿用上次选择。 |
| 目标刷新率 | 在双屏模式选择 60、120、165 Hz 或恢复默认。仅支持匹配的显示器配置，更换显示器前先恢复默认。 |
| 外屏显示绘制窗口 | 开启后悬浮窗和隐私提示也可能出现在外屏。 |

仅第二屏幕使用已验证的 165 Hz 档位。自动重载版在开启时按新坐标重新启动配置的映射，关闭或拔线后按内屏参数重载。不重载版全程保持映射进程不受模块操作，坐标不准确时请自行重启映射。

无需安装额外框架模块。框架和布局由投屏助手在启动时加载，开关默认关闭，可在同次开机反复切换，不再有 150 秒限制。系统启动未完成时会留下保护标记，下次完整重启跳过补丁并停用模块。

已通过三轮真实热拔重连和三轮屏幕休眠唤醒，已修复状态栏图标偏左，通过短暂刷新字体缩放配置触发布局重算，随后立即还原原值，无需重启 SystemUI。休眠测试保持 USB 调试连接，未验证整机深度休眠。

## 首次安装配套文件

沿用 v2.5.1 的分区镜像和驱动。

| 文件 | 用途 |
| --- | --- |
| [vendor_boot 补丁镜像](https://github.com/jtlmlm5656/Redmi-KPad2-DP/releases/download/v2.5.1/vendor_boot_patched_yili_v2.img) | 首次配置高刷时使用，大小为 67,108,864 字节 |
| [显示驱动二进制](https://github.com/jtlmlm5656/Redmi-KPad2-DP/releases/download/v2.5.1/mediatek-drm-patched.ko) | 镜像配套文件，供核对，无需另刷 |

## 安装与回退

1. 先拔 DP。用 ADB 核对设备、系统、内核和当前槽位，保留官方同版本固件及恢复工具。下方示例仅适用于 **当前槽位为 _a** 的首次安装。其他槽位未经验证，请停止。
2. 在覆盖分区前，把自己的原厂镜像备份到电脑。若设备已改过该分区，当前读出的镜像可能并非原厂。请勿覆盖已有备份。

~~~sh
adb shell getprop ro.product.device
adb shell getprop ro.build.version.incremental
adb shell uname -r
adb shell getprop ro.boot.slot_suffix
adb shell su -c "dd if=/dev/block/by-name/vendor_boot_a of=/data/local/tmp/vendor_boot_a_stock.img"
adb pull /data/local/tmp/vendor_boot_a_stock.img
~~~

3. 用 PowerShell 的 Get-FileHash 核对下载文件与 [SHA256SUMS.txt](SHA256SUMS.txt)。已验证的原厂 vendor_boot_a 的 SHA-256 为 d807ebc3c3b84b4d5fbf6e5785c9abc074e5d3ff7a1099e522dcaf2aa11f3b9b。原厂备份不匹配时停止。若当前分区已与补丁镜像完全一致，直接进行第 5 步。
4. 确认具备恢复能力后再进入 bootloader。再次确认 current-slot 为 a，只有写入成功才重启。不要刷另一个槽位。

~~~sh
adb reboot bootloader
fastboot getvar current-slot
fastboot flash vendor_boot_a vendor_boot_patched_yili_v2.img
fastboot reboot
~~~

5. 安装本页顶部的合并版 ZIP，保持 DP 断开并重启。解锁后再接显示器。
6. 回退时拔掉 DP，关闭自动全屏，卸载模块并重启。若需还原分区，在 bootloader 下确认槽位与备份对应，使用 fastboot flash vendor_boot_a vendor_boot_a_stock.img 写回自己的原厂备份，成功后再重启。无法启动时也请先拔线再进入 bootloader 恢复。

## 自动重载版路径配置

安装后编辑模块目录下的文件：

~~~text
/data/adb/modules/kpad_dp_suite/shushuys.path
~~~

第一行填写 shushuys 实际可执行文件的绝对路径，默认内容为：

~~~text
/data/adb/leimu/root-shushuys-2.3.6.sh
~~~

改名或移动程序后，先关闭仅第二屏幕、退出映射，再修改这个文件。路径允许包含空格，无需添加引号。模块按此路径启动程序，并以同一个程序文件核对要退出的进程，不再绑定固定文件名，仍校验已验证版本的程序内容，改名或移动不影响校验。更换程序版本需要重新适配。路径无效时拒绝执行重载，不会转而结束其他进程。

覆盖升级会保留已有 shushuys.path。不重载版不会读取路径配置、不会读取映射 PID，也不会执行自动重载。从重载版切换时仍保留配置文件，便于以后切回。

当前仍使用 shushuys 自身的 PID 文件 /data/adb/shushuys/shushuys.pid。配置地址应指向实际的原生可执行程序，任意包装脚本或更改 PID 保存位置的版本未验收。

## 构建与测试

在仓库根目录运行以下命令，两个安装包生成在上一级目录。合并版使用 [suite](suite/)，主屏交换脚本位于 [suite/primary](suite/primary/)。框架二进制从仓库内已验证的补丁包提取。请勿单独压缩 module 目录。

~~~powershell
node test-suite.cjs
py -3 build-suite.py
~~~

主屏交换使用 suite/primary 下的 axis 和 dpwatch。链接监测程序可用 zig cc -target aarch64-linux-musl -static -Os -s dpwatch.c -o suite/primary/dpwatch 构建，触控轴工具对应 axis.c。


## 框架回滚

先关闭仅第二屏幕，停用投屏助手，拔掉 DP 后完整重启。系统分区未被覆盖，重启后回到原框架。原框架备份位于模块的 framework/original-services.jar，本机另有 /data/adb/kpad-framework-backup/services-original.jar。不要在主屏交换会话内直接卸载或重启。
