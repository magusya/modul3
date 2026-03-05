#!/bin/bash
# =============================================
# Модуль 3, Задание 7: Node Exporter на BR-SRV
# Запускать на: BR-SRV (и любых других клиентах мониторинга)
# =============================================

echo "=== Установка node_exporter ==="
apt-get update && apt-get install -y prometheus-node_exporter

echo "=== Запуск node_exporter ==="
systemctl enable --now prometheus-node_exporter

echo "=== Готово ==="
echo ">>> Метрики доступны на порту 9100"
