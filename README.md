# Redmi KPad2 DP 投屏助手

> 正在测试真正的 DP 主屏交换。[下载实验模块与回滚说明](experimental/README.md)。已通过三轮热拔与三轮屏幕休眠唤醒，状态栏偏移暂时保留。正式版下载仍见下方。

**v2.6.0 · KernelSU 模块「KPad2 投屏助手 2.1」**

[下载合并版 ZIP](https://github.com/jtlmlm5656/Redmi-KPad2-DP/releases/download/v2.6.0/KPad2-Suite-2.1.zip) · [更新日志](https://github.com/jtlmlm5656/Redmi-KPad2-DP/releases/tag/v2.6.0) · [SHA-256 校验](SHA256SUMS.txt) · [旧版 v2.5.1](https://github.com/jtlmlm5656/Redmi-KPad2-DP/releases/tag/v2.5.1)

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
2. 停用或移除独立版 kpad2_dp 和测试模块 kpad_only、kpad_primary_lab。已有投屏助手 2.0 的用户直接覆盖升级 kpad_dp_suite。
3. 在 KernelSU 安装上方 ZIP，保持断线重启，解锁后接回 DP。GitHub 自动生成的 Source code 压缩包不能直接刷入。

## 使用

打开 **KernelSU → 模块 → KPad2 投屏助手 → WebUI**。

| 功能 | 操作与效果 |
| --- | --- |
| 仅第二屏幕 | 取消全屏，解锁并横置平板，再开启开关。关闭内屏面板，保留 3008 × 1880 逻辑画面，2K 外屏左右各留 128 像素黑边。 |
| 恢复双屏 | 连续按三次平板实体音量键、关闭开关或拔掉 DP 线。 |
| 全屏适配 | 恢复双屏后可开启。拔线恢复原布局，重连沿用上次选择。 |
| 目标刷新率 | 在双屏模式选择 60、120、165 Hz 或恢复默认。仅支持匹配的显示器配置，更换显示器前先恢复默认。 |
| 外屏显示绘制窗口 | 开启后悬浮窗和隐私提示也可能出现在外屏。 |

仅第二屏幕保留 Android 逻辑主屏与镜像合成，内屏停止扫描，系统仍有渲染开销。当前最高可选 165 Hz。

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

## 构建与测试

在仓库根目录运行以下命令，安装包生成在上一级目录。合并版使用 [suite](suite/) 和 [module/only](module/only/) 等共享文件。请勿单独压缩 module 目录。

~~~powershell
node test-suite.cjs
py -3 build-suite.py
~~~

仅第二屏幕使用 module/only 下的 panel 和 dpwatch。链接监测程序可用 zig cc -target aarch64-linux-musl -static -Os -s dpwatch.c -o module/only/dpwatch 构建。
