FROM ubuntu:24.04 AS build

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        qt6-base-dev \
        qt6-base-dev-tools \
        qt6-websockets-dev \
        libqt6sql6-sqlite \
        ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
COPY . .

RUN qmake6 server.pro \
    && make -j"$(nproc)" \
    && strip server

FROM scratch AS export
COPY --from=build /src/server /messenger-server

FROM ubuntu:24.04 AS runtime

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        libqt6core6t64 \
        libqt6network6t64 \
        libqt6sql6t64 \
        libqt6websockets6 \
        libqt6sql6-sqlite \
        ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --system --no-create-home --shell /usr/sbin/nologin \
        --home-dir /var/lib/messenger messenger \
    && mkdir -p /var/lib/messenger \
    && chown messenger:messenger /var/lib/messenger

WORKDIR /var/lib/messenger

COPY --from=build /src/server /usr/local/bin/messenger-server

USER messenger

EXPOSE 1234 8080

VOLUME ["/var/lib/messenger"]

CMD ["/usr/local/bin/messenger-server"]
