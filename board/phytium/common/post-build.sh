#!/usr/bin/env bash

main()
{
	# $1 - the current rootfs directory, skeleton-custom or target

	if grep -Eq "^BR2_PACKAGE_PHYTIUM_OPTEE=y$" ${BR2_CONFIG}; then
		# add tee-supplicant systemd service
		cp -dpf package/phytium-optee/phytium-tee-supplicant.service $1/lib/systemd/system/phytium-tee-supplicant.service
		# default set start tee-supplicant
		ln -sf /lib/systemd/system/phytium-tee-supplicant.service $1/etc/systemd/system/sysinit.target.wants/phytium-tee-supplicant.service
	fi

	# swap
        if grep -Eq "^BR2_PACKAGE_PHYTIUM_SWAP=y$" ${BR2_CONFIG}; then
        	sudo chroot ${1} systemctl enable phytium-swap-config.service
	fi

	# ubtun22 alsa UCM
        if grep -Eq "^BR2_PACKAGE_PHYTIUM_DESKTOP_TOOLS=y$" ${BR2_CONFIG} && grep -Eq "^BR2_ROOTFS_SKELETON_UBUNTU_JAMMY=y$" ${BR2_CONFIG}; then
                ln -sf ../../Phytium/phytium_pe220x-/phytium_pe220x-.conf $1/usr/share/alsa/ucm2/conf.d/phytium_pe220x-/phytium_pe220x-.conf
                ln -sf ../../Phytium/PMDK-I2S/PMDK-I2S.conf $1/usr/share/alsa/ucm2/conf.d/PMDK-I2S/PMDK-I2S.conf
        fi
	
	if grep -Eq "^BR2_PACKAGE_AMDGPU_FIRMWARE=y$" ${BR2_CONFIG}; then
		echo "blacklist phytium_dc_drm" >> $1/etc/modprobe.d/blacklist.conf
		echo "blacklist vxd" >> $1/etc/modprobe.d/blacklist.conf
		echo "blacklist img_mem" >> $1/etc/modprobe.d/blacklist.conf
	fi
	exit $?
}

main $@
