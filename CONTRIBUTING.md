# Contributing

## Licence of contributions

coop-assistant is distributed under the GNU AGPL version 3 with an additional
permission allowing distribution through app stores
([`LICENSE`](LICENSE), [`LICENSE-EXCEPTION.md`](LICENSE-EXCEPTION.md)).

Every contribution is made under those same terms — AGPL-3.0 **with** the
additional permission. There is no contributor agreement to sign: certify the
[Developer Certificate of Origin](https://developercertificate.org/) by adding a
sign-off line to each commit:

```
Signed-off-by: Your Name <you@example.org>
```

`git commit -s` adds it for you.

## Dependencies

The additional permission only covers this project's own code. Do not add a
GPL or AGPL dependency to the app (`app/`) unless it carries an equivalent
permission: the result could no longer be published on the App Store.

## Layout and rules

- `odoo/addons/coop_shopping_api/` — the Odoo module. It stays thin: it
  authenticates, filters and returns raw data. Every `sudo()` must be filtered
  on the calling member and return whitelisted fields only.
- `app/` — the Flutter app. Computations (suggestions, price history) live here.
- `docs/api.md` is the contract between both; update it with any API change.
- Write the test first when fixing a bug; add tests for every logic change.
- Code, comments and documentation in English; the app's interface in French.

## Building and testing

The repository root is a Gradle composite build: `convention/` (shared build
logic), `server/` and `app/` (Gradle wrappers around the Flutter tool). Every
entry point runs from the root, with JDK 25 and the Flutter version of
`app/.flutter-version` on the `PATH`:

```sh
./gradlew format        # ktlint (kotlinter) on the server, dart format on the app
./gradlew lint          # the same checks, without changing anything, plus flutter analyze
./gradlew check         # lint + server tests (Docker for Testcontainers) + app analysis and tests
./gradlew allSonar      # coverage, SonarCloud scan, quality gate (needs systemProp.sonar.token in ~/.gradle/gradle.properties, or SONAR_TOKEN)
```

The wrappers of `server/`, `convention/` and `app/` are symbolic links to the
root one: `bin/gradle-link` recreates them.

The Odoo module is linted with [ruff](https://docs.astral.sh/ruff/) (`ruff.toml`):
`ruff check odoo && ruff format --check odoo`.

### Dependencies and the version catalog

- Server and build versions live in [`gradle/libs.versions.toml`](gradle/libs.versions.toml);
  aliases are kebab-case.
- Gradle checks every artifact against [`gradle/verification-metadata.xml`](gradle/verification-metadata.xml).
  After an upgrade, regenerate it from an empty Gradle cache, so that it records every artifact a
  fresh machine downloads (a local cache hides some of them), then review the diff:

  ```sh
  GRADLE_USER_HOME=$(mktemp -d) ./gradlew --no-configuration-cache --write-verification-metadata sha256 \
    help :server:lint :server:installDist :server:compileTestKotlin
  ```
- The app's packages are pinned in `app/pubspec.lock`; CI runs `flutter pub get --enforce-lockfile`.
- Dependabot opens the updates every Monday, after a 7-day cooldown. Library updates are merged
  automatically once CI passes; build plugins (Kotlin, Ktor plugin, kotlinter, Sonar) stay manual.

## Commits, pull requests and releases

- Branches are named `<type>/<kebab-description>` (`feat/rebuy-reminder`, `fix/tax-rounding`).
- Pull requests are squash-merged; their title becomes the commit message and must follow
  [Conventional Commits](https://www.conventionalcommits.org/) (`feat:`, `fix:`, `build:`, `ci:`,
  `docs:`, `chore:`…), which the `PR title` workflow checks.
- [release-please](https://github.com/googleapis/release-please) keeps a release pull request
  open from those commits. Merging it bumps the version of the server and the app
  (`gradle.properties`, `app/pubspec.yaml`, `version.txt`), updates `CHANGELOG.md` and tags
  `vX.Y.Z`, which publishes the images tagged `X.Y.Z` and `X.Y` and distributes the mobile apps
  ([below](#mobile-distribution)). The Odoo module keeps its own
  `18.0.x.y.z` version in `__manifest__.py`, bumped by hand.

## Continuous integration

| Workflow | Trigger | What it does |
|----------|---------|--------------|
| `ci.yml` | push to `main`, pull request | ruff and the Odoo 18 tests; server lint and tests; app codegen check, format, analysis and tests; multi-arch image build and smoke test; SonarCloud scan and quality gate; on `main`, publishes the images `latest` and `sha-<commit>` |
| `publish-images.yml` | called by `ci.yml`, tag `v*`, manual | pushes `ghcr.io/litote/coop-assistant-server` and `-web` (amd64 + arm64, provenance and SBOM) |
| `android-distribution.yml` | tag `v*`, manual | signed APK, uploaded to Firebase App Distribution |
| `ios-distribution.yml` | tag `v*`, manual | signed IPA, uploaded to TestFlight |
| `pr-title.yml` | pull request | Conventional Commits title; Dependabot commit guard |
| `zizmor.yml` | push, pull request | security audit of the workflows ([`.github/zizmor.yml`](.github/zizmor.yml)) |
| `release-please.yml` | push to `main` | release pull request, then tag and GitHub release |
| `dependabot-*.yml` | Dependabot pull request | auto-merge, verification metadata regeneration, `pubspec.lock` re-pin |

Actions are pinned to a commit SHA; shared steps come from
[Litote/ci](https://github.com/Litote/ci). The repository needs these Actions secrets:

| Secret | Used for |
|--------|----------|
| `GRADLE_ENCRYPTION_KEY` | encrypts the Gradle configuration cache saved by CI |
| `SONAR_TOKEN` | SonarCloud analysis (project `Litote_coop-assistant`, automatic analysis disabled) |
| `RELEASE_PLEASE_APP_ID`, `RELEASE_PLEASE_APP_PRIVATE_KEY` | GitHub App that opens the release pull request and commits to Dependabot branches, so that CI runs on them |

The distribution workflows read theirs from environments: see below.

## Adding a cooperative

At first launch, the mobile app lists the known cooperatives; members of any other one type its address.
To add one, add its name and its server's address (`https`, no trailing slash) to
`app/lib/domain/cooperatives/known_cooperatives.dart`, in alphabetical order. The logo is optional: a small PNG
readable on white, in `app/assets/cooperatives/`, used with the cooperative's agreement. The list is
part of the app: a change reaches members with the next release.

## Mobile distribution

Testers get the Android app through Firebase App Distribution and the iOS app through TestFlight.
Both apps are identified by `org.litote.coop`, which must never change: the installed apps would no
longer be updated. The run number of the workflow is the build number.

A release tag distributes an app only if its **repository** variable (**Settings → Secrets and
variables → Actions → Variables**) is `true`: `ANDROID_DISTRIBUTION_ENABLED`,
`IOS_DISTRIBUTION_ENABLED`. Otherwise the job is skipped. A manual run ignores them.

Each workflow runs in a GitHub environment (**Settings → Environments**) that holds its secrets.
Restrict both environments to the `main` branch and the `v*` tags.

`DEFAULT_SERVER_ADDRESS`, optional in both, is the cooperative's address offered at first launch
(e.g. `https://membres.macoop.fr`), needed only for a cooperative missing from the app's list (see
[Adding a cooperative](#adding-a-cooperative)); the member can still change it. It is a secret only to keep it
out of the public logs: it can be read in the app. Locally, pass it with
`--dart-define=DEFAULT_SERVER_ADDRESS=…`.

### Android: environment `android-distribution`

| Secret | Value |
|--------|-------|
| `ANDROID_KEYSTORE_BASE64` | upload keystore: `base64 -w0 upload.jks` |
| `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` | its password, the alias of the key and the password of the key |
| `FIREBASE_ANDROID_APP_ID` | Firebase app ID (`1:…:android:…`) |
| `FIREBASE_SERVICE_ACCOUNT_JSON` | JSON key of the service account |

1. Create the keystore once and back it up: an app signed with another key cannot update the
   installed one.
   `keytool -genkeypair -v -keystore upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
2. In the [Firebase console](https://console.firebase.google.com), add an Android app with the
   package name `org.litote.coop` (`google-services.json` is not needed).
3. In **App Distribution**, click **Get started**, then create a group of testers with the alias
   `testers` (or set the variable `FIREBASE_TESTER_GROUPS`, comma-separated).
4. In Google Cloud **IAM → Service accounts**, create an account with the **Firebase App
   Distribution Admin** role and a JSON key.

Without `ANDROID_KEYSTORE_FILE`, which the workflow sets, release builds are signed with the debug
key. Debug builds are identified by `org.litote.coop.debug`, so that they install next to the
distributed app. The Firebase CLI is pinned in `ci/firebase-tools`.

### iOS: environment `testflight`

| Secret | Value |
|--------|-------|
| `APPLE_TEAM_ID` | Apple Developer team ID |
| `APPLE_CERTIFICATE_BASE64`, `APPLE_CERTIFICATE_PASSWORD` | Apple Distribution certificate (`.p12`, base64) and its password |
| `APPLE_PROVISIONING_PROFILE_BASE64` | App Store provisioning profile of `org.litote.coop` (base64) |
| `APP_STORE_CONNECT_API_KEY_BASE64`, `APP_STORE_CONNECT_API_KEY_ID`, `APP_STORE_CONNECT_ISSUER_ID` | App Store Connect API key (`.p8`, base64), its ID and its issuer |

1. In the [Apple developer portal](https://developer.apple.com/account/resources), register the App ID
   `org.litote.coop`, then create an **App Store Connect** provisioning profile for it with the
   distribution certificate. Both expire after a year.
2. In [App Store Connect](https://appstoreconnect.apple.com), create the app with this bundle ID, and
   an API key under **Users and Access → Integrations**.
3. In **TestFlight**, add the testers. External testers need Apple's beta review, which asks for a demo
   account: signing in must not depend on a code sent by e-mail to someone else.

`Info.plist` declares that the app uses no encryption subject to export rules
(`ITSAppUsesNonExemptEncryption`): it only relies on HTTPS and the system's keychain. Review this
declaration if the app starts encrypting data itself.

## AI agents

[`AGENTS.md`](AGENTS.md) (and one per component) holds the rules agents follow and
the definition of done; `CLAUDE.md` files import it. Sub-agent profiles live in
`.claude/agents/` and `.github/agents/`: keep both aligned.
