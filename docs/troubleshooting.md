# Диагностика
- нет /dev/net/tun: opkg install kmod-tun; modprobe tun
- "не удалось поднять TUN": logread на TUNCONF; проверьте password/peer
- нет интернета у клиентов: ip rule (iif br-lan lookup 100), table 100, зона fw4 mrtt (masq/mtu_fix), forwarding lan->mrtt
- DNS/LuCI роутера пропадают: правило должно быть iif br-lan, не from subnet (учтено)
- капча/лимиты VK: клиент сам пауза+перезапуск; попробуйте jitsi или меньше workers
- MAX не поддержан headless (нужен MAX_BOOTSTRAP в stdin)
