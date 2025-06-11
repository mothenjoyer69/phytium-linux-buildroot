################################################################################
#
# rtw8852b-firmware
#
################################################################################

RTW8852B_FIRMWARE_VERSION = 621fc6f10ffb554a01778b8a50261777edef9c23
RTW8852B_FIRMWARE_SITE = https://gitee.com/phytium_embedded/phytium-rogue-umlibs.git
RTW8852B_FIRMWARE_SITE_METHOD = git

define RTW8852B_FIRMWARE_INSTALL_TARGET_CMDS
	$(TAR) xf $(@D)/firmware-rtw8852b/rtw8852b_fw.tar -C $(@D)/firmware-rtw8852b/
	cp -a $(@D)/firmware-rtw8852b/lib/firmware/* $(TARGET_DIR)/lib/firmware/
endef

$(eval $(generic-package))
