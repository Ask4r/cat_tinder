# Breed information

## Purpose

Provide a complete breed catalog and consistent, truthful information for either a selected breed or a displayed discovery image.

## ADDED Requirements

### Requirement: Contextual single breed identity
Where one breed identity is required for an image, the application SHALL use the first listed API breed. It SHALL preserve the full association list and SHALL NOT apply this selection rule to the catalog. An empty or unusable first breed SHALL make that discovery record unusable. The record SHALL be skipped without fabricated facts or selection of a later breed; batch recovery applies only when no usable records remain or the response structure is invalid.

#### Scenario: Multiple associated breeds
- **WHEN** an image has multiple breeds
- **THEN** its discovery label and associated Details identify the first listed breed consistently
- **AND** other associations remain intact

#### Scenario: No usable breed
- **WHEN** an image lacks a usable first breed identity
- **THEN** that record is skipped and is not presented as a ready discovery card
- **AND** other usable records remain available; Retry is offered only if the batch has no usable records and no queued content remains

### Requirement: Complete catalog
The Breeds destination SHALL show all available valid breeds in alphabetical order, not only the illustrated examples. Each entire breed card and its View breed details link SHALL open information for that breed. The responsive catalog SHALL display six cards per page. Desktop pagination SHALL provide numbered pages, noninteractive ellipses and Previous/Next; mobile SHALL provide Previous/Next and Page X of Y. The API request SHALL use `limit=6`, zero-based `page` and `order=ASC`. Total breeds and page count SHALL derive from the browser-readable `pagination-count` header, before malformed-record filtering. Each page SHALL retain server order and skip malformed records without fetching other pages to fill gaps; invalid response structure, invalid/missing total metadata or no usable records SHALL enter page-scoped recovery. Cached Query SHALL own independently keyed page results and in-flight retrieval. Previous SHALL be disabled on the first page and Next on the last. Selecting another page SHALL replace the cards and return the existing scrollable to the top by requesting only the selected page when uncached or stale, without a tab-history entry. Returning from details or another root SHALL retain the selected page and native scroll position.

### Requirement: Breed card interaction feedback
Breed card surfaces SHALL fade to the shared `bgPrimaryHover` color on pointer hover over 100ms, with immediate hover changes under reduced motion. Mouse presses SHALL NOT add a ripple or separate pressed fill. Touch presses SHALL use Flutter's native InkRipple in the same hover color without a simultaneous pressed-background highlight. Feedback SHALL retain the card's rounded clipping, photograph appearance, native text selection, nested links/photo recovery controls and single navigation activation. Flutter SHALL own hover detection, gestures and ink animation lifecycle.

#### Scenario: Select a catalog breed
- **WHEN** the user selects a loaded breed card
- **THEN** Details shows that selected breed's information without changing discovery or voting

### Requirement: Shared contextual details
Details SHALL share the full breed-information UI across entry contexts; separate pages with shared widgets are permitted. Discover entry SHALL retain the queue-head image at navigation time and its selected breed without consuming the encounter. Catalog entry SHALL use the selected breed and a representative image when available. Missing photographs SHALL NOT block breed information.

#### Scenario: Inspect current cat
- **WHEN** the user taps the ready discovery photograph or View breed details
- **THEN** Details shows that same image identity and the selected breed information
- **AND** no replacement image is fetched merely to open Details

#### Scenario: Shared content across page contexts
- **WHEN** details are entered from Discover or the breed catalog
- **THEN** the same full information hierarchy is available with context-specific data
- **AND** navigation tabs are omitted and Back returns to the originating view

#### Scenario: Catalog entry without a photograph
- **WHEN** the selected catalog breed has no available representative photograph
- **THEN** its description and available facts remain readable

### Requirement: Complete relevant information
Details SHALL present the description and four key fact positions: origin, life span, coat, and temperament. It SHALL expose available fuller breed information below, including personality, history, ratings, additional characteristics, and relevant facts such as weight. Internal IDs and raw JSON are not user-facing breed information.

#### Scenario: Supplied breed information
- **WHEN** relevant information is supplied by the source
- **THEN** Details exposes it without a separate brief-to-full-details navigation step
- **AND** key-fact temperament shows only the first two nonempty comma-separated traits, with sentence casing (first capitalized, second lowercase), while Personality retains all supplied traits separated by ` · `

### Requirement: Truthful unavailable information
Missing key facts, description and history SHALL appear as Not provided. Care and companionship SHALL show only supplied valid ratings, retaining their order and numerical 1–5 scale. Missing or invalid ratings SHALL be omitted. When no valid ratings remain, the complete section, including its heading, scale explanation and divider, SHALL be omitted. Missing Additional information entries SHALL be omitted, including unknown flags; supplied false flags SHALL remain No. If no additional entries are available, the section and its divider SHALL be omitted. The app SHALL NOT infer coat, invent history, replace missing ratings with zero, or replace unknown booleans with No. Ratings SHALL include numerical values and understandable direction; values and units SHALL follow the source.

#### Scenario: Partial source record
- **WHEN** optional facts or ratings are absent or invalid
- **THEN** available information remains usable and unavailable fields are explicitly distinguished from negative or zero values
- **AND** unknown additional API fields do not break Details

#### Scenario: Partial care ratings
- **WHEN** only some valid ratings are supplied
- **THEN** Care and companionship shows only those ratings, with no missing-value rows

#### Scenario: No care ratings
- **WHEN** no valid ratings are supplied
- **THEN** Care and companionship is absent without an empty gap or redundant divider
- **AND** other available breed information remains visible

The application SHALL retain the free API plan. Missing expanded breed data SHALL NOT trigger a paid upgrade, feature activation, fabricated data or another data source.

### Requirement: Preferred measurement units
Details SHALL use the persisted Metric/Imperial preference for weight and height. Metric is the initial preference. When both source values exist, only the preferred value and its unit SHALL be shown. When only one exists, that value and its source unit SHALL be shown regardless of preference. When neither exists, the measurement SHALL be omitted. The app SHALL NOT derive or convert missing measurements.

#### Scenario: Partial measurement availability
- **WHEN** Imperial is selected and the source supplies both weight units but only metric height
- **THEN** Details shows imperial weight and metric height
- **AND** changing the preference updates displayed values without refetching breed data or changing the discovery encounter

### Requirement: Loading-to-content transition
Before the initial breed-detail query has usable data, the information column SHALL show the existing loading component. On completion, it SHALL crossfade to loaded information over 200ms using ease-in-out timing; reduced-motion mode SHALL switch immediately. The captured photograph and Back control SHALL remain outside this transition. Query failure SHALL reveal available seed facts with Retry. Existing loaded data SHALL remain visible during refresh and after refresh failure. Outgoing transition content SHALL not receive pointer input, focus or expose duplicate semantics.

### Requirement: Catalog loading transition
The catalog status/content region SHALL crossfade between initial loading, recovery and usable catalog content over 200ms with ease-in-out timing. Reduced-motion mode SHALL switch immediately. The page heading and All breeds heading SHALL remain outside the transition. Outgoing content SHALL immediately stop accepting pointer input, focus and semantics. Switching to an uncached page SHALL use this same loading/recovery/content transition. Switching directly between cached pages SHALL update the existing content without replaying the entrance transition. Available data for the selected page SHALL remain visible during refresh or refresh failure; data from a different page SHALL NOT be shown as the selected page. Retry SHALL fetch the selected page. Late responses for previously selected pages SHALL remain confined to their own query cache.

### Requirement: Reuse visited catalog photographs
Returning to a visited catalog page SHALL reuse successfully decoded browser photographs while the catalog remains mounted, without reloading them merely because pagination unmounted their cards. Representative-image URL results SHALL remain available in the session query cache. Explicit photograph retry SHALL continue to reload the same photograph; failed images SHALL NOT be retained as successful images. Discovery prefetch and cache policy SHALL remain unchanged.
