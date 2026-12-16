# --- Build stage ---
FROM registry.access.redhat.com/ubi9/ubi@sha256:5a8ffcd8a905eca361a27b1e0fb0ce3d0bd764ae07e62f2c1e8e0dba5932339a AS build
RUN dnf install -y https://dl.fedoraproject.org/pub/epel/epel-release-latest-9.noarch.rpm \
 && dnf install -y python3-scons gcc make \
 && dnf clean all
COPY fsp-code/ /fsp-code/
# -std=gnu17 avoids C23 pointer-type errors that break old FSP sources on gcc >= 14
RUN cd /fsp-code \
 && scons install CFLAGS="-std=gnu17" without-clients=yes without-fspscan=yes prefix=/usr sysconfdir=/etc

# --- Runtime stage ---
FROM registry.access.redhat.com/ubi9/ubi-micro@sha256:1e9b608b3cc00106edbb51b396c9cc4abd7f390b1bec3dbff769afd14ec12d03
COPY --from=build /usr/bin/fspd /usr/bin/fspd
EXPOSE 21/udp
ENTRYPOINT ["/usr/bin/fspd"]

ARG FSP_VERSION
ARG FSP_REVISION
LABEL org.opencontainers.image.title="fsp-server" \
      org.opencontainers.image.description="FSP (File Service Protocol) server (fspd)" \
      org.opencontainers.image.source="https://github.com/ddund/fsp-server-container" \
      org.opencontainers.image.version="${FSP_VERSION}" \
      org.opencontainers.image.revision="${FSP_REVISION}"
