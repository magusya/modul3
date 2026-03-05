#!/bin/bash
# =============================================
# Модуль 3, Задание 4: Межсетевой экран (nftables)
# Запускать на: HQ-RTR и BR-RTR
# =============================================

echo "=== Настройка межсетевого экрана ==="
cat > /etc/nftables/nftables.nft << 'EOF'
#!/usr/sbin/nft

table inet filter {
    chain input {
        type filter hook input priority 0; policy drop;
        log prefix "Dropped Input: " level debug
        iif lo accept
        ct state established,related accept
        tcp dport { 22,514,53,80,443,3015,445,139,88,2026,8080,2049,389 } accept
        udp dport { 53,123,500,4500,88,137,8080,2049 } accept
        ip protocol icmp accept
        ip protocol esp accept
        ip protocol gre accept
        ip protocol ospf accept
    }
    chain forward {
        type filter hook forward priority 0; policy drop;
        log prefix "Dropped forward: " level debug
        iif lo accept
        ct state established,related accept
        tcp dport { 22,514,53,80,443,3015,445,139,88,2026,8080,2049,389 } accept
        udp dport { 53,123,500,4500,88,137,8080,2049 } accept
        ip protocol icmp accept
        ip protocol esp accept
        ip protocol gre accept
        ip protocol ospf accept
    }
    chain output {
        type filter hook output priority 0; policy accept;
    }
}

table inet nat {
    chain postrouting {
        type nat hook postrouting priority srcnat;
        oifname "ens18" masquerade
    }
}
EOF

echo "=== Перезапуск nftables ==="
systemctl restart nftables

echo "=== Проверка правил ==="
nft list ruleset

echo "=== Готово ==="
echo ">>> Политика по умолчанию: DROP для input и forward"
echo ">>> Разрешены: http, https, dns, ntp, icmp, ssh, gre, esp, ospf и др."
