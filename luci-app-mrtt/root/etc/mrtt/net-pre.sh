#!/bin/sh
# $1 server_ip  $2 lan_if  $3 table
sysctl -qw net.ipv4.ip_forward=1
ip route replace blackhole default metric 1000 table "$3"
ip rule del iif "$2" lookup "$3" 2>/dev/null || true
ip rule add iif "$2" lookup "$3" pref 100
ip rule del to "$1" lookup main pref 90 2>/dev/null || true
ip rule add to "$1" lookup main pref 90
