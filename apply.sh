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
	DEVICE_DTS_CONFIG := config@ap.dk01.1-c1
	KERNEL_SIZE := 4096k
	IMAGE_SIZE := 64000k
	DEVICE_PACKAGES := kmod-gpio-pca953x i2c-tools
	IMAGE/sysupgrade.bin := append-kernel | append-rootfs | pad-rootfs | append-metadata
endef
TARGET_DEVICES += mojo_c-100
MK

# gabungkan dua chip SPI NOR (mtd-concat)
echo 'CONFIG_MTD_VIRT_CONCAT=y' >> $T/config-6.12

# board file WiFi (data WP8331), menimpa board-2.bin bawaan
mkdir -p files/lib/firmware/ath10k/QCA4019/hw1.0
cp "$SRC/board-2.bin" files/lib/firmware/ath10k/QCA4019/hw1.0/board-2.bin

N=$T/base-files/etc/board.d/02_network
# port: lan (swport4) dan wan (swport5)
sed -i '0,/^\t\*)$/s//\tmojo,c-100)\n\t\tucidef_set_interfaces_lan_wan "lan" "wan"\n\t\t;;\n&/' $N
grep -q 'mojo,c-100' $N
