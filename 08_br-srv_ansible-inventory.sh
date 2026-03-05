#!/bin/bash
# =============================================
# Модуль 3, Задание 8: Инвентаризация через Ansible
# Запускать на: BR-SRV
# =============================================

echo "=== Монтирование Additional.iso ==="
mount /dev/sr0 /mnt/ 2>/dev/null

echo "=== Копирование плейбука ==="
if [ -f /mnt/playbook/get_hostname_address.yml ]; then
    cp /mnt/playbook/get_hostname_address.yml /etc/ansible/
else
    echo ">>> Файл плейбука не найден в образе, создаём вручную"
fi

echo "=== Создание плейбука инвентаризации ==="
cat > /etc/ansible/get_hostname_address.yml << 'EOF'
- name: Инвентаризация
  hosts: HQ-SRV, HQ-CLI
  tasks:
    - name: Получение данных с хоста
      copy:
        dest: "/etc/ansible/PC-INFO/{{ ansible_hostname }}.yml"
        content: |
          Hostname: {{ ansible_hostname }}
          IP_Address: {{ ansible_default_ipv4.address }}
      delegate_to: localhost
EOF

echo "=== Создание директории для отчётов ==="
mkdir -p /etc/ansible/PC-INFO

echo "=== Запуск плейбука ==="
ansible-playbook /etc/ansible/get_hostname_address.yml

echo "=== Проверка результатов ==="
echo "--- HQ-SRV ---"
cat /etc/ansible/PC-INFO/hq-srv.yml 2>/dev/null || echo "Файл не создан"
echo "--- HQ-CLI ---"
cat /etc/ansible/PC-INFO/hq-cli.yml 2>/dev/null || echo "Файл не создан"

echo "=== Готово ==="
