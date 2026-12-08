# Theos-сборка ClassicRadar (iOS 6.0+, armv7 + arm64).
# Использование: make THEOS=/path/to/theos
# Документация: https://theos.dev/docs/

TARGET = iphone:clang:10.3:6.0
ARCHS = armv7 arm64
INSTALL_TARGET_PROCESSES = ClassicRadar

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = ClassicRadar

ClassicRadar_FILES = $(wildcard ClassicRadar/Sources/*.m)
ClassicRadar_FRAMEWORKS = UIKit MapKit CoreLocation CoreGraphics QuartzCore SystemConfiguration
ClassicRadar_CFLAGS = -fobjc-arc -IClassicRadar -include ClassicRadar/ClassicRadar-Prefix.pch
# Theos-тулчейн не кладёт compiler-rt: ___modsi3 для armv7 берём из SDK.
ClassicRadar_LDFLAGS = -lgcc_s.1

include $(THEOS_MAKE_PATH)/application.mk

# iPhoneOS10.3.sdk из theos/sdks не содержит armv7-символов objc_msgSend_stret.
before-all::
	@THEOS="$(THEOS)" scripts/patch_sdk.sh
