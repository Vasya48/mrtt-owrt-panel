#!/bin/sh
# $1 server_ip  $2 lan_if  $3 table  $4 rule_pref  $5 source_ips
ip rule del iif "$2" lookup "$3" 2>/dev/null || true
for ip in $(echo "$5" | tr ',' ' '); do
	[ -n "$ip" ] && ip rule del from "$ip" lookup "$3" 2>/dev/null || true
done
ip rule del to "$1" lookup main pref 90 2>/dev/null || true
ip route flush table "$3" 2>/dev/null || true
