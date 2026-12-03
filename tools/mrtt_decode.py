#!/usr/bin/env python3
# Decode mrtt:// link on a PC.  pip install cryptography
import base64, hashlib, sys
from urllib.parse import urlparse, parse_qs
from cryptography.hazmat.primitives.ciphers.aead import AESGCM

def decode(link):
    raw = base64.urlsafe_b64decode(link.strip()[7:] + "==")
    key = hashlib.sha256(b"mrtt-chiper-key").digest()
    pt = AESGCM(key).decrypt(raw[:12], raw[12:], None).decode()
    q = parse_qs(urlparse(pt.replace("connect?", "http://x/?")).query)
    return {k: v[0] for k, v in q.items()}

if __name__ == "__main__":
    d = decode(sys.argv[1]); print(d)
    print("uci set mrtt.global.server='%s'" % d.get("host",""))
    print("uci set mrtt.global.port='%s'" % d.get("peer","46000"))
    print("uci set mrtt.global.password='%s'" % d.get("password",""))
    if d.get("hashes"): print("uci set mrtt.global.vk='%s'" % d["hashes"].replace("+",","))
    if d.get("jitsi"):
        print("uci set mrtt.global.transport='jitsi'"); print("uci set mrtt.global.jitsi='%s'" % d["jitsi"])
    print("uci set mrtt.global.enabled=1; uci commit mrtt; /etc/init.d/mrtt start")
