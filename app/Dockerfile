# The web app, served by Caddy on port 8080 (behind the server's own Caddy, which terminates TLS).
# The Flutter build runs on the build platform (its output is the same for every platform); only the
# Caddy stage is built per target platform.
FROM --platform=$BUILDPLATFORM debian:trixie-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979 AS build
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl git unzip xz-utils \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home flutter
USER flutter
# The version pinned in .flutter-version, as in CI.
COPY --chown=flutter .flutter-version /tmp/.flutter-version
RUN git clone --quiet --depth 1 --branch "$(cat /tmp/.flutter-version)" https://github.com/flutter/flutter.git /home/flutter/sdk
ENV PATH="/home/flutter/sdk/bin:${PATH}"
RUN flutter config --no-analytics --enable-web && flutter precache --web
WORKDIR /home/flutter/app
COPY --chown=flutter pubspec.yaml pubspec.lock ./
RUN flutter pub get --enforce-lockfile
COPY --chown=flutter . .
RUN flutter build web --release

FROM caddy:2.11.9-alpine@sha256:003a97808e781aa9f7e75cc2f43d34d461099031faf5e20faefb9f61126836f0
COPY web.Caddyfile /etc/caddy/Caddyfile
COPY --from=build /home/flutter/app/build/web /srv
# Caddy needs no privilege here: port 8080, nothing written but its own /data and /config.
RUN addgroup -S web && adduser -S -G web -H web && chown -R web:web /data /config
USER web
EXPOSE 8080
