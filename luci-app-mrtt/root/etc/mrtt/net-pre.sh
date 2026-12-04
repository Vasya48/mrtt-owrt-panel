#!/bin/sh
# $1 server_ip  $2 lan_if  $3 table  $4 rule_pref  $5 source_ips (comma/space, optional)
sysctl -qw net.ipv4.ip_forward=1
ip route replace blackhole default metric 1000 table "$3"
ip rule del iif "$2" lookup "$3" 2>/dev/null || true
for ip in $(echo "$5" | tr ',' ' '); do
	[ -n "$ip" ] && ip rule del from "$ip" lookup "$3" 2>/dev/null || true
done
if [ -n "$5" ]; then
	for ip in $(echo "$5" | tr ',' ' '); do
		[ -n "$ip" ] && ip rule add from "$ip" lookup "$3" pref "$4"
	done
else
	ip rule add iif "$2" lookup "$3" pref "$4"
fi
ip rule del to "$1" lookup main pref 90 2>/dev/null || true
ip rule add to "$1" lookup main pref 90
