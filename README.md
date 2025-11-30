# WireSocks

<a href="https://twitter.com/_cablethief"><img src="https://img.shields.io/badge/twitter-%40_cablethief-blue.svg" alt="@_cablethief" height="18"></a>  <a href="https://github.com/sensepost/wiresocks/actions/workflows/docker-image.yml"><img src="https://github.com/sensepost/wiresocks/actions/workflows/docker-image.yml/badge.svg" alt="docker builds" height="18"></a>

Docker-compose and Dockerfile to setup a wireguard VPN connection, forcing specific TCP traffic through a socks proxy.

I set this up after fighting with socks proxies and Windows offensive tooling.

The intention is to facilitate tooling on Windows and MacOS that ignore things like [proxychains](https://github.com/rofl0r/proxychains-ng), [proxifier](https://www.proxifier.com/), and [proxycap](https://www.proxycap.com/). This is done by leveraging a wireguard to VPN to a Linux host running this project which has routing setup to force traffic via [tun2socks](https://github.com/xjasonlyu/tun2socks) into a Socks5 proxy.  

## Warning

`docker-compose` provided by ubuntu (and other distributions) is old and doesnt support versions that allow networking fancyness. Please make sure you are using a recent version `of docker-compose`. One way to check if you have a recent enough version is to run `docker compose version`. If either the command is not available, or the version reported is not at least version 2.10+, then you need to upgrade.

## Usage

### Basic Setup (wiresocks + CoreDNS only)

Copy `.env` and configure it for your environment:

```bash
# Edit .env with your proxy and target network configuration
vim .env
```

Start the core services (wiresocks + CoreDNS):

```bash
docker compose up -d
```

This gives you:
- **wiresocks**: TUN interface routing specific networks through a SOCKS proxy
- **CoreDNS**: DNS server with per-domain forwarding

You can now point any client to use this setup via:
- Routes: Configure your client to route `TARGET_ROUTES` through the Docker host
- DNS: Set DNS to the Docker host IP

### With WireGuard (optional)

To add WireGuard VPN access, start with the `wireguard` profile:

```bash
docker compose --profile wireguard up -d
```

WireGuard peer configs will be generated in `./config/peer*` directories. Import these into your WireGuard client.

**Note:** Add `PersistentKeepalive = 25` to the `[Peer]` section if you experience random timeouts.

### With Attack Tools (optional)

To include a container with pre-installed attack tools:

```bash
docker compose --profile attacker up -d
docker exec -it attacker bash
```

### All Services

```bash
docker compose --profile wireguard --profile attacker up -d
```

### Logs

View logs from tun2socks to check what is being proxied:

```bash
docker compose logs -f wiresocks
```

View CoreDNS query logs:

```bash
docker compose logs -f coredns
```

### DNS Configuration

CoreDNS forwards DNS queries for specific domains to designated DNS servers. Configure in `.env`:

```bash
# Single DNS server per domain
DNS_MAP=crimson7labs.local:10.75.20.3,contoso.local:10.75.30.5

# Multiple DNS servers per domain (failover)
DNS_MAP=crimson7labs.local:10.75.20.3:10.75.20.4,contoso.local:10.75.30.5
```

Queries for unlisted domains use the container's default DNS (`/etc/resolv.conf`).

## Technical Details

### Architecture

```
┌─────────────────────────────────────────────────┐
│              wiresocks container                │
│  ┌──────────┐  ┌──────────┐  ┌──────────────┐  │
│  │tun2socks │  │ CoreDNS  │  │  WireGuard   │  │
│  │          │  │          │  │  (optional)  │  │
│  │  (TUN)   │  │  (DNS)   │  │              │  │
│  └──────────┘  └──────────┘  └──────────────┘  │
│       │             │                │          │
│       └─────────────┴────────────────┘          │
│          shared network namespace               │
└─────────────────────────────────────────────────┘
                      │
                      ▼
              SOCKS5 Proxy
```

### Container Services

#### 1. wiresocks (tun2socks)
- Creates TUN interface with `NET_ADMIN` capability
- Routes `TARGET_ROUTES` through SOCKS proxy
- All other containers share this network namespace via `network_mode: container:wiresocks`

**Key environment variables:**
- `PROXY_ADDRESS`: SOCKS proxy URI (e.g., `socks5://host.docker.internal:1080`)
- `TUN_INCLUDED_ROUTES`: Comma-separated network ranges to route through TUN

#### 2. CoreDNS
- Standalone DNS server (shares wiresocks network namespace)
- Per-domain DNS forwarding with failover support
- Configured via `DNS_MAP` environment variable
- Listens on `127.0.0.1:53` (available to all containers sharing the namespace)

#### 3. WireGuard (optional)
- Provides VPN access to the proxied network
- Shares wiresocks network namespace
- Enabled via `--profile wireguard`
- Configs generated in `./config/peer*`

#### 4. Attacker (optional)
- Pre-configured tools container
- Shares wiresocks network namespace
- Enabled via `--profile attacker`

### Sharing the Network Namespace

Any container can use the wiresocks setup with:

```yaml
services:
  my-service:
    image: my-image
    network_mode: container:wiresocks
    depends_on:
      coredns:
        condition: service_healthy
```

This gives the container:
- Access to the TUN interface and routes
- DNS resolution via CoreDNS
- Transparent SOCKS proxying for `TARGET_ROUTES`

## Other

### Thanks

The original idea used Darkks [redsocks](https://github.com/darkk/redsocks/) which is amazing!

This version uses the equally amazing [tun2socks](https://github.com/xjasonlyu/tun2socks) by xjasonlyu!

Uses [LinuxServers wireguard](https://github.com/linuxserver/docker-wireguard) image to setup the wireguard vpn to connect into the socks network

## license

`WireSocks` is licensed under a [GNU General Public v3 License](https://www.gnu.org/licenses/gpl-3.0.en.html). Permissions beyond the scope of this license may be available at <http://sensepost.com/contact/>.
