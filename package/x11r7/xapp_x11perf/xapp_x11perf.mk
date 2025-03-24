################################################################################
#
# xapp_x11perf
#
################################################################################

XAPP_X11PERF_VERSION = 1.7.0
XAPP_X11PERF_SOURCE = x11perf-$(XAPP_X11PERF_VERSION).tar.xz
XAPP_X11PERF_SITE = https://xorg.freedesktop.org/archive/individual/test
XAPP_X11PERF_LICENSE = MIT
XAPP_X11PERF_LICENSE_FILES = COPYING
ifeq ($(BR2_ROOTFS_SKELETON_DEFAULT),y)
XAPP_X11PERF_DEPENDENCIES = xlib_libX11 xlib_libXmu xlib_libXft
endif
XAPP_X11PERF_CONF_OPTS = --datarootdir=/usr/lib --mandir=/usr/share/man

define XAPP_X11PERF_GZIP_MAN_FILES
	cd $(TARGET_DIR)/usr/share/man/man1/ && \
	gzip -f x11perf.1 x11perfcomp.1 Xmark.1
endef
XAPP_X11PERF_POST_INSTALL_TARGET_HOOKS += XAPP_X11PERF_GZIP_MAN_FILES

$(eval $(autotools-package))
