################################################################################
#
# kernel-headers
#
################################################################################

# This package is used to provide Linux kernel headers for
# building out-of-tree kernel modules.
KERNEL_HEADERS_DEPENDENCIES = linux

ifeq ($(BR2_ROOTFS_SKELETON_DEBIAN_BOOKWORM),y)
KERNEL_HEADERS_CUSTOM_SKELETON = debian12
else ifeq ($(BR2_ROOTFS_SKELETON_UBUNTU_NOBLE),y)
KERNEL_HEADERS_CUSTOM_SKELETON = ubuntu24
endif

define KERNEL_HEADERS_CONFIGURE_CMDS
	cp $(KERNEL_HEADERS_PKGDIR)/kernel_headers_install.sh $(@D)
endef

define KERNEL_HEADERS_INSTALL_TARGET_CMDS
	$(@D)/kernel_headers_install.sh $(TARGET_DIR) $(LINUX_VERSION_PROBED) $(LINUX_DIR) $(KERNEL_HEADERS_CUSTOM_SKELETON)
endef

$(eval $(generic-package))
