# Cat tinder

## 1. Application description

A Flutter app for discovering cats, liking or skipping photographs, and exploring breeds using TheCatAPI. Built for the [Cat tinder assignment](https://georgfed.github.io/hse-flutter-course/assignments/hw1.html).

## 2. Implemented functionality

- Random cat photographs with breed names; swipe right/left or use Like/Dislike buttons to advance.
- A session Like counter that increments once per accepted action and survives navigation.
- Cat details with the same photograph and breed information; Back preserves the undecided card.
- An alphabetical breed catalog with pagination, breed descriptions and characteristics.
- Loading, configuration, network and photograph recovery states with retry/continue actions.
- Persisted Light/Dark/System appearance, Metric/Imperial measurements and optional haptic feedback.
- Custom launcher icon and splash screen; retained tab state and scroll positions.

## 3. Unimplemented functionality and known issues

No unresolved application defects have been reported from the latest manual Android smoke test. A complete recorded pass of the assignment's acceptance checklist is still pending; the smoke test does not establish coverage of every network-failure, rapid-action and narrow-screen scenario.

## 4. Screenshots and/or video

Android screenshots showing the main screens and error states. Select an image to view it at full size.

| Discovery | Discovery picture failure | Discovery failure |
| --- | --- | --- |
| <a href="assets/screenshots/discovery.jpg"><img src="assets/screenshots/discovery.jpg" alt="Discovery" width="220"></a> | <a href="assets/screenshots/discovery-picture-failure.jpg"><img src="assets/screenshots/discovery-picture-failure.jpg" alt="Discovery picture failure" width="220"></a> | <a href="assets/screenshots/discovery-failure.jpg"><img src="assets/screenshots/discovery-failure.jpg" alt="Discovery failure" width="220"></a> |

| Breed catalog | Breed catalog failure |
| --- | --- |
| <a href="assets/screenshots/breed-catalog.jpg"><img src="assets/screenshots/breed-catalog.jpg" alt="Breed catalog" width="220"></a> | <a href="assets/screenshots/breed-catalog-failure.jpg"><img src="assets/screenshots/breed-catalog-failure.jpg" alt="Breed catalog failure" width="220"></a> |

| Breed details | Breed details failure |
| --- | --- |
| <a href="assets/screenshots/breed-details.jpg"><img src="assets/screenshots/breed-details.jpg" alt="Breed details" width="220"></a> | <a href="assets/screenshots/breed-details-failure.jpg"><img src="assets/screenshots/breed-details-failure.jpg" alt="Breed details failure" width="220"></a> |

## 5. APK download

[Download Cat tinder v1.0.0 APK](https://github.com/Ask4r/cat_tinder/releases/download/v1.0.0/cat-tinder-1.0.0.apk) · [Release and checksums](https://github.com/Ask4r/cat_tinder/releases/tag/v1.0.0)

Built from commit `157313af5269a38b28cf8447e25fcc0b7114ec15`. The release APK was installed and manually tested on Android successfully. Update this link and source SHA when preparing the final submission release.

## 6. Running and verification

Toolchain: **Flutter 3.47.8**, Dart 3.13.7; Android builds use Java 17 and the Android SDK. Authoritative golden comparisons run on Ubuntu 24.04 x64.

```sh
flutter pub get --enforce-lockfile
cp config.example.json config.json
# Set CAT_API_KEY in config.json; keep CAT_API_BASE_URL as the HTTPS service URL.
flutter run --dart-define-from-file=config.json
flutter build apk --release --dart-define-from-file=config.json
```

`config.json` is ignored by Git. Both values are read through `String.fromEnvironment`; no real key belongs in this README or repository. Configure release signing before building an APK locally; see [signing and release setup](docs/releases.md). Compiled API values are recoverable from the APK.

CI uses the same release build with its temporary configuration file:

```sh
flutter build apk --release --dart-define-from-file="$RUNNER_TEMP/cat-config.json"
```

Checks:

```sh
dart format --output=none --set-exit-if-changed lib test widgetbook
flutter analyze --fatal-infos --fatal-warnings
flutter test --dart-define-from-file=config.test.json
```

The [successful v1.0.0 CI run](https://github.com/Ask4r/cat_tinder/actions/runs/47168240147) passed formatting, strict analysis, application tests, Linux goldens, signed APK building and certificate/package verification. Manual Android installation and smoke testing also passed; detailed device and scenario evidence is not yet recorded.

On macOS, run application tests with `--exclude-tags visual`; run the full suite on Ubuntu. See [Widgetbook](widgetbook/README.md) for component previews and visual-test scope.

## 7. Application architecture

The code is split by responsibility: `api` owns network requests and typed JSON parsing, `state` owns shared application state, `ui` contains reusable presentation components, and `app` composes pages and navigation. Riverpod manages shared state such as the discovery queue, session Like count and preferences, while Cached Query manages remote query caching and loading rather than duplicating every response in application state. Dio handles TheCatAPI requests with build-time configuration and bounded timeouts, keeping network details out of widgets.

The Like button and right swipe use the same decision path, which accepts an encounter only once, increments the session counter and advances the queue. The API vote is submitted independently, so a slow or failed vote does not block discovery or undo the local count. The counter survives navigation but resets on a fresh session, while appearance, measurement and haptic preferences are saved locally.

Flutter navigation retains root-tab state, and discovery details receive the selected image and breed so opening details and returning does not change the current cat. Content and photograph failures have separate recovery states, and retry repeats only the failed operation while preserving available content and never replaying a vote. The design avoids extra repository and dependency-injection layers because the existing ownership boundaries are sufficient for this app.

## 8. Development track and AI usage

**Track: agent-assisted development.** OpenAI Codex was used to implement and refactor application code, review and fix issues, configure CI/releases, and prepare documentation. The author directed the scope, reviewed results and manually tested the release APK. Section 7 was drafted by Codex from the project specifications.

- [Specification and scope](openspec/changes/define-product-baseline/proposal.md)
- [Design decisions and application flows](openspec/changes/define-product-baseline/design.md)
- [Quality gates](openspec/changes/define-product-baseline/structure-gates.md)
- [Verification journal and review findings](openspec/changes/define-product-baseline/discovery-implementation.md)
- [Figma design](https://www.figma.com/design/acHPvZOOHJwYz12WXSZRQa/Cat-tinder?node-id=33-1843)
