#!/bin/sh
#
# Generate CoreDNS configuration from DNS_MAP environment variable
# Format: DNS_MAP=domain1:dns1:dns2,domain2:dns3

set -e

echo "Generating CoreDNS configuration..."

COREFILE="/config/coredns/Corefile"

# Clear existing config
> "$COREFILE"

# Parse DNS_MAP and generate per-domain configurations
if [ -n "$DNS_MAP" ]; then
    # Use POSIX-compatible shell parameter expansion
    OLD_IFS="$IFS"
    IFS=','
    for mapping in $DNS_MAP; do
        # Extract domain (first field)
        domain=$(echo "$mapping" | cut -d: -f1)

        # Extract all DNS servers (all fields after first)
        dns_servers=$(echo "$mapping" | cut -d: -f2- | tr ':' ' ')

        echo "Configuring domain: $domain -> DNS servers: $dns_servers"

        cat << EOF >> "$COREFILE"
${domain} {
    log
    errors
    forward . ${dns_servers} {
        force_tcp
    }
}

EOF
    done
    IFS="$OLD_IFS"
fi

# Add catch-all fallback using container's resolv.conf
cat << EOF >> "$COREFILE"
. {
    log
    errors
    forward . /etc/resolv.conf
}
EOF

echo "CoreDNS configuration generated:"
cat "$COREFILE"

# Start CoreDNS
exec /usr/bin/coredns -conf "$COREFILE" -dns.port 53
