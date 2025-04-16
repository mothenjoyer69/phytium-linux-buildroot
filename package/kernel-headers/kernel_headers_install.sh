#!/usr/bin/env bash

deploy_kernel_headers_6_6 () {
	topdir=$(pwd)
	pdir=$1
	version=$2
	srctree=$3
	rm -rf $pdir/usr/src/linux-headers-$version
	rm -rf $pdir/lib/modules/$version/build
	cd ${srctree}
	srctree=${srctree} SRCARCH=arm64 KCONFIG_CONFIG=.config \
	${srctree}/scripts/package/install-extmod-build $pdir/usr/src/linux-headers-$version
	# used to build dma
	cp drivers/dma/dmaengine.h $1/usr/include
	cp drivers/dma/virt-dma.h $1/usr/include
	find $pdir/usr/src/linux-headers-$version -name "*.o" -type f -exec rm -rf {} \;
	cd $topdir
	cp -r board/phytium/common/linux-6.6/scripts $pdir/usr/src/linux-headers-$version
	mkdir -p $pdir/lib/modules/$version/
	ln -s /usr/src/linux-headers-$version $pdir/lib/modules/$version/build
}

deploy_kernel_headers_5_10 () {
	topdir=$(pwd)
	pdir=$1
	version=$2
	srctree=$3
	objtree=$3
	rm -rf $pdir/usr/src/linux-headers-$version
	rm -rf $pdir/lib/modules/$version/build
	cd $objtree
	mkdir debian

	(
		cd $srctree
		find . arch/arm64 -maxdepth 1 -name Makefile\*
		find include scripts -type f -o -type l
		find arch/arm64 -name Kbuild.platforms -o -name Platform
		find $(find arch/arm64 -name include -o -name scripts -type d) -type f
	) > debian/hdrsrcfiles

	{
		if grep -q "^CONFIG_STACK_VALIDATION=y" include/config/auto.conf; then
			echo tools/objtool/objtool
		fi

		find arch/arm64/include Module.symvers include scripts -type f

		if grep -q "^CONFIG_GCC_PLUGINS=y" include/config/auto.conf; then
			find scripts/gcc-plugins -name \*.so
		fi
	} > debian/hdrobjfiles

	destdir=$pdir/usr/src/linux-headers-$version
	mkdir -p $destdir
	tar -c -f - -C $srctree -T debian/hdrsrcfiles | tar -xf - -C $destdir
	tar -c -f - -T debian/hdrobjfiles | tar -xf - -C $destdir
	rm -rf debian

	# copy .config manually to be where it's expected to be
	cp .config $destdir/.config
	# used to build dma
	cp drivers/dma/dmaengine.h $1/usr/include
	cp drivers/dma/virt-dma.h $1/usr/include
	find $destdir -name "*.o" -type f -exec rm -rf {} \;
	cd $topdir
	cp -r board/phytium/common/linux-5.10/scripts $destdir

	ln -s /usr/src/linux-headers-$version $pdir/lib/modules/$version/build
}

deploy_kernel_headers_4_19 () {
	topdir=$(pwd)
	pdir=$1
	version=$2
	srctree=$3
	objtree=$3
	rm -rf $pdir/usr/src/linux-headers-$version
	rm -rf $pdir/lib/modules/$version/build
	cd $objtree
	mkdir debian

	(cd $srctree; find . -name Makefile\* -o -name Kconfig\* -o -name \*.pl) > "$objtree/debian/hdrsrcfiles"
	(cd $srctree; find arch/*/include include scripts -type f -o -type l) >> "$objtree/debian/hdrsrcfiles"
	(cd $srctree; find arch/arm64 -name module.lds -o -name Kbuild.platforms -o -name Platform) >> "$objtree/debian/hdrsrcfiles"
	(cd $srctree; find $(find arch/arm64 -name include -o -name scripts -type d) -type f) >> "$objtree/debian/hdrsrcfiles"
	if grep -q '^CONFIG_STACK_VALIDATION=y' .config ; then
		(cd $objtree; find tools/objtool -type f -executable) >> "$objtree/debian/hdrobjfiles"
	fi
	(cd $objtree; find arch/arm64/include Module.symvers include scripts -type f) >> "$objtree/debian/hdrobjfiles"
	if grep -q '^CONFIG_GCC_PLUGINS=y' .config ; then
		(cd $objtree; find scripts/gcc-plugins -name \*.so -o -name gcc-common.h) >> "$objtree/debian/hdrobjfiles"
	fi
	destdir=$pdir/usr/src/linux-headers-$version
	mkdir -p "$destdir"
	(cd $srctree; tar -c -f - -T -) < "$objtree/debian/hdrsrcfiles" | (cd $destdir; tar -xf -)
	(cd $objtree; tar -c -f - -T -) < "$objtree/debian/hdrobjfiles" | (cd $destdir; tar -xf -)
	(cd $objtree; cp .config $destdir/.config) # copy .config manually to be where it's expected to be
	(cd $srctree; cp --parents tools/include/tools/be_byteshift.h $destdir)
	(cd $srctree; cp --parents tools/include/tools/le_byteshift.h $destdir)
	(cd $srctree; cp drivers/dma/dmaengine.h $1/usr/include) # used to build dma
	(cd $srctree; cp drivers/dma/virt-dma.h $1/usr/include)
	find $destdir -name "*.o" -type f -exec rm -rf {} \;
	cd $topdir
	cp -r board/phytium/common/linux-4.19/scripts $destdir
	rm -rf "$objtree/debian"

	ln -sf "/usr/src/linux-headers-$version" "$pdir/lib/modules/$version/build"
}

# $1: $(TARGET_DIR)
# $2: $(LINUX_VERSION_PROBED)
# $3: $(LINUX_DIR)
if [[ $2 = 6.6* ]];then
	deploy_kernel_headers_6_6 $1 $2 $3
elif [[ $2 = 5.10* || $2 = 5.15*  ]];then
	deploy_kernel_headers_5_10 $1 $2 $3
elif [[ $2 = 4.19* ]];then
	deploy_kernel_headers_4_19 $1 $2 $3
fi
