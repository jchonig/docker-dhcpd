FROM lsiobase/ubuntu:jammy@sha256:ff3dd84927f4bab538983d82cd8a0df7fd528d5d008753f6e81fc27b14a6150a

ARG DEBIAN_FRONTEND=noninteractive

ENV \
        DHCPD_IF= \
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
COPY root /

EXPOSE 69/udp
EXPOSE 647/tcp
EXPOSE 547/udp

VOLUME [ "/config", "/data" ]

