################################################################################
#
# phytium-desktop-tools
#
################################################################################

PHYTIUM_DESKTOP_TOOLS_VERSION = 0.1
PHYTIUM_DESKTOP_TOOLS_SITE = package/phytium-desktop-tools/src
PHYTIUM_DESKTOP_TOOLS_SITE_METHOD = local
PHYTIUM_DESKTOP_TOOLS_INSTALL_TARGET = YES

define  PHYTIUM_DESKTOP_TOOLS_INSTALL_TARGET_CMDS
	$(if $(BR2_ROOTFS_SKELETON_UBUNTU_JAMMY),mkdir -p $(TARGET_DIR)/usr/share/alsa/ucm2/conf.d/phytium_pe220x-/)
	$(if $(BR2_ROOTFS_SKELETON_UBUNTU_JAMMY),mkdir -p $(TARGET_DIR)/usr/share/alsa/ucm2/conf.d/PMDK-I2S/)
	$(if $(BR2_ROOTFS_SKELETON_UBUNTU_JAMMY),cp -rf $(@D)/Phytium/ $(TARGET_DIR)/usr/share/alsa/ucm2/)
	$(if $(BR2_ROOTFS_SKELETON_UBUNTU_FOCAL),cp -rf $(@D)/PMDK-I2S/ $(TARGET_DIR)/usr/share/alsa/ucm2/)
	$(if $(BR2_ROOTFS_SKELETON_UBUNTU_FOCAL),cp -rf $(@D)/phytium_pe220x-/ $(TARGET_DIR)/usr/share/alsa/ucm2/)
	mkdir -p $(TARGET_DIR)/usr/local/bin/
	mkdir -p $(TARGET_DIR)/etc/udev/rules.d/
	$(INSTALL) -m 755 -D $(@D)/auto_resolution.sh $(TARGET_DIR)/usr/local/bin/
	$(INSTALL) -m 644 -D $(@D)/99-monitor-hotplug.rules $(TARGET_DIR)/etc/udev/rules.d/
endef

$(eval $(generic-package))
