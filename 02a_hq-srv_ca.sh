#!/bin/bash
# =============================================
# Модуль 3, Задание 2: Центр сертификации на HQ-SRV
# Запускать на: HQ-SRV
# =============================================

echo "=== Установка OpenSSL с поддержкой ГОСТ ==="
apt-get update && apt-get install -y openssl openssl-gost-engine

echo "=== Включение поддержки ГОСТ ==="
control openssl-gost enabled

echo "=== Создание структуры каталогов CA ==="
mkdir -p /etc/pki/CA/{private,certs,newcerts,crl}
touch /etc/pki/CA/index.txt
echo 1000 > /etc/pki/CA/serial
chmod 700 /etc/pki/CA/private

echo "=== Генерация корневого ключа CA ==="
openssl genpkey \
  -algorithm gost2012_256 \
  -pkeyopt paramset:TCB \
  -out /etc/pki/CA/private/ca.key

echo "=== Создание корневого сертификата CA ==="
echo ">>> Ответы на вопросы: RU, Moscow, Moscow, AU-TEAM, WEB, Enter, Enter"
openssl req -x509 -new -nodes \
  -md_gost12_256 \
  -key /etc/pki/CA/private/ca.key \
  -out /etc/pki/CA/certs/ca.crt \
  -days 3650

echo "=== Генерация ключей для веб-серверов ==="
openssl genpkey \
  -algorithm gost2012_256 \
  -pkeyopt paramset:A \
  -out /etc/pki/CA/private/web.au-team.irpo.key

openssl genpkey \
  -algorithm gost2012_256 \
  -pkeyopt paramset:A \
  -out /etc/pki/CA/private/docker.au-team.irpo.key

echo "=== Создание запросов на сертификат (CSR) ==="
openssl req -new \
  -md_gost12_256 \
  -key /etc/pki/CA/private/web.au-team.irpo.key \
  -out /etc/pki/CA/newcerts/web.au-team.irpo.csr \
  -subj "/CN=web.au-team.irpo"

openssl req -new \
  -md_gost12_256 \
  -key /etc/pki/CA/private/docker.au-team.irpo.key \
  -out /etc/pki/CA/newcerts/docker.au-team.irpo.csr \
  -subj "/CN=docker.au-team.irpo"

echo "=== Подписание сертификатов (30 дней) ==="
openssl x509 -req \
  -in /etc/pki/CA/newcerts/web.au-team.irpo.csr \
  -CA /etc/pki/CA/certs/ca.crt \
  -CAkey /etc/pki/CA/private/ca.key \
  -CAcreateserial \
  -out /etc/pki/CA/certs/web.au-team.irpo.crt \
  -days 30

openssl x509 -req \
  -in /etc/pki/CA/newcerts/docker.au-team.irpo.csr \
  -CA /etc/pki/CA/certs/ca.crt \
  -CAkey /etc/pki/CA/private/ca.key \
  -CAcreateserial \
  -out /etc/pki/CA/certs/docker.au-team.irpo.crt \
  -days 30

echo "=== Копирование сертификатов в NFS-шару ==="
cp /etc/pki/CA/certs/ca.crt /raid/nfs/
cp /etc/pki/CA/certs/web.au-team.irpo.crt /raid/nfs/
cp /etc/pki/CA/certs/docker.au-team.irpo.crt /raid/nfs/
cp /etc/pki/CA/private/web.au-team.irpo.key /raid/nfs/
cp /etc/pki/CA/private/docker.au-team.irpo.key /raid/nfs/
chmod 777 /raid/nfs/web.au-team.irpo.key
chmod 777 /raid/nfs/docker.au-team.irpo.key

echo "=== Готово ==="
echo ">>> Сертификаты скопированы в /raid/nfs/"
echo ">>> Далее запустите 02b на ISP и 02c на HQ-CLI"
