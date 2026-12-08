# OpenHC Demo

OpenHCDemo 在 rootless 越狱的 arm64 iPad 上运行，最低 iPadOS 15.0。点击 **Start** 会生成包含随机模拟会话标识的二维码，点击 **Stop** 会清空二维码并恢复初始界面。二维码供界面演示。包内的 broker、guard 和 preflight 是独立工具，App 不会启动它们。

## 安装

1. 从 GitHub Actions 的 **Theos demo** 成功运行中下载 `OpenHCDemo-rootless`，解压后可用 `shasum -a 256 -c SHA256SUMS` 核对 DEB。
2. 将 `.deb` 复制到 iPad，用包管理器安装，或在设备的 root shell 执行 `dpkg -i /path/to/com.gcbond.openhc-demo_0.2.0_iphoneos-arm64.deb`。
3. 如果主屏幕没有图标，执行 `/var/jb/usr/bin/uicache -p /var/jb/Applications/OpenHCDemo.app`。
4. 打开 **OpenHC Demo**，检查 **Start** 显示二维码、按钮切换为 **Stop**，以及停止后二维码清空。

卸载时执行 `dpkg -r com.gcbond.openhc-demo`。
