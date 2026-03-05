#!/bin/bash
# =============================================
# Модуль 3, Задание 3: IPsec (StrongSwan) на BR-RTR
# Запускать на: BR-RTR
# =============================================

echo "=== Установка StrongSwan ==="
apt-get update && apt-get install -y strongswan

echo "=== Настройка IPsec ==="
cat > /etc/strongswan/ipsec.conf << 'EOF'
conn gre
    type=tunnel
    authby=secret
    left=10.5.5.2
    right=10.5.5.1
    leftprotoport=gre
    rightprotoport=gre
    auto=start
    pfs=no
EOF

echo "=== Настройка PSK ==="
cat > /etc/strongswan/ipsec.secrets << 'EOF'
10.5.5.2 10.5.5.1 : PSK "P@ssw0rd"
EOF

echo "=== Запуск StrongSwan ==="
systemctl enable --now strongswan-starter.service

echo "=== Готово ==="
echo ">>> Проверка: tcpdump -i ens18 -n -p esp"
