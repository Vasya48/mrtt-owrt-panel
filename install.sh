#!/bin/sh
# MRTT-OWRT-Panel installer (WH3000 Pro eMMC / aarch64_cortex-a53 / musl)
set -e
REPO="Vasya48/mrtt-owrt-panel"
BRANCH="main"
MRTT_REL="mrtt-1.0-beta1-9"
APK="app-arm64-v8a-maxTest.apk"
APK_URL="https://github.com/Infinity2346/MRTT-V2/releases/download/$MRTT_REL/$APK"
BIN_URL="https://github.com/$REPO/releases/latest/download/mrtt-client-aarch64.gz"
LOCAL_BIN=""; NO_PANEL=0
for a in "$@"; do case "$a" in
  --local-bin=*) LOCAL_BIN="${a#*=}" ;; --no-panel) NO_PANEL=1 ;; --repo=*) REPO="${a#*=}" ;;
esac; done
say(){ echo "[ok] $*"; }
warn(){ echo "[!] $*"; }
die(){ echo "[x] $*" >&2; exit 1; }
[ "$(id -u)" = 0 ] || die "root required"
[ "$(uname -s)" = Linux ] || die "Linux/OpenWrt required"
[ "$(uname -m)" = aarch64 ] || die "need aarch64 (MT7981)"
[ -e /lib/ld-musl-aarch64.so.1 ] && say "musl aarch64" || warn "musl not detected explicitly"
STORAGE=unknown; [ -b /dev/mmcblk0 ] && STORAGE=eMMC
grep -qi nand /proc/mtd 2>/dev/null && STORAGE=NAND
say "storage: $STORAGE"; [ "$STORAGE" = eMMC ] || warn "fork tuned for eMMC; see docs"
FREE_KB=$(df -k /overlay 2>/dev/null | awk 'NR==2{print $4}')
[ -n "$FREE_KB" ] && [ "$FREE_KB" -lt 60000 ] && warn "low /overlay space: ${FREE_KB}KB"
say "deps..."
PKGS="kmod-tun ip-full curl ca-bundle unzip"
if command -v opkg >/dev/null 2>&1; then opkg update >/dev/null 2>&1 || true; opkg install $PKGS
elif command -v apk >/dev/null 2>&1; then apk update >/dev/null 2>&1 || true; apk add $PKGS
else die "no opkg/apk"; fi
[ -c /dev/net/tun ] || modprobe tun 2>/dev/null || true
[ -c /dev/net/tun ] || die "no /dev/net/tun (kmod-tun)"
SRCDIR=""
if [ -d ./luci-app-mrtt/root ]; then SRCDIR="$(pwd)"; say "local files"
else
  say "fetch fork..."
  curl -fL "https://codeload.github.com/$REPO/tar.gz/refs/heads/$BRANCH" -o /tmp/mrtt-src.tgz || die "repo fetch failed"
  tar -xzf /tmp/mrtt-src.tgz -C /tmp
  SRCDIR="$(find /tmp -maxdepth 1 -type d -name '*mrtt-owrt-panel*' | head -n1)"
  [ -d "$SRCDIR/luci-app-mrtt" ] || die "luci-app-mrtt not found"
fi
say "binary..."
mkdir -p /tmp/mrtt-bin; GOT=0
if [ -n "$LOCAL_BIN" ] && [ -f "$LOCAL_BIN" ]; then cp "$LOCAL_BIN" /tmp/mrtt-bin/mrtt-client; GOT=1
else
  if curl -fL "$BIN_URL" -o /tmp/mrtt-bin/mrtt-client.gz 2>/dev/null; then gunzip -f /tmp/mrtt-bin/mrtt-client.gz && GOT=1; fi
  if [ "$GOT" = 0 ]; then
    warn "fallback: extract from APK (~42MB)..."
    curl -fL "$APK_URL" -o /tmp/mrtt.apk || die "apk fetch failed"
    unzip -o /tmp/mrtt.apk "assets/mrtt-exit-client-arm64" -d /tmp/mrtt-x || die "asset missing"
    cp /tmp/mrtt-x/assets/mrtt-exit-client-arm64 /tmp/mrtt-bin/mrtt-client
    rm -rf /tmp/mrtt.apk /tmp/mrtt-x; GOT=1
  fi
fi
[ "$GOT" = 1 ] || die "no binary"
MACHINE=$(od -An -tx1 -j18 -N2 /tmp/mrtt-bin/mrtt-client | tr -d ' \n')
[ "$MACHINE" = b700 ] || warn "ELF machine=$MACHINE (want b700=aarch64)"
install -m755 /tmp/mrtt-bin/mrtt-client /usr/bin/mrtt-client; rm -rf /tmp/mrtt-bin
say "deploy files..."
cp -a "$SRCDIR/luci-app-mrtt/root/." /
chmod +x /etc/init.d/mrtt /etc/mrtt/net-pre.sh /etc/mrtt/net-post.sh
if [ "$NO_PANEL" = 0 ]; then
  mkdir -p /www/luci-static/resources/view/mrtt
  cp -a "$SRCDIR/luci-app-mrtt/htdocs/luci-static/resources/view/mrtt/." /www/luci-static/resources/view/mrtt/
fi
say "fw4 zone..."
uci -q delete firewall.mrtt
uci set firewall.mrtt=zone; uci set firewall.mrtt.name='mrtt'
uci add_list firewall.mrtt.device='mrtt0'
uci set firewall.mrtt.masq='1'; uci set firewall.mrtt.mtu_fix='1'
uci set firewall.mrtt.input='ACCEPT'; uci set firewall.mrtt.output='ACCEPT'; uci set firewall.mrtt.forward='ACCEPT'
uci -q delete firewall.mrtt_fwd
uci set firewall.mrtt_fwd=forwarding; uci set firewall.mrtt_fwd.src='lan'; uci set firewall.mrtt_fwd.dest='mrtt'
uci commit firewall; fw4 reload >/dev/null 2>&1 || warn "fw4 reload error"
/etc/init.d/mrtt enable
rm -rf /tmp/luci-indexcache* /tmp/luci-modulecache* 2>/dev/null || true
case "$SRCDIR" in /tmp/*) rm -rf "$SRCDIR" /tmp/mrtt-src.tgz ;; esac
say "done."
echo "Next: LuCI -> Services -> MRTT; import mrtt:// or set server/password/vk; enable; start."
echo "CLI: uci set mrtt.global.enabled=1; uci commit mrtt; /etc/init.d/mrtt start"
