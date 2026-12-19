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
./gradlew allSonar      # coverage, SonarCloud scan, quality gate (needs SONAR_TOKEN)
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
  `vX.Y.Z`, which publishes the images tagged `X.Y.Z` and `X.Y`. The Odoo module keeps its own
  `18.0.x.y.z` version in `__manifest__.py`, bumped by hand.

## Continuous integration

| Workflow | Trigger | What it does |
|----------|---------|--------------|
| `ci.yml` | push to `main`, pull request | ruff and the Odoo 18 tests; server lint and tests; app codegen check, format, analysis and tests; multi-arch image build and smoke test; SonarCloud scan and quality gate; on `main`, publishes the images `latest` and `sha-<commit>` |
| `publish-images.yml` | called by `ci.yml`, tag `v*`, manual | pushes `ghcr.io/litote/coop-assistant-server` and `-web` (amd64 + arm64, provenance and SBOM) |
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

## AI agents

[`AGENTS.md`](AGENTS.md) (and one per component) holds the rules agents follow and
the definition of done; `CLAUDE.md` files import it. Sub-agent profiles live in
`.claude/agents/` and `.github/agents/`: keep both aligned.
