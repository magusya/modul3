#!/bin/bash
# =============================================
# Модуль 3, Задание 2: Настройка HTTPS на ISP (nginx)
# Запускать на: ISP
# =============================================

echo "=== Включение поддержки ГОСТ ==="
control openssl-gost all

echo "=== Копирование сертификатов с HQ-SRV ==="
mkdir -p /etc/nginx/ssl
scp -P 2026 sshuser@172.16.1.1:/raid/nfs/web.au-team.irpo.crt /etc/nginx/ssl/
scp -P 2026 sshuser@172.16.1.1:/raid/nfs/web.au-team.irpo.key /etc/nginx/ssl/
scp -P 2026 sshuser@172.16.1.1:/raid/nfs/docker.au-team.irpo.crt /etc/nginx/ssl/
scp -P 2026 sshuser@172.16.1.1:/raid/nfs/docker.au-team.irpo.key /etc/nginx/ssl/

echo "=== Обновление конфигурации nginx (HTTPS) ==="
cat > /etc/nginx/sites-enabled.d/revers.conf << 'EOF'
server {
    listen 443 ssl;
    server_name web.au-team.irpo;

    ssl_certificate /etc/nginx/ssl/web.au-team.irpo.crt;
    ssl_certificate_key /etc/nginx/ssl/web.au-team.irpo.key;
    ssl_ciphers GOST2012-GOST8912-GOST8912:HIGH:MEDIUM;
    ssl_protocols TLSv1 TLSv1.1 TLSv1.2;
    ssl_prefer_server_ciphers on;

    location / {
        auth_basic "Restricted area";
        auth_basic_user_file /etc/nginx/.htpasswd;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $remote_addr;
        proxy_pass http://172.16.1.1:8080;
    }
}

server {
    listen 443 ssl;
    server_name docker.au-team.irpo;

    ssl_certificate /etc/nginx/ssl/docker.au-team.irpo.crt;
    ssl_certificate_key /etc/nginx/ssl/docker.au-team.irpo.key;
    ssl_ciphers GOST2012-GOST8912-GOST8912:HIGH:MEDIUM;
    ssl_protocols TLSv1 TLSv1.1 TLSv1.2;
    ssl_prefer_server_ciphers on;

    location / {
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $remote_addr;
        proxy_pass http://172.16.2.1:8080;
    }
}
EOF

echo "=== Проверка конфигурации nginx ==="
nginx -t

echo "=== Перезапуск nginx ==="
systemctl restart nginx

echo "=== Готово ==="
