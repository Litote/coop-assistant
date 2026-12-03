FROM eclipse-temurin:25-jdk AS build
WORKDIR /src
COPY gradlew settings.gradle.kts build.gradle.kts gradle.lockfile ./
COPY gradle gradle
COPY src/main src/main
RUN ./gradlew --no-daemon buildFatJar

FROM eclipse-temurin:25-jre
RUN useradd --system --home-dir /app coop-app \
    && mkdir -p /var/cache/coop-assistant \
    && chown coop-app /var/cache/coop-assistant
COPY --from=build /src/build/libs/coop-assistant-server.jar /app/coop-assistant-server.jar
USER coop-app
ENV SERVER_HOST=0.0.0.0 \
    IMAGE_CACHE_DIR=/var/cache/coop-assistant \
    JAVA_TOOL_OPTIONS=-Xmx256m
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/coop-assistant-server.jar"]
