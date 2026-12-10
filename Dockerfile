FROM lsiobase/ubuntu:resolute@sha256:3049e8baf760cd1a1b65698a9a1691b498e574abef652ceaf2cbe0995dcb882e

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

