# MRTT-OWRT-Panel

LuCI panel + service integration for the MRTT tunnel (via TURN servers of VK / MAX / Jitsi
calls) on OpenWrt routers. Integration architecture follows csqtt-owrt-panel; the core is
the native Rust client of Infinity2346/MRTT-V2.

## Target hardware (eMMC)
- Huasifei WH3000 / WH3000 Pro eMMC (MT7981A, 2x Cortex-A53, 1 GB DDR4, eMMC)
- Official OpenWrt 24.10.x, mediatek/filogic, aarch64_cortex-a53, musl, fw4
- Image: openwrt-24.10.6-mediatek-filogic-huasifei_wh3000-squashfs-sysupgrade.bin

> eMMC and NAND are NOT interchangeable. This fork is tuned for eMMC.

## Quick install (SSH root on the router)

    wget -T 30 -qO- https://raw.githubusercontent.com/Vasya48/mrtt-owrt-panel/main/install.sh | ash

Then: LuCI -> Services -> MRTT; import an mrtt:// link or set server/password/vk; enable; start.

## Features
- Static aarch64-musl mrtt-client binary (from APK assets/mrtt-exit-client-arm64, or CI).
- procd + UCI /etc/config/mrtt, auto-restart on core exit codes.
- --exit-tun/--exit-hook: mrtt0 interface, policy routing for LAN, leak protection.
- fw4 zone (masq + MSS + forward lan->mrtt), survives fw4 reload.
- WebCrypto import of mrtt:// links directly in LuCI.
- Headless transports: VK (manual hash) and Jitsi (no credentials).

## Layout
- install.sh / uninstall.sh - installer and removal
- luci-app-mrtt/ - LuCI panel + procd + UCI + hooks
- bin/ - prebuilt aarch64-musl client + SHA-256
- core/ - build the core from MRTT sources
- tools/ - decode mrtt:// on a PC
- docs/ - eMMC install, troubleshooting

## License
Integration: MIT. MRTT core: PolyForm Noncommercial 1.0.0 (Infinity2346/MRTT-V2). See NOTICE.md.
