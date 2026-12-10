FROM jgoerzen/debian-base-minimal AS debian-addons
FROM debian:trixie-slim AS jepsen-control-node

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

ENV LEIN_ROOT=true

#
# Jepsen dependencies
#
RUN apt-get -qy update && \
    apt-get -qy install \
    colorized-logs curl dos2unix emacs git gnuplot graphviz htop iputils-ping less libjna-java openjdk-25-jdk pssh screen vim wget

RUN wget https://codeberg.org/leiningen/leiningen/raw/branch/stable/bin/lein && \
    mv lein /usr/bin && \
    chmod +x /usr/bin/lein && \
    lein self-install

# install currently released Jepsen
WORKDIR /jepsen
ADD ./project.clj ./project.clj
RUN lein deps
WORKDIR /
RUN rm -rf /jepsen

# build/install latest Jepsen from GitHub repository
ARG REPO_URL=https://github.com/jepsen-io/jepsen.git
ARG REPO_BRANCH=main
WORKDIR /jepsen
RUN git clone -b $REPO_BRANCH --depth 1 --single-branch $REPO_URL
WORKDIR /jepsen/jepsen/jepsen
RUN lein install
WORKDIR /
RUN rm -rf /jepsen

# setup script to be run at boot
ADD ./jepsen-control-node.sh /usr/local/bin/jepsen-control-node.sh
RUN chmod +x /usr/local/bin/jepsen-control-node.sh

# setup done by systemd
ADD ./jepsen-control-node.service /etc/systemd/system/jepsen-control-node.service
RUN systemctl enable jepsen-control-node.service

# friendly login
ADD ./bashrc /root/.bashrc
RUN dos2unix /root/.bashrc

# include the version of Jepsen installed in this image
# inclusion of `date` forces each build to be a unique image,
# which will force ghcr.io to treat it as a new package
ARG JEPSEN_VERSION=0.3.16
RUN mkdir -p /opt/jepsen
RUN echo "${JEPSEN_VERSION} on `date --utc`" > /opt/jepsen/VERSION

ENTRYPOINT [ "/usr/local/bin/boot-debian-base" ]
