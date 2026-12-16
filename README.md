# docker-dhcpd

A container running [ISC DHCP Server](https://www.isc.org/dhcp/).

Image hosted at: `ghcr.io/jchonig/dhcpd`

## Usage

### docker

```sh
docker create \
  --name=dhcpd \
  -e TZ=Europe/London \
  -e DHCP_IF=eth0 \
  --net host \
  --restart unless-stopped \
  -v ./config:/config \
  -v ./data:/data \
  ghcr.io/jchonig/dhcpd
```

### docker-compose

Compatible with docker-compose v2 schemas.

```yaml
---
version: "2"
services:
  dhcpd:
    image: ghcr.io/jchonig/dhcpd
    container_name: dhcpd
    environment:
      - TZ=Europe/London
      - DHCP_IF=eth0
    volumes:
      - </path/to/appdata/config>:/config
      - dhcpd_data:/data
    network_mode: host
    restart: unless-stopped

...

volumes:
  dhcpd_data
```

## Parameters

### Ports (--expose)

| Port    | Function            |
| ------  | --------            |
| 67/udp  | DHCPD port          |
| 547/udp | DHCPv6 port         |
| 647/tcp | DHCPD failover port |

dhcpd needs host networking (`--net host`) to receive DHCP broadcasts,
so these ports are documentation only and aren't published with `-p`.

### Environment Variables (-e)

| Env       | Function                                      |
|-----------|-----------------------------------------------|
| PUID=1000 | for UserID                                    |
| PGID=1000 | for GroupID                                   |
| TZ=UTC    | Specify a timezone to use, e.g. UTC           |
| DHCP_IF=  | Default interface for isc-dhcp-server         |
| DHCP_V6=  | Set to `true` to run DHCPv6 instead of DHCPv4 |

### Volume Mappings (-v)

| Volume  | Function                                     |
|---------|----------------------------------------------|
| /config | All the config files reside here             |
| /data   | Persistent volume containing the leases file |

### Application Setup

- If `/config/dhcpd.conf` (or `/config/dhcpd6.conf` with `DHCP_V6=true`)
  doesn't exist, the Ubuntu default is installed there as a starting
  point. It has no subnets, so dhcpd won't start until you add one.
- Environment variables can also be passed in a file named `env` in
  the `config` directory. This file is sourced by the shell.
- /config will be monitored for changes.  When these occur, the
  dhcp-server daemon will be restarted.

## Updates and security

- [Renovate](https://docs.renovatebot.com) opens pull requests for new
  base images (the lsiobase image is pinned by digest, so each rebuild
  of it is a pull request) and GitHub Actions versions. CI builds
  those pull requests but doesn't publish an image for Renovate's
  branches.
- The daily scheduled build only builds and pushes when the published
  image has Ubuntu package updates; the image runs `apt-get upgrade`
  when it is built. Run the Build and Push workflow by hand with
  `force` to push anyway.
- A scan runs [Trivy](https://trivy.dev) daily, and after each build
  from `master`, on the published image, and reports fixable HIGH and
  CRITICAL vulnerabilities in the repository's Security tab. The scan
  fails while any are found; a rebuild fixes them.
- The image removes `/usr/bin/pebble`, which the ubuntu base image
  ships outside dpkg. Nothing in the image uses it, and since
  `apt-get upgrade` can't update it, its Go vulnerabilities would
  otherwise fail the scan until Canonical rebuilt the base image.
