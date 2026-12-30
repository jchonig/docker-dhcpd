FROM lsiobase/ubuntu:resolute@sha256:6a32937b912aff97b0949e240cb3b727b56000ad0ce06d426708f20852cbbb8b

ARG DEBIAN_FRONTEND=noninteractive

ENV \
	DHCP_IF= \
	DHCP_V6= \
	TZ=UTC

# Set up
RUN \
echo "*** install utilities needed ****" && \
	apt-get update && \
	apt-get upgrade -y && \
	apt-get -y install isc-dhcp-server \
                inotify-tools && \
	echo "**** clean up ****" && \
	apt-get -y clean && \
	apt-get -y autoremove && \
	rm -rf /var/lib/apt/lists/*

# The ubuntu base image ships Canonical's pebble service manager
# outside dpkg, so apt-get upgrade never updates it, and the scan
# reports the Go vulnerabilities in its binary. The image runs s6
# (/init), not pebble, so remove it.
RUN rm -rf /usr/bin/pebble /var/lib/pebble

# Add configuration files
COPY --chmod=u=rwX,go=rX root /

EXPOSE 67/udp
EXPOSE 647/tcp
EXPOSE 547/udp

VOLUME [ "/config", "/data" ]

