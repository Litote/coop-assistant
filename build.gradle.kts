plugins {
    id("project-convention")
}

fun includedTask(
    buildName: String,
    taskPath: String,
) = gradle.includedBuilds.first { it.name == buildName }.task(taskPath)

tasks.register("check") {
    description = "Runs the checks of the server and of the app."
    group = "verification"
    gradle.includedBuilds.forEach { included ->
        dependsOn(included.task(":check"))
    }
}

tasks.register("format") {
    description = "Formats the Kotlin and Dart sources."
    gradle.includedBuilds.forEach { included ->
        if (included.name != "convention") {
            dependsOn(included.task(":format"))
        }
    }
}

tasks.register("lint") {
    description = "Checks the formatting and the static analysis of the Kotlin and Dart sources."
    gradle.includedBuilds.forEach { included ->
        if (included.name != "convention") {
            dependsOn(included.task(":lint"))
        }
    }
}

// Coverage first, then the scan and the quality gate. Gradle cannot order tasks across included
// builds (dependsOn imposes no order, mustRunAfter rejects another build's tasks): in one graph the
// scan could read the coverage files of the previous run. The scan therefore runs as a nested
// Gradle invocation, strictly after the coverage. `:server:sonar` fails when the gate is not OK.
val sonarCoverage = tasks.register("sonarCoverage") {
    description = "Generates the server and app coverage for the SonarCloud scan."
    group = "verification"
    dependsOn(
        includedTask("server", ":jacocoTestReport"),
        includedTask("app", ":frontTest"),
    )
}

tasks.register("sonarScanAndGate") {
    description = "Uploads the already-generated coverage to SonarCloud, then enforces the quality gate."
    group = "verification"
    dependsOn(includedTask("server", ":sonar"))
}

tasks.register("allSonar") {
    description = "Generates the coverage, uploads it to SonarCloud, then enforces the quality gate."
    group = "verification"
    dependsOn(sonarCoverage)
    notCompatibleWithConfigurationCache("launches a nested Gradle invocation")
    val gradlew = File(rootDir, if (System.getProperty("os.name").startsWith("Windows")) "gradlew.bat" else "gradlew").absolutePath
    val workDir = rootDir
    doLast {
        // inheritIO() would write to the daemon's stdout, never shown on the client console:
        // relay the nested build's output through the task logger instead.
        val process =
            ProcessBuilder(gradlew, "sonarScanAndGate", "--no-configuration-cache")
                .directory(workDir)
                .redirectErrorStream(true)
                .start()
        process.inputStream.bufferedReader().useLines { lines -> lines.forEach { logger.lifecycle(it) } }
        check(process.waitFor() == 0) { "SonarCloud scan or quality gate failed (see output above)" }
    }
}

tasks.register("frontTest") {
    dependsOn(includedTask("app", ":frontTest"))
}

tasks.register("updateVerificationMetadata") {
    description = "Regenerates gradle/verification-metadata.xml after a dependency upgrade."
    group = "verification"
    notCompatibleWithConfigurationCache("Spawns a Gradle subprocess that writes verification-metadata.xml")
    val gradlew = File(rootDir, if (System.getProperty("os.name").startsWith("Windows")) "gradlew.bat" else "gradlew").absolutePath
    val workDir = rootDir
    doLast {
        val result = ProcessBuilder(
            gradlew,
            "--write-verification-metadata", "sha256",
            "--no-configuration-cache",
            "help", ":server:lint", ":server:installDist", ":server:compileTestKotlin",
        )
            .directory(workDir)
            .inheritIO()
            .start()
            .waitFor()
        check(result == 0) { "updateVerificationMetadata failed with exit code $result" }
    }
}
