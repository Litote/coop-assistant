FROM eclipse-temurin:25-jdk AS build
WORKDIR /src
COPY gradlew settings.gradle.kts build.gradle.kts ./
COPY gradle gradle
COPY src/main src/main
RUN ./gradlew --no-daemon buildFatJar

FROM eclipse-temurin:25-jre
RUN useradd --system --home-dir /app coop-app
COPY --from=build /src/build/libs/coop-assistant-server.jar /app/coop-assistant-server.jar
USER coop-app
ENV SERVER_HOST=0.0.0.0
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/coop-assistant-server.jar"]
