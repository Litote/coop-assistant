plugins {
    kotlin("jvm") version "2.5.0"
    kotlin("plugin.serialization") version "2.5.0"
    id("io.ktor.plugin") version "3.6.2"
    application
}

group = "coop.assistant"
version = "1.0.0"

repositories {
    mavenCentral()
}

// Resolved versions are recorded in gradle.lockfile: refresh it with `./gradlew dependencies --write-locks`.
dependencyLocking {
    lockAllConfigurations()
}

kotlin {
    jvmToolchain(25)
}

application {
    mainClass = "coop.assistant.server.MainKt"
}

ktor {
    fatJar {
        archiveFileName = "coop-assistant-server.jar"
    }
}

dependencies {
    implementation("io.ktor:ktor-server-core")
    implementation("io.ktor:ktor-server-netty")
    implementation("io.ktor:ktor-server-content-negotiation")
    implementation("io.ktor:ktor-serialization-kotlinx-json")
    implementation("io.ktor:ktor-server-cors")
    implementation("io.ktor:ktor-server-status-pages")
    implementation("org.jetbrains.kotlinx:kotlinx-serialization-json:1.13.0")
    implementation("com.zaxxer:HikariCP:7.1.0")
    implementation("org.postgresql:postgresql:42.7.15")
    implementation("org.flywaydb:flyway-core:13.13.0")
    implementation("org.flywaydb:flyway-database-postgresql:13.13.0")
    implementation("ch.qos.logback:logback-classic:1.6.8")
    implementation("org.eclipse.angus:angus-mail:2.0.5")

    testImplementation("io.ktor:ktor-server-test-host")
    testImplementation(kotlin("test"))
    testImplementation("org.testcontainers:testcontainers-postgresql:2.0.5")
}

tasks.test {
    useJUnitPlatform()
    if (project.hasProperty("copyCheck")) {
        // Checks against a restored copy of the real database (see CopyCheckTest).
        include("**/copy/**")
        testLogging.showStandardStreams = true
        outputs.upToDateWhen { false }
    } else {
        exclude("**/copy/**")
    }
    // Integration tests need Docker; `-PskipIntegration` leaves them out.
    if (project.hasProperty("skipIntegration")) {
        exclude("**/integration/**")
    }
}

tasks.processResources {
    val version = project.version.toString()
    inputs.property("version", version)
    filesMatching("version.properties") { expand("version" to version) }
}
