#!/bin/bash

mkdir -p tmp

RIPE_URL="https://ftp.ripe.net/pub/stats/ripencc/delegated-ripencc-latest"
TMP_FILE="./tmp/ripe-.txt"
OUT_FILE="./install-ru-zone-addresses.rsc"

echo "Скачиваем файл RIPE..."
curl -s "$RIPE_URL" -o "$TMP_FILE"

echo "Парсим подсети РФ..."

# Заголовок rsc файла - удаляем старый список
echo "/ip firewall address-list remove [find list=ru-zone]" > "$OUT_FILE"

# Парсим строки вида: ripencc|RU|ipv4|1.2.3.4|256|...|allocated
grep "ripencc|RU|ipv4|" "$TMP_FILE" | while IFS="|" read -r reg cc type ip count rest; do
    # Переводим count хостов в CIDR префикс
    bits=$(python3 -c "import math; print(32 - int(math.log2($count)))")
    echo "/ip firewall address-list add list=ru-zone address=${ip}/${bits}" >> "$OUT_FILE"
    echo "Добавлена подсеть: ${ip}/${bits}"
done

TOTAL=$(grep -c "add list=ru-zone" "$OUT_FILE")
echo "Готово. Записей: $TOTAL -> $OUT_FILE"

