# Runtime image of the server.
#
# Prerequisite: `./gradlew :server:installDist` (the image only packages build/install/coop-assistant-server).
#
# Stage 1 builds a trimmed Java 25 runtime with jlink (the code is compiled for JVM 25). The module list
# comes from jdeps; regenerate it after adding or upgrading a runtime dependency (the two optional Netty
# codecs reference modules that are not there):
#   cd server/build/install/coop-assistant-server/lib && \
#     jdeps --ignore-missing-deps --print-module-deps --multi-release 25 \
#       $(ls *.jar | grep -vE 'netty-codec-(marshalling|protobuf)')
FROM eclipse-temurin:25-jdk-alpine@sha256:22edbb1021420ae6e248519d1af07577742314d67d4c60fcbb2e285b7e47fa78 AS jre-build
RUN jlink \
      --add-modules java.base,java.desktop,java.instrument,java.management,java.naming,java.security.jgss,java.security.sasl,java.sql,jdk.jfr,jdk.unsupported \
      --strip-debug \
      --no-header-files \
      --no-man-pages \
      --compress=zip-6 \
      --output /jre

FROM alpine:3.24@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf
ENV JAVA_HOME=/opt/java
ENV PATH="${JAVA_HOME}/bin:${PATH}"
COPY --from=jre-build /jre ${JAVA_HOME}
RUN addgroup -S coop-app && adduser -S -G coop-app -h /app coop-app \
    && mkdir -p /var/cache/coop-assistant \
    && chown coop-app:coop-app /var/cache/coop-assistant
WORKDIR /app
COPY build/install/coop-assistant-server/ .
USER coop-app
# JAVA_OPTS comes after the defaults of build.gradle.kts: the heap stays capped when the container has no
# memory limit (MaxRAMPercentage would then size it from the host).
ENV SERVER_HOST=0.0.0.0 \
    IMAGE_CACHE_DIR=/var/cache/coop-assistant \
    JAVA_OPTS=-Xmx256m
EXPOSE 8080
ENTRYPOINT ["bin/coop-assistant-server"]
