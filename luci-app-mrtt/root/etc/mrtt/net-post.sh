#!/bin/sh
ip rule del iif "$2" lookup "$3" 2>/dev/null || true
ip rule del to "$1" lookup main pref 90 2>/dev/null || true
ip route flush table "$3" 2>/dev/null || true
