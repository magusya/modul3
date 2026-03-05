#!/bin/bash
# =============================================
# Модуль 3, Задание 9: Fail2ban для SSH на HQ-SRV
# Запускать на: HQ-SRV
# =============================================

echo "=== Установка fail2ban ==="
apt-get update && apt-get install -y fail2ban

echo "=== Настройка fail2ban ==="
cat > /etc/fail2ban/jail.local << 'EOF'
[sshd]
enabled = true
port    = 2026
logpath = /var/log/auth.log
backend = systemd
filter  = sshd
action  = nftables[name=SSH, port=2026, protocol=tcp]
maxretry = 2
bantime = 1m
EOF

echo "=== Запуск fail2ban ==="
systemctl enable --now fail2ban

echo "=== Проверка статуса ==="
fail2ban-client status sshd

echo "=== Готово ==="
echo ">>> При 3 неудачных попытках SSH — бан на 1 минуту"
echo ">>> Проверка: fail2ban-client status sshd"
