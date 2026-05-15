#!/bin/bash

CIDRMERGE=$(which cidrmerge)

mkdir -p tmp

RIPE_URL="https://ftp.ripe.net/pub/stats/ripencc/delegated-ripencc-latest"
TMP_FILE="./tmp/ripe-.txt"
OUT_FILE="./install-ru-zone-addresses.rsc"

echo "Скачиваем файл RIPE..."
wget -v "$RIPE_URL" -O "$TMP_FILE"

echo "Парсим подсети РФ..."

echo "/ip firewall address-list remove [find list=ru-zone]" > "$OUT_FILE"


if [ -e "${CIDRMERGE}" ]; then
    grep "ripencc|RU|ipv4|" "$TMP_FILE" | awk -F"|" '{
        bits = 32 - int(log($5)/log(2) + 0.5)
        print $4 "/" bits
    }' | "${CIDRMERGE}" | awk '{
        line = "/ip firewall address-list add list=ru-zone address=" $1
        print line >> "'"$OUT_FILE"'"
        print "Добавлена подсеть: " $1
    }'    
else
    echo "NOTE: Рекомендую установить 'cidrmerge' для оптимизации подсетей" >&2
    grep "ripencc|RU|ipv4|" "$TMP_FILE" | awk -F"|" '{
        count = $5
        bits = 32 - int(log(count)/log(2) + 0.5)
        line = "/ip firewall address-list add list=ru-zone address=" $4 "/" bits
        print line >> "'"$OUT_FILE"'"
        print "Добавлена подсеть: " $4 "/" bits
    }'
fi

ORIGIN_SUBNETS=$(grep -c -F "RU|ipv4" "${TMP_FILE}")
RESULT_SUBNETS=$(grep -c -F "add list=ru-zone" "$OUT_FILE")

echo "Готово:"
echo "  Скрипт для mikrotik : $OUT_FILE"
echo "  Кол-во подсетей     : $RESULT_SUBNETS"
echo "  Исходное кол-во     : $ORIGIN_SUBNETS"
echo "  Оптимизированно     : $(( 100 - $RESULT_SUBNETS * 100 / $ORIGIN_SUBNETS ))%"
