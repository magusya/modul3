#!/bin/bash
# =============================================
# Модуль 3, Задание 7: Мониторинг (Prometheus + Grafana) на HQ-SRV
# Запускать на: HQ-SRV
# =============================================

echo "=== Установка Prometheus и Grafana ==="
apt-get update && apt-get install -y prometheus grafana prometheus-node_exporter

echo "=== Добавление DNS записи для мониторинга ==="
echo ">>> Добавьте в зону DNS на HQ-SRV:"
echo ">>> mon IN A 192.168.0.2"
echo ">>> (в файле /etc/bind/zone/au-team.irpo)"

echo "=== Настройка Prometheus ==="
cat > /etc/prometheus/prometheus.yml << 'EOF'
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: 'prometheus'
    static_configs:
      - targets: ['localhost:9090', 'hq-srv:9100', 'br-srv:9100']
EOF

echo "=== Запуск служб ==="
systemctl enable --now prometheus-node_exporter
systemctl enable --now prometheus
systemctl enable --now grafana-server

echo "=== Готово ==="
echo ""
echo ">>> Настройка Grafana (вручную):"
echo ">>> 1. Откройте http://hq-srv:3000 (admin/admin)"
echo ">>> 2. Смените пароль на P@ssw0rd"
echo ">>> 3. Профиль > Profile > язык на русский"
echo ">>> 4. Подключения > Источники данных > Добавить > Prometheus"
echo ">>>    Server URL: http://localhost:9090"
echo ">>> 5. Дашборды > Импорт > ID: 11074"
echo ">>>    Выберите источник Prometheus > Импорт"
echo ">>> 6. Переименуйте дашборд в 'Информация по серверам'"
echo ""
echo ">>> Не забудьте запустить node_exporter на BR-SRV (скрипт 07b)"
