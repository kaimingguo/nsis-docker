# syntax=docker/dockerfile:1
FROM python:3-slim AS builder

ARG NSIS_VERSION=3.13.1

# To enable logging
ENV PYTHONUNBUFFERED=1

RUN apt-get update && \
    apt-get --no-install-recommends install -y \
        binutils-mingw-w64 g++-mingw-w64-i686 gcc-mingw-w64-i686 \
        libz-mingw-w64 libz-mingw-w64-dev mingw-w64-i686-dev \
        wget bzip2 build-essential zlib1g zlib1g-dev && \
    rm -rf /var/lib/apt/lists/* && \
    pip3 install scons

WORKDIR /app/nsisbi-src
RUN wget -O src.tar.bz2 https://sourceforge.net/projects/nsisbi/files/nsisbi${NSIS_VERSION}/nsisbi-${NSIS_VERSION}-src.tar.bz2/download && \
    tar -xjf src.tar.bz2 && \
    rm src.tar.bz2

RUN XGCC_W32_PREFIX=i686-w64-mingw32- scons PREFIX=/opt ZLIB_W32=/usr/i686-w64-mingw32 install

COPY Plugins/amd64-unicode/*.dll /opt/share/nsis/Plugins/amd64-unicode/
COPY Plugins/x86-ansi/*.dll /opt/share/nsis/Plugins/x86-ansi/
COPY Plugins/x86-unicode/*.dll /opt/share/nsis/Plugins/x86-unicode/

FROM debian:trixie-slim
COPY --from=builder /opt /opt
COPY --chmod=755 docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
WORKDIR /app
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
