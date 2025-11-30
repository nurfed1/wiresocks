FROM alpine:latest

# Install CoreDNS from Alpine repositories
RUN apk add --no-cache coredns bash

# Create writable config directory for nobody user
RUN mkdir -p /config/coredns && chown nobody:nobody /config/coredns

COPY --chmod=755 entrypoint.sh /entrypoint.sh

USER nobody

ENTRYPOINT ["/entrypoint.sh"]
