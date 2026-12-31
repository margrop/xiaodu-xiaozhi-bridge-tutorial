#!/bin/sh
# Idempotent DNAT/SNAT for XiaoDu speakers -> local fake gateway
# Example IPs use RFC 5737 TEST-NET-1; override via environment variables.
set -eu
PROXY_IP="${PROXY_IP:-192.0.2.10}"
ROUTER_IP="${ROUTER_IP:-192.0.2.1}"
DEVICES="${DEVICES:-192.0.2.76 192.0.2.75}"
GATEWAY_PORT="${GATEWAY_PORT:-8544}"
LAN_IF="${LAN_IF:-br-lan}"

delete_by_prefix() {
  chain="$1"
  nft -a list chain inet fw4 "$chain" | grep 'comment "xiaodu-' | sed -n 's/.*# handle \([0-9]*\)/\1/p' | while read -r h; do
    [ -n "$h" ] && nft delete rule inet fw4 "$chain" handle "$h"
  done
}
delete_by_prefix dstnat
delete_by_prefix srcnat

for DEVICE in $DEVICES; do
  nft insert rule inet fw4 dstnat iifname "$LAN_IF" ip saddr "$DEVICE" tcp dport 443 dnat to "${PROXY_IP}:${GATEWAY_PORT}" comment "xiaodu-dcs-$DEVICE"
  nft add rule inet fw4 srcnat ip saddr "$DEVICE" ip daddr "$PROXY_IP" tcp dport "$GATEWAY_PORT" snat to "$ROUTER_IP" comment "xiaodu-dcs-snat-$DEVICE"
done
echo "Applied idempotent xiaodu rules for: $DEVICES -> $PROXY_IP:$GATEWAY_PORT"
