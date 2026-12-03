import org.gradle.api.services.BuildService
import org.gradle.api.services.BuildServiceParameters

plugins {
    base
}

// Gradle wrappers around the Flutter tool, so that the root build can run the app checks with the
// server ones (`./gradlew check`, `format`, `lint`, `sonarCoverage`).

// Two `flutter test` runs in the same project race on build/unit_test_assets: a build service
// capped at one usage serializes them without disabling Gradle's parallelism elsewhere.
abstract class FlutterTestLockService : BuildService<BuildServiceParameters.None>

val flutterTestLock = gradle.sharedServices.registerIfAbsent(
    "flutterTestLock",
    FlutterTestLockService::class.java,
) {
    maxParallelUsages.set(1)
}

val flutterCmd = "flutter"
val dartCmd = "dart"

val flutterPubGet = tasks.register<Exec>("flutterPubGet") {
    group = "app"
    description = "Installs the Flutter dependencies, as pinned by pubspec.lock."
    workingDir = projectDir
    commandLine(flutterCmd, "pub", "get", "--enforce-lockfile")
}

val frontAnalyze = tasks.register<Exec>("frontAnalyze") {
    group = "app"
    description = "Runs the Flutter static analysis."
    dependsOn(flutterPubGet)
    workingDir = projectDir
    commandLine(flutterCmd, "analyze", "--fatal-infos")
}

val frontFormatCheck = tasks.register<Exec>("frontFormatCheck") {
    group = "app"
    description = "Checks that the Dart sources are formatted."
    // The formatter reads the language version from .dart_tool/package_config.json.
    dependsOn(flutterPubGet)
    workingDir = projectDir
    commandLine(dartCmd, "format", "--output=none", "--set-exit-if-changed", "lib", "test")
}

val frontFormat = tasks.register<Exec>("frontFormat") {
    group = "app"
    description = "Formats the Dart sources."
    dependsOn(flutterPubGet)
    workingDir = projectDir
    commandLine(dartCmd, "format", "lib", "test")
}

val frontTest = tasks.register<Exec>("frontTest") {
    group = "app"
    description = "Runs the Flutter tests with coverage (coverage/lcov.info, read by SonarCloud)."
    dependsOn(flutterPubGet)
    usesService(flutterTestLock)
    workingDir = projectDir
    commandLine(flutterCmd, "test", "--coverage")
}

tasks.named("check") {
    dependsOn(frontAnalyze, frontFormatCheck, frontTest)
}

tasks.register("lint") {
    dependsOn(frontAnalyze, frontFormatCheck)
}

tasks.register("format") {
    dependsOn(frontFormat)
}
