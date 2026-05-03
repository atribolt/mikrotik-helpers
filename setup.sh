#!/bin/bash -e

SRC="$(realpath $(dirname "$0"))"

MIKROT_USER=${MICROT_USER:-admin}
MIKROT_IP=${MICROT_IP:-192.168.88.1}
MIKROT="${MIKROT_USER}@${MIKROT_IP}"

VPN_USER=${VPN_USER}
VPN_PASS=${VPN_PASS}
VPN_SERVER=${VPN_SERVER}
VPN_VIRTUAL_IP=${VPN_VIRTUAL_IP}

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

ssh "${MIKROT}" file add name=certs type=directory
ssh "${MIKROT}" file add name=scripts type=directory

scp "./letsencrypt/*" "${MIKROT}:/certs/"
scp "./install-ru-zone-addresses.rsc" "${MIKROT}:/scripts/"

sed -s "s|<VPN_SERVER>|${VPN_SERVER}|;s|<VPN_USER>|${VPN_USER}|;s|<VPN_PASS>|${VPN_PASS}|;s|<VPN_VIRTUAL_IP>|${VPN_VIRTUAL_IP}|" ./setup-ipsec.rsc.template > setup-ipsec.rsc
scp "./setup-ipsec.rsc" "${MIKROT}:/scripts/"

ssh "${MIKROT}" import file-name=scripts/setup-ipsec.rsc
popd
