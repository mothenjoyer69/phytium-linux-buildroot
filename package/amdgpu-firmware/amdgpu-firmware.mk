################################################################################
#
# amd gpu firmware
#
################################################################################

AMDGPU_FIRMWARE_VERSION = 2163f76a404845c283dc4413eb0d7937eafd6764
AMDGPU_FIRMWARE_SITE = https://gitee.com/phytium_embedded/phytium-rogue-umlibs.git
AMDGPU_FIRMWARE_SITE_METHOD = git
AMDGPU_FIRMWARE_INSTALL_TARGET = YES

AMDGPU_FIRMWARE_DIRS = amdgpu radeon

ifneq ($(AMDGPU_FIRMWARE_DIRS),)
define AMDGPU_FIRMWARE_DECOMPRESSION
	$(foreach d,$(AMDGPU_FIRMWARE_DIRS), \
		$(TAR) xf $(@D)/firmware-amdgpu/$(d).tar -C $(@D)/firmware-amdgpu;)
endef

define AMDGPU_FIRMWARE_INSTALL_DIRS
	$(foreach d,$(AMDGPU_FIRMWARE_DIRS), \
		rm -rf $(TARGET_DIR)/lib/firmware/$(d); \
		cp -a $(@D)/firmware-amdgpu/$(d) $(TARGET_DIR)/lib/firmware/$(d)$(sep))
endef

endif

define AMDGPU_FIRMWARE_INSTALL_TARGET_CMDS       
	$(AMDGPU_FIRMWARE_DECOMPRESSION)
	$(AMDGPU_FIRMWARE_INSTALL_DIRS)
endef

$(eval $(generic-package))
