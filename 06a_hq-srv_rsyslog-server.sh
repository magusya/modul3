#!/bin/bash
# =============================================
# Модуль 3, Задание 6: Rsyslog сервер на HQ-SRV
# Запускать на: HQ-SRV
# =============================================

echo "=== Настройка rsyslog сервера ==="
cat > /etc/rsyslog.d/00_common.conf << 'EOF'
module(load="imjournal")
module(load="imuxsock")
module(load="imtcp")
input(type="imtcp" port="514")

if $fromhost-ip contains '192.168.0.62' then {
  *.warn /opt/hq-rtr/hq-rtr.log
}
if $fromhost-ip contains '10.5.5.2' then {
  *.warn /opt/br-rtr/br-rtr.log
}
if $fromhost-ip contains '192.168.1.1' then {
  *.warn /opt/br-srv/br-srv.log
}
EOF

echo "=== Создание каталогов для логов ==="
mkdir -p /opt/hq-rtr /opt/br-rtr /opt/br-srv
touch /opt/hq-rtr/hq-rtr.log
touch /opt/br-rtr/br-rtr.log
touch /opt/br-srv/br-srv.log

echo "=== Настройка ротации логов ==="
cat >> /etc/logrotate.conf << 'EOF'

/opt/hq-rtr/*.log
/opt/br-rtr/*.log
/opt/br-srv/*.log
{
    minsize 10M
    rotate 4
    weekly
    compress
    missingok
}
EOF

echo "=== Запуск служб ==="
systemctl enable --now rsyslog
systemctl enable --now logrotate.timer

echo "=== Проверка ротации (dry-run) ==="
logrotate -d /etc/logrotate.conf

echo "=== Готово ==="
echo ">>> Теперь настройте клиенты (скрипт 06b) на HQ-RTR, BR-RTR, BR-SRV"
