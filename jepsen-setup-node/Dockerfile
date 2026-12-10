# See https://salsa.debian.org/jgoerzen/docker-debian-base
# See https://hub.docker.com/r/jgoerzen/debian-base-standard
FROM jgoerzen/debian-base-minimal AS debian-addons
FROM debian:trixie-slim AS jepsen-setup-node

COPY --from=debian-addons /usr/local/preinit/ /usr/local/preinit/
COPY --from=debian-addons /usr/local/bin/ /usr/local/bin/
COPY --from=debian-addons /usr/local/debian-base-setup/ /usr/local/debian-base-setup/

RUN run-parts --exit-on-error --verbose /usr/local/debian-base-setup

ENV container=docker
STOPSIGNAL SIGRTMIN+3

ENV DEBIAN_FRONTEND=noninteractive

# keep Debian up to date
RUN apt-get -qy update && \
    apt-get -qy upgrade

# Basic system stuff
RUN apt-get -qy update && \
    apt-get -qy install apt-transport-https

# Install packages
RUN apt-get -qy update && \
    apt-get -qy install openssh-client

# setup script to be called by setup step in compose
ADD ./jepsen-setup-node.sh /usr/local/bin/jepsen-setup-node.sh
RUN chmod +x /usr/local/bin/jepsen-setup-node.sh

# include the version of Jepsen installed in this image
# inclusion of `date` forces each build to be a unique image,
# which will force ghcr.io to treat it as a new package
ARG JEPSEN_VERSION=0.3.16
RUN mkdir -p /opt/jepsen
RUN echo "${JEPSEN_VERSION} on `date --utc`" > /opt/jepsen/VERSION

CMD ["/usr/local/bin/boot-debian-base"]
