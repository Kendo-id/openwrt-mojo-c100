Apply
 · SH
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
	DEVICE_PACKAGES := kmod-gpio-pca953x i2c-tools mdio-tools gpiod-tools \
		block-mount kmod-usb3 kmod-usb-storage kmod-usb-storage-uas \
		kmod-fs-ext4 kmod-fs-vfat kmod-fs-exfat kmod-fs-ntfs3 e2fsprogs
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
 
# trigger LED LAN/WAN (PHY)
L=$T/base-files/etc/board.d/01_leds
sed -i '/^case .*board.* in$/a\
mojo,c-100)\
\tfor i in 0 1; do\
\t\tucidef_set_led_netdev "lan$i" "LAN$i" "90000.mdio-1:03:green:lan-$i" "lan"\
\t\tucidef_set_led_netdev "wan$i" "WAN$i" "90000.mdio-1:04:green:wan-$i" "wan"\
\tdone\
\t;;' $L
grep -q 'mojo,c-100' $L
 
# SSID langsung aktif setelah flash bersih
mkdir -p files/etc/uci-defaults
cat > files/etc/uci-defaults/99-c100-wifi <<'WIFI'
#!/bin/sh
# WiFi terbuka tanpa password.
SSID="Mojo-C100"
 
# radio baru siap setelah driver ath10k termuat, jadi ditunggu di belakang
(
	i=0
	while [ $i -lt 60 ]; do
		uci -q get wireless.default_radio0 >/dev/null &&
			uci -q get wireless.default_radio1 >/dev/null && break
		sleep 2
		/sbin/wifi config
		i=$((i+1))
	done
	for r in 0 1; do
		uci -q get wireless.default_radio$r >/dev/null || continue
		uci set wireless.radio$r.disabled='0'
		uci set wireless.radio$r.country='ID'
		uci set wireless.default_radio$r.disabled='0'
		uci set wireless.default_radio$r.ssid="$SSID"
		uci set wireless.default_radio$r.encryption='none'
	done
	uci commit wireless
	/sbin/wifi reload
) >/dev/null 2>&1 &
exit 0
WIFI
 
# samakan vermagic dengan rilis resmi supaya kmod resmi bisa di-apk add
R=https://downloads.openwrt.org/releases/25.12.7/targets/ipq40xx/generic
H=$(wget -qO- $R/profiles.json | grep -o '"vermagic": *"[0-9a-f]*"' | cut -d'"' -f4)
[ -n "$H" ]
sed -i "/> \$(LINUX_DIR)\/\.vermagic\$/c\\	echo $H > \$(LINUX_DIR)/.vermagic" include/kernel-defaults.mk
 
mkdir -p files/etc/apk/repositories.d
echo "$R/kmods/6.12.122-1-$H/packages.adb" > files/etc/apk/repositories.d/customfeeds.list
 
