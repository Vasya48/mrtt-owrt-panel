# Установка на WH3000 Pro eMMC
Прошивка: openwrt-24.10.6-mediatek-filogic-huasifei_wh3000-squashfs-sysupgrade.bin
eMMC vs NAND: [ -b /dev/mmcblk0 ] && echo eMMC; на NAND есть /proc/mtd. Прошивки не взаимозаменяемы.
Место: бинарник ~20-30МБ, APK ~42МБ в /tmp (RAM 1ГБ). df -h /overlay; при нехватке — extroot.
Установка: wget -qO- .../install.sh | ash ; затем LuCI -> Services -> MRTT.
Проверка: logread -e mrtt | tail; ip -4 addr show mrtt0; ip route show table 100; ip rule.
