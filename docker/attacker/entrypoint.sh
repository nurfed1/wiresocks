#!/bin/sh
# Configure routing to use wiresocks as default gateway and set DNS to CoreDNS

set -e

# Find wiresocks IP dynamically
WIRESOCKS_IP=$(getent hosts wiresocks | awk '{ print $1 }')

if [ -z "$WIRESOCKS_IP" ]; then
    echo "ERROR: Cannot resolve wiresocks hostname"
    exit 1
fi

echo "Setting default gateway to wiresocks at $WIRESOCKS_IP"

# Delete default route if exists
ip route del default 2>/dev/null || true

# Add wiresocks as default gateway
ip route add default via "$WIRESOCKS_IP"

# Configure DNS to use CoreDNS (listening on wiresocks container at 127.0.0.1:53)
echo "Configuring DNS to use CoreDNS at $WIRESOCKS_IP"

# Extract search domains from DNS_MAP (domain1:dns1:dns2,domain2:dns3 -> domain1 domain2)
SEARCH_DOMAINS=""
if [ -n "$DNS_MAP" ]; then
  SEARCH_DOMAINS=$(echo "$DNS_MAP" | tr ',' '\n' | cut -d: -f1 | tr '\n' ' ' | sed 's/ $//')
fi

# Build resolv.conf
{
  echo "nameserver $WIRESOCKS_IP"
  if [ -n "$SEARCH_DOMAINS" ]; then
    echo "search $SEARCH_DOMAINS"
  fi
  echo "options ndots:1"
} > /etc/resolv.conf

# Execute the command
exec "$@"
