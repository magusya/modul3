#!/bin/bash
# =============================================
# Модуль 3, Задание 6: Rsyslog клиент
# Запускать на: HQ-RTR, BR-RTR, BR-SRV
# =============================================

echo "=== Настройка rsyslog клиента ==="

# Раскомментируем модули и добавляем отправку логов
cat > /etc/rsyslog.d/00_common.conf << 'EOF'
module(load="imjournal")
module(load="imuxsock")

*.warn @@192.168.0.1:514
EOF

echo "=== Перезапуск rsyslog ==="
systemctl enable --now rsyslog
systemctl restart rsyslog

echo "=== Готово ==="
echo ">>> Логи уровня warn и выше отправляются на HQ-SRV (192.168.0.1:514)"
