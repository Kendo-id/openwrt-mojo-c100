#!/bin/sh
# Pakai: sh apply.sh <folder-source-openwrt>
set -e
SRC=$(cd "$(dirname "$0")" && pwd)
cd "$1"
T=target/linux/ipq40xx
cp "$SRC/qcom-ipq4018-c-100.dts" $T/files-6.12/arch/arm/boot/dts/qcom/

cat >> $T/image/generic.mk <<'MK'

define Device/mojo_c-100
	$(call Device/FitzImage)
	DEVICE_VENDOR := Mojo
	DEVICE_MODEL := C-100
	SOC := qcom-ipq4018
	KERNEL_SIZE := 4096k
	IMAGE_SIZE := 26624k
	SUPPORTED_DEVICES += glinet,gl-b1300
	DEVICE_PACKAGES := kmod-gpio-pca953x i2c-tools
	IMAGE/sysupgrade.bin := append-kernel | append-rootfs | pad-rootfs | append-metadata
endef
TARGET_DEVICES += mojo_c-100
MK

N=$T/base-files/etc/board.d/02_network
sed -i 's/^\tnetgear,rbs20)$/\tmojo,c-100|\\\n\tnetgear,rbs20)/' $N
grep -q 'mojo,c-100' $N
