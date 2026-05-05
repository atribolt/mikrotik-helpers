#!/bin/bash -e

SRC="$(realpath $(dirname "$0"))"

source "$SRC/.env"

if [ -z "${VPN_USER}" ]; then
    echo "VPN_USER required" >&2
    exit 1
fi
if [ -z "${VPN_PASS}" ]; then
    echo "VPN_PASS required" >&2
    exit 1
fi
if [ -z "${VPN_SERVER}" ]; then
    echo "VPN_SERVER required" >&2
    exit 1
fi
if [ -z "${VPN_VIRTUAL_IP}" ]; then
    echo "VPN_VIRTUAL_IP required" >&2
    exit 1
fi


pushd "$SRC"
mkdir -p letsencrypt

curl https://letsencrypt.org/certs/isrgrootx1.pem -o letsencrypt/letsencrypt_1.pem
curl https://letsencrypt.org/certs/2024/r13.pem -o letsencrypt/letsencrypt_2.pem

./parse-ripe-ruzone.sh
sed "s|<VPN_SERVER>|${VPN_SERVER}|;s|<VPN_USER>|${VPN_USER}|;s|<VPN_PASS>|${VPN_PASS}|;s|<VPN_VIRTUAL_IP>|${VPN_VIRTUAL_IP}|" ./setup-ipsec.rsc.template > setup-ipsec.rsc


echo "Create remote directories..."
ssh "${MIKROT}" file add name=certs type=directory ';' file add name=scripts type=directory

echo "Copy scripts to Mikrotik..."
scp "./letsencrypt/letsencrypt_1.pem" "./letsencrypt/letsencrypt_2.pem" "${MIKROT}:/certs/"
scp "./setup-ipsec.rsc" "./install-ru-zone-addresses.rsc" "${MIKROT}:/scripts/"

echo "Run setup..."
ssh "${MIKROT}" import verbose=yes file-name=scripts/setup-ipsec.rsc
popd
