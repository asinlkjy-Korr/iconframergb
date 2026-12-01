TARGET := iphone:clang:latest:6.0
ARCHS := armv7 arm64
INSTALL_TARGET_PROCESSES := SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = NeonRGBIcons

NeonRGBIcons_FILES = Tweak.x
NeonRGBIcons_CFLAGS = -fobjc-arc
NeonRGBIcons_FRAMEWORKS = UIKit QuartzCore CoreGraphics

include $(THEOS_MAKE_PATH)/tweak.mk
