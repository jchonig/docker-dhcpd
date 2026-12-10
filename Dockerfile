FROM lsiobase/ubuntu:jammy@sha256:05b4bfe5e231f7a3e7ebeda3b47276f16673a86cc7bf1eea0cdb8225b30b5eae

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

# Add configuration files
COPY --chmod=u=rwX,go=rX root /

EXPOSE 67/udp
EXPOSE 647/tcp
EXPOSE 547/udp

VOLUME [ "/config", "/data" ]

