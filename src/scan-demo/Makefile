ARCHS = arm64
TARGET = iphone:clang:latest:15.0
THEOS_PACKAGE_SCHEME = rootless
THEOS_PLATFORM_DEB_COMPRESSION_TYPE = xz

include $(THEOS)/makefiles/common.mk

# Match scan-ui's root-owned rootless archive layout.
override _THEOS_PLATFORM_DPKG_DEB := $(THEOS_PROJECT_DIR)/../../scripts/scan-demo-dpkg-deb.sh

APPLICATION_NAME = OpenHCDemo
# Device identity and QR display use the shared scan UI.
OpenHCDemo_FILES = main.m ScanLocalControllerIdentity.c ../scan-ui/DemoDeviceQRCode.m ../scan-ui/DemoSessionViewController.m ../scan-ui/ScanQRCode.m ../scan-ui/ScanQRBitmap.c ../scan-ui/vendor/qrcodegen/qrcodegen.c
OpenHCDemo_FRAMEWORKS = UIKit Foundation CoreGraphics QuartzCore CoreFoundation
OpenHCDemo_CFLAGS = -Wall -Wextra -Werror
OpenHCDemo_OBJCFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/application.mk
