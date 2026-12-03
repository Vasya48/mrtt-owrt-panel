#!/bin/sh
set -e
[ "$(id -u)" = 0 ] || { echo "root required"; exit 1; }
/etc/init.d/mrtt stop 2>/dev/null || true
/etc/init.d/mrtt disable 2>/dev/null || true
uci -q delete firewall.mrtt_fwd; uci -q delete firewall.mrtt
uci commit firewall; fw4 reload >/dev/null 2>&1 || true
rm -f /etc/init.d/mrtt /usr/bin/mrtt-client
rm -rf /etc/mrtt /www/luci-static/resources/view/mrtt
rm -f /usr/share/rpcd/acl.d/luci-app-mrtt.json /usr/share/luci/menu.d/luci-app-mrtt.json
rm -rf /tmp/luci-indexcache* /tmp/luci-modulecache* 2>/dev/null || true
/etc/init.d/rpcd restart 2>/dev/null || true
echo "removed; /etc/config/mrtt kept"
