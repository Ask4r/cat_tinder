# GitHub Actions and Android releases

All jobs use Ubuntu 24.04 x64. Flutter is pinned to 3.47.8, Java to 17,
and dependency resolution uses the committed pubspec.lock. Action references are
pinned to reviewed commits. Update the shared setup action and regenerate/review
Linux goldens together when changing the rendering toolchain.

## Workflows

- **CI** runs on every PR and push to main. `Checks` runs Python release-helper
  tests, formatting, strict analysis and nonvisual Flutter contracts. `Linux
  goldens` runs the existing visual suite against real-font Linux baselines.
  Both must pass before a main-branch run can build a release. Failure images
  are uploaded for 14 days. PRs never receive production build secrets.
- **Update golden baselines** is manually run from main. Supply the same-repo
  source branch and its full current head SHA. Generation has read-only access;
  a separate writer job rechecks that the branch has not moved, then opens a PR
  containing only Linux PNG baseline changes. Inspect the expected/actual/diff
  artifact from failed CI before requesting an update. Review all proposed PNGs;
  merge the update into the source branch and require fresh CI. Other failures
  remain failures. Fork branches are intentionally unsupported. Run this workflow
  for initial Linux baseline bootstrapping if baselines have not yet been added.
- **Prepare release** is manually run from main with patch/minor/major. It opens
  a PR changing only pubspec.yaml, increasing both the semantic version and
  Android build number. An existing open automation release PR is reused.
- **Draft APK release** is called only by successful CI on main. A version not
  yet tagged is built with explicit signing credentials, checked for package ID,
  version and certificate fingerprint, and uploaded to a draft with SHA256SUMS,
  source/build metadata and generated notes. Publication is always manual.

The first successful main run prepares the current version if no corresponding
version tag exists. Set up the release environment before merging these workflows.
If 1.0.0 is already published manually, make sure v1.0.0 points to the exact source
commit with `version: 1.0.0+1` so ordinary merges skip release preparation.

Use the existing `com.example.cat_tinder` application ID for this pipeline. Changing
it later requires changing the verification script and produces a distinct Android
app. APKs signed with a new release certificate cannot update previously installed
debug-signed copies; uninstall the old demo first (which removes its local data).

## Actions and remaining helpers

PR commits, branches and PR creation are handled by
[peter-evans/create-pull-request](https://github.com/peter-evans/create-pull-request).
Draft release creation and uploads use
[softprops/action-gh-release](https://github.com/softprops/action-gh-release), with
`draft: true`, `overwrite_files: false` and an explicit tested commit SHA.
Both Actions are pinned to commit SHAs; permit them in the repository Actions policy.
Existing draft notes are preserved when resuming uploads.

The Python helpers now have narrow responsibilities:

- `maintenance.py`: prepare the version edit or validated PNG changes, reject stale
  source SHAs and conflicting existing automation branches, then pass outputs to
  the PR Action. It does not commit, push or create PRs.
- `release.py`: version planning and read-only preflight checks, including comparison
  of existing asset bytes. The Action's no-overwrite setting alone would silently
  skip a conflicting asset, so the checksum check remains necessary.
- `verify_apk.py`: verify the signing certificate, application ID and version, and
  produce checksums/build metadata.
- `test_*.py`: version/publication safeguards and the exact-source golden PR handoff.

Signing inputs are prepared in a short build step using `base64` and `jq`; there
is no separate signing script. A serialized draft job refreshes tags and validates
artifacts before reserving a missing tag with `gh api`, then invokes the release
Action. Reserving the tag before creating a draft keeps version ordering reliable
because a draft alone need not create a Git tag. No tag is moved or replaced.
The lock serializes these workflows; avoid manually editing tags/assets or publishing
that draft while its writer job is running.

## Required secrets and variables

Create a GitHub environment named **android-release**. Under its secrets add:

| Secret | Value |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | Base64 encoding of your dedicated release keystore, on one line |
| `ANDROID_STORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_PASSWORD` | Password for the signing key |
| `ANDROID_KEY_ALIAS` | Signing key alias |
| `CAT_API_KEY` | Cat API key for the distributed app |

Under the same environment's variables add:

| Variable | Value |
| --- | --- |
| `CAT_API_BASE_URL` | HTTPS API URL, e.g. `https://api.thecatapi.com/v1/` |
| `ANDROID_CERT_SHA256` | SHA-256 certificate fingerprint reported by `keytool -list -v -keystore <file> -alias <alias>`; colons accepted |

The keystore and temporary JSON configuration are created only during the build
step and removed even when it fails. They are not artifacts or dependency-cache
contents. The API key is compiled into the APK and is recoverable from it; GitHub
secrets protect its handling during CI, not secrecy in the distributed application.
Keep an independent secure backup of the release keystore and its passwords.

Create one **repository secret**:

| Secret | Value |
| --- | --- |
| `AUTOMATION_PR_TOKEN` | Fine-grained personal access token restricted to this repository, with Contents: read/write and Pull requests: read/write |

Use a token owned by an account allowed to create branches and PRs. It is used only
by maintenance writer jobs, never screenshot generation or normal CI. A real user
PAT makes bot-created PR/push events trigger normal CI; the built-in GITHUB_TOKEN
has event-recursion restrictions. Do not grant the PAT main-branch bypass or use
it for signing/release uploads. Rotate it before expiry. A GitHub App installation
token with equivalent permissions is a future alternative, not required here.

## Repository settings

1. Enable GitHub Actions and permit the pinned actions in `.github/workflows` and
   `.github/actions`. Default workflow permission can stay read-only; only the
   release uploader requests `contents: write` using the built-in GITHUB_TOKEN.
2. Protect main: require PRs and the `Checks` and `Linux goldens` status checks;
   require branches to be up to date. Select actual check names after the first
   run. Do not require the optional release jobs as PR checks. Merge queues are
   not configured by these workflows.
3. Restrict **android-release** deployment branches to main. Required reviewers
   are optional: enabling them pauses APK building for approval; draft publication
   remains manual either way.
4. Permit maintenance branches under `automation/`. The PAT account needs no
   bypass of main protection. The workflow creates PRs through that account, so
   the separate setting allowing GITHUB_TOKEN to create PRs is not needed.
5. If tag rules restrict `v*` creation, allow this repository's release automation
   to create version tags. Tags are never moved or overwritten by these helpers.
6. Manual workflows must first exist on the default branch. Select main in the
   Run workflow menu; selecting another workflow ref intentionally skips work.

## Version and rerun behavior

Only unquoted `MAJOR.MINOR.PATCH+BUILD` versions are supported, with positive
Android build numbers no greater than 2100000000. Existing `vMAJOR.MINOR.PATCH`
tags must agree with the pubspec at their source commit. New releases must increase
both version and build number relative to all existing version tags.

- Same version on a later commit: validate, skip release.
- Same version/source SHA with an incomplete draft: resume preparation.
- Existing published release: skip; never change assets.
- Existing tag pointing elsewhere, conflicting draft asset, or version downgrade:
  fail with an explanation rather than overwrite.
- After an upload failure, rerun **failed jobs**, preserving the existing build
  artifact. Rerunning the whole build may produce different APK bytes; conflicting
  bytes are deliberately rejected. Artifacts expire after 30 days. If the exact
  artifact is unavailable, prepare a new version rather than replacing an existing
  draft's APK silently.
- If main/source branch advances during maintenance, the writer rejects the stale
  request. Review the new head, then retry. Existing maintenance branches are
  reused only when their changes match; conflicts require manual review. Golden PRs
  retain the generated source as their base even if the source advances after validation;
  up-to-date required CI must then pass before merging.

Download the draft's exact APK, install and test it on Android, fill in device/OS
and known limitations in the notes, then publish that draft. Publication does not
rebuild. Runtime/browser/device acceptance is separate from CI golden tests.

## Local commands

Run helpers with `python3 -m unittest discover -s scripts/ci -v`.
Run the workflow linter with `actionlint` when available.

On Ubuntu x64 with the pinned Flutter SDK and the dependencies installed by the
setup action:

```sh
flutter pub get --enforce-lockfile
flutter test --dart-define-from-file=config.test.json test/visual
```

Use the manual workflow to propose baseline changes. Do not rename macOS images
to Linux or generate Linux baselines on macOS. Local macOS application-contract
tests remain usable with `--exclude-tags visual`; authoritative goldens run on Linux.

For local release builds, provide the four `ANDROID_*` signing environment values
(including ANDROID_KEYSTORE_PATH), or keep an ignored `android/key.properties`
with storeFile, storePassword, keyAlias and keyPassword. There is no debug-key
fallback for release builds. Debug builds retain their normal Flutter signing.
