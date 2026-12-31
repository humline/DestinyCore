FROM ubuntu:24.04 AS build

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential cmake libboost-filesystem-dev libboost-iostreams-dev \
    libboost-locale-dev libboost-program-options-dev libboost-regex-dev \
    libboost-system-dev libboost-thread-dev libmysqlclient-dev libncurses-dev \
    libreadline-dev libssl-dev zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
COPY . .
ARG BUILD_JOBS=2
RUN cmake -S . -B /build -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/opt/destiny -DSERVERS=ON -DTOOLS=OFF \
    -DSCRIPTS=static -DWITHOUT_GIT=ON -DNOJEM=ON \
    && cmake --build /build --parallel "${BUILD_JOBS}" \
    && cmake --install /build

FROM ubuntu:24.04 AS runtime
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates libboost-filesystem1.83.0 libboost-iostreams1.83.0 \
    libboost-locale1.83.0 libboost-program-options1.83.0 libboost-regex1.83.0 \
    libboost-system1.83.0 libboost-thread1.83.0 libmysqlclient21 \
    libreadline8 libssl3 zlib1g \
    && rm -rf /var/lib/apt/lists/*
COPY --from=build /opt/destiny /opt/destiny
COPY docker/server-entrypoint.sh /usr/local/bin/server-entrypoint
WORKDIR /opt/destiny/bin
ENTRYPOINT ["/bin/sh", "/usr/local/bin/server-entrypoint"]

FROM runtime AS bnetserver
CMD ["bnetserver"]

FROM runtime AS worldserver
CMD ["worldserver"]
