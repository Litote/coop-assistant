# AGENTS.md — coop-assistant — app

> **Purpose**: Instructions for AI agents working on the Flutter app. The repository rules in
> [`../AGENTS.md`](../AGENTS.md) apply too. API contract: [`../docs/api.md`](../docs/api.md).

## Critical Rules

### NEVER Do

| Category         | Forbidden Actions |
|------------------|-------------------|
| **Generated code** | Edit `*.g.dart` by hand: change the source, then run `dart run build_runner build --delete-conflicting-outputs && dart format lib` |
| **Dependencies** | Bump a package without `flutter pub get` (the CI uses `--enforce-lockfile`) |
| **Licence**      | Add a GPL or AGPL package |

### ALWAYS Do

| Category        | Required Actions |
|-----------------|------------------|
| **Validation**  | `dart format lib test`, `flutter analyze --fatal-infos` and `flutter test` (or `./gradlew :app:check` from the repository root) after every iteration |
| **Layers**      | Keep the layers: `domain/` (pure Dart, the computations), `data/` (network, drift, repositories), `presentation/` (screens and cubits) |
| **Compatibility** | Tolerate a module or server older than the app: only use what the discovery's `features` lists |
| **Interface**   | Write the interface texts in French |
| **Tests**       | Domain logic gets unit tests; user flows go in `test/presentation/app_flow_test.dart` |

The Flutter version is pinned in `.flutter-version`.
