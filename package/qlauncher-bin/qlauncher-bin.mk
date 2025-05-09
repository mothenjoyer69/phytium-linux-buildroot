################################################################################
#
# Qt Launcher
#
################################################################################

QLAUNCHER_BIN_VERSION = 0.1
QLAUNCHER_BIN_SITE = package/qlauncher-bin/src
QLAUNCHER_BIN_SITE_METHOD = local
QLAUNCGER_BIN_INSTALL_TARGET = YES

define QLAUNCHER_BIN_INSTALL_TARGET_CMDS
        $(INSTALL) -D -m 755 $(@D)/launcher $(TARGET_DIR)/usr/bin/QLauncher
endef

$(eval $(generic-package))
