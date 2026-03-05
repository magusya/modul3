#!/bin/bash
# =============================================
# Модуль 3, Задание 5: Принт-сервер CUPS на HQ-SRV
# Запускать на: HQ-SRV
# =============================================

echo "=== Установка CUPS ==="
apt-get update && apt-get install -y cups cups-pdf

echo "=== Настройка cupsd.conf ==="
# Замена Listen localhost на адрес сервера
sed -i 's/Listen localhost:631/Listen hq-srv.au-team.irpo:631/' /etc/cups/cupsd.conf

# Разрешение доступа со всех адресов
sed -i '/<Location \/>/,/<\/Location>/ {
    s/Order allow,deny/#Order allow,deny/
    /^#Order allow,deny/a\  Allow all
}' /etc/cups/cupsd.conf

sed -i '/<Location \/admin>/,/<\/Location>/ {
    s/Order allow,deny/#Order allow,deny/
    /^#Order allow,deny/a\  Allow all
}' /etc/cups/cupsd.conf

sed -i '/<Location \/admin\/conf>/,/<\/Location>/ {
    s/Order allow,deny/#Order allow,deny/
    /^#Order allow,deny/a\  Allow all
}' /etc/cups/cupsd.conf

echo "=== Перезапуск CUPS ==="
systemctl enable --now cups
systemctl restart cups

echo "=== Готово ==="
echo ">>> 1. Откройте https://hq-srv.au-team.irpo:631 в браузере на HQ-CLI"
echo ">>> 2. Авторизуйтесь как root"
echo ">>> 3. Добавьте виртуальный PDF-принтер (CUPS-PDF)"
echo ">>>    - Галочка 'Разрешить совместный доступ'"
echo ">>>    - Создать > Generic > Generic CUPS-PDF"
echo ">>> 4. На HQ-CLI: добавить сетевой принтер через утилиту 'Принтеры'"
echo ">>>    Имя сервера: hq-srv"
