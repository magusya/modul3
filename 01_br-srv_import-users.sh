#!/bin/bash
# =============================================
# Модуль 3, Задание 1: Импорт пользователей в домен
# Запускать на: BR-SRV
# =============================================

echo "=== Монтирование Additional.iso ==="
mount /dev/sr0 /mnt/

echo "=== Проверка файла пользователей ==="
if [ ! -f /mnt/Users.csv ]; then
    echo "ОШИБКА: Файл /mnt/Users.csv не найден!"
    echo ">>> Проверьте наличие образа Additional.iso"
    exit 1
fi

echo "=== Создание скрипта импорта ==="
cat > /var/import.sh << 'SCRIPT'
#!/bin/bash
CSV_FILE="/mnt/Users.csv"
DOMAIN="AU-TEAM.IRPO"
ADMIN_USER="Administrator"
ADMIN_PASS="P@ssw0rd"

while IFS=';' read -r fname lname role phone ou street zip city country password; do
    if [[ "$fname" == "First Name" ]]; then
        continue
    fi
    username=$(echo "${fname:0:1}${lname}" | tr '[:upper:]' '[:lower:]')
    sudo samba-tool ou create "OU=${ou},DC=AU-TEAM,DC=IRPO" --description="${ou} department" 2>/dev/null
    echo "Adding user: $username in OU=$ou"
    sudo samba-tool user add "$username" "$password" \
      --given-name="$fname" \
      --surname="$lname" \
      --job-title="$role" \
      --telephone-number="$phone" \
      --userou="OU=$ou"
done < "${CSV_FILE}"

echo "Complete import"
SCRIPT

echo "=== Запуск импорта ==="
chmod +x /var/import.sh
/var/import.sh

echo "=== Готово ==="
echo ">>> Проверьте пользователей через ADMC на HQ-CLI"
