# Cat tinder product baseline

## Why

Record the agreed product behavior before implementation so the assignment, Figma references, and evolving conversation have one reviewable baseline. The baseline began as planning only. Discovery, Settings appearance selection and retained root-tab navigation have since been explicitly authorized and implemented; discovery-origin details and measurement preferences are implemented; the breed catalog and catalog-origin details are now implemented; application-wide acceptance and delivery remain planned. See tasks.md and discovery-implementation.md for scope and verification.

## What Changes

- Define Discover, Breeds, Settings appearance selection, and contextual detail pages sharing the same information UI, with primary, secondary, global, and recovery actions.
- Define immediate discovery progression with independent positive/negative API vote submission.
- Define first-listed breed selection only where an image needs one breed identity; retain other associations.
- Define recoverable content failures and session continuity without making vote delivery block discovery.
- Count all accepted Like votes in the current app session and display the total in every application header, superseding the earlier counter exclusion. Exclude per-image, breed, account and global totals.
- Record product acceptance checks, the selected project structure and toolchain, and remaining integration/release obligations.

## Capabilities

### New Capabilities

- `cat-discovery`: Random image cards, gesture/button decisions, and non-blocking voting. [Specification](specs/cat-discovery/spec.md)
- `breed-information`: Breed catalog, contextual details, and truthful source-data presentation. [Specification](specs/breed-information/spec.md)
- `app-navigation`: Global navigation, contextual return paths, and session continuity. [Specification](specs/app-navigation/spec.md)
- `content-recovery`: Bounded loading and scoped recovery from unavailable content. [Specification](specs/content-recovery/spec.md)

### Modified Capabilities

None. The main OpenSpec capability inventory is empty.

## Impact

The specifications record the current agreed scope; editing them does not itself authorize new feature implementation. Subsequent implementation authorizations and verification are recorded in discovery-implementation.md. The intended application uses TheCatAPI image search, breeds, and votes; free API-key availability is assumed. No custom backend, account/login, saved collection, user identity system, preferences beyond appearance and measurement units, or persistent vote queue is required.

The clarified assignment counter means accepted positive votes for the current session. It is displayed in the restored Figma app header with `like_counter` semantics. This resolves the earlier intentional counter omission; release and remaining acceptance obligations are still pending.

References:
- [Assignment](https://georgfed.github.io/hse-flutter-course/assignments/hw1.html)
- [Application design](https://www.figma.com/design/acHPvZOOHJwYz12WXSZRQa/Cat-tinder?node-id=33-1843)
- [API reference](https://docs.thecatapi.com/reference)
- [User flows and scope decisions](design.md)

Baseline initially recorded on 2026-11-10 and reconciled on 2026-11-11 with the settled engineering decisions and latest design review. Implementation requires a separate authorization; artifact completeness does not authorize implementation.
