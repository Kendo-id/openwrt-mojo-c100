# OpenWrt 25.12.7 untuk Mojo C-100 (percobaan)
Build: tab Actions > build-c100 > Run workflow. Hasil ada di artifact `openwrt-c100`.
Tes pertama WAJIB dari RAM (initramfs) lewat UART, bukan flash.

Flash 1 (mulai 0x180000) dan flash 2 digabung jadi partisi `firmware`. Flash/sysupgrade akan MENIMPA isi flash 2, backup dulu.
