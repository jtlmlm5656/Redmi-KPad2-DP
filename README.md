# Redmi KPad2 高刷全局投屏

**GPT-6.3 Astra** · v2.5.1 · KernelSU · USB-C → DisplayPort

接入 DP 后自动切换到 16∶9 全屏布局，拔线恢复平板原来的分辨率、显示密度和旋转设置。实测外屏信号为 **2560 × 1440 @ 165 Hz**。游戏帧率仍取决于应用和设备负载。

[下载 v2.5.1](https://github.com/jtlmlm5656/Redmi-KPad2-DP/releases/tag/v2.5.1) · [校验文件](SHA256SUMS.txt) · [模块目录](module/)

> [!WARNING]
> 刷写和重启前先拔掉 DP 线，进入系统并解锁后再接回。带线启动可能导致循环重启。仅在下列环境验证过，请勿跨机型、跨系统版本刷写。

## 适用环境

| 项目 | 实测配置 |
| --- | --- |
| 设备 | Redmi KPad2 · yili · MT6993 |
| 系统 | HyperOS OS4.0.4.0.XAKCNXM · 内核 6.12.69 |
| 前提 | 已解锁 Bootloader，KernelSU 已正常运行，设备允许加载修改后的 vendor_boot |
| 外接设备 | 支持 2560 × 1440、165 Hz 的显示器和 DP 链路 |

## 选择下载文件

| 文件 | 用途 |
| --- | --- |
| [KernelSU 安装包](https://github.com/jtlmlm5656/Redmi-KPad2-DP/releases/download/v2.5.1/Redmi-KPad2-DP-v2.5.1.zip) | 合并高刷补丁、全屏服务和 WebUI。已刷本项目 v2 分区镜像的用户只需更新此包 |
| [vendor_boot 补丁镜像](https://github.com/jtlmlm5656/Redmi-KPad2-DP/releases/download/v2.5.1/vendor_boot_patched_yili_v2.img) | 首次配置高刷时使用，大小为 67,108,864 字节 |
| [显示驱动二进制](https://github.com/jtlmlm5656/Redmi-KPad2-DP/releases/download/v2.5.1/mediatek-drm-patched.ko) | 镜像配套文件，供核对，无需另刷 |

GitHub 自动生成的 Source code 压缩包不能直接装入 KernelSU。模块脚本和 WebUI 位于 module 目录，HWC、内核驱动和分区镜像以二进制提供。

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

5. 在 KernelSU 模块页安装上方 ZIP。旧版独立高刷模块和独立投屏模块请先卸载，避免重复加载。升级同名 kpad2_dp 模块可直接覆盖。保持 DP 断开并重启，解锁后接显示器，用显示器信息页确认输入信号。
6. 回退时拔掉 DP，关闭自动全屏，卸载模块并重启。若需还原分区，在 bootloader 下确认槽位与备份对应，使用 fastboot flash vendor_boot_a vendor_boot_a_stock.img 写回自己的原厂备份，成功后再重启。无法启动时也请先拔线再进入 bootloader 恢复。

## 使用

进入 **KernelSU → 模块 → Redmi KPad2 高刷全局投屏 → 打开**。

| 开关 | 效果 |
| --- | --- |
| 自动全屏 | 开机自动启用，接入兼容的 2K 外屏后切换至 300 DPI。关闭或拔线恢复布局 |
| 调暗平板屏幕 | 本次投屏期间降低内屏亮度，保留可见画面 |
| 关闭内屏背光（实验） | 仅本次生效。按一下任意实体音量键即可点亮内屏。内屏仍在渲染 |

2 秒内连按 3 次音量键可暂停全屏。若按键后仍黑屏，请拔掉 DP 线。完全关闭内屏供电的独立显示测试未纳入此版本。

## 从模块目录打包

在项目根目录用 PowerShell 执行以下命令，确保 module.prop 位于 ZIP 根目录。

~~~powershell
Compress-Archive -Path module/* -DestinationPath Redmi-KPad2-DP-local.zip
~~~
