# OpenHC Demo

OpenHCDemo 在 rootless 越狱的 arm64 iPad 上运行，最低 iPadOS 15.0。点击 **Start** 后，App 读取设备名称、车型和本机蓝牙地址，生成含六位会话 PIN 的 `openhc://device` 二维码。点击 **Stop** 会清除二维码和内存中的 PIN。二维码供界面验证，包内的惰性 broker、guard 和 preflight 工具不会由 App 启动。

## 安装和验证

1. 从 GitHub Actions 的 **Theos demo** 成功运行中下载 `OpenHCDemo-rootless`，解压后可用 `shasum -a 256 -c SHA256SUMS` 核对 DEB。
2. 用 iPad 的包管理器打开 DEB，或在设备的 root shell 执行 `dpkg -i /path/to/com.gcbond.openhc-demo_0.3.0_iphoneos-arm64.deb`。若无主屏幕图标，执行 `/var/jb/usr/bin/uicache -p /var/jb/Applications/OpenHCDemo.app`。
3. 在文件 App 的「我的 iPad」下打开 **OpenHC Demo** 文件夹。放入名为 `openhc-identity.json` 的**精简配置**，仅填写你自己的 `host` 字段。示例：

   ```json
   {"format": 1, "host": {"modelId": "A1B2C3", "subModelId": "D4", "deviceName": "Demo iPad"}}
   ```

4. 打开 **OpenHC Demo**，点击 **Start** 并检查二维码，点击 **Stop** 后确认二维码消失。若 App 报告蓝牙地址不可读，需检查该机型和 App 的运行权限。

本地 `keys/openhc-identity.json` 含认证配置，供本机保存。设备端配置只需要以上字段。
