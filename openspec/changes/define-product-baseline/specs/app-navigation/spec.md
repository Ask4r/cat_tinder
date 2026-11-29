# Application navigation

## Purpose

Keep discovery and learning reachable through a small navigation model with predictable return paths and session continuity.

## ADDED Requirements

### Requirement: Global primary destinations
The application SHALL have Discover, Breeds and Settings tabs on root views, including their loading and error states. Selecting a tab SHALL open its root without stacking duplicate screens. Selecting the active tab at its root SHALL do nothing. Breed details SHALL omit the navigation tabs and retain visible Back to its origin.

#### Scenario: Read Details without root tabs
- **WHEN** the user opens breed details
- **THEN** no root tab strip or reserved tab-strip gap is shown
- **AND** visible Back and platform/browser history preserve contextual return

#### Scenario: Navigate during unavailable content
- **WHEN** root-view content is loading or has failed
- **THEN** all root tabs remain available
- **AND** selecting another tab does not imply its uncached content can load offline

### Requirement: Contextual return
Visible Back and platform Back in Details SHALL return to its origin. Discover-origin return SHALL restore the same card and breed; catalog-origin return SHALL restore the list and position. At a root view, platform Back SHALL restore the previous tab history entry; when no earlier entry remains it SHALL follow normal platform exit behavior. Direct entry to a non-Discover root SHALL retain Discover as its initial Back destination.

#### Scenario: Return from discovery details
- **WHEN** the user opens Details from Discover and then goes Back
- **THEN** the same undecided card is restored without a vote or automatic advancement

#### Scenario: Return from catalog details
- **WHEN** the user opens Details from a catalog row and then goes Back
- **THEN** the loaded catalog and its previous scroll position are restored

### Requirement: Session continuity
Switching destinations or returning from background while the session remains alive SHALL retain the current card or pending-next-card state, loaded catalog, and available details information. A late request SHALL NOT force navigation or overwrite a newer selection. Restoration after process termination is not required.

#### Scenario: Switch away during loading
- **WHEN** a user leaves a destination with a request in progress
- **THEN** completion does not pull the user back or corrupt a newer selection
- **AND** returning resumes the appropriate retained state

### Requirement: Scenario-specific controls
Voting SHALL be available only on a ready discovery card. Details entry SHALL be available from a ready discovery photograph/link or a loaded catalog row. Retry SHALL apply only to a failed content operation. Details SHALL NOT expose voting controls. No Likes collection or account is included. Every application header shows the current session likes total, including details and recovery views. Settings is limited to the specified appearance and measurement-unit preferences.

#### Scenario: Read without voting
- **WHEN** the user browses the catalog or reads Details
- **THEN** the user can navigate globally or return contextually but cannot vote there

### Requirement: Accessible complete journeys
All journeys SHALL work without swipes. Controls SHALL have descriptive accessibility labels and adequate touch targets. Content SHALL remain readable and controls reachable on narrow and short screens and with enlarged text; vertical scrolling SHALL accommodate long content without voting or page-level horizontal overflow. Theme and tab selectors SHALL scroll horizontally when their labels do not fit, including with enlarged text. Selecting a tab SHALL reveal it within its horizontal strip without changing the owning page’s vertical scroll position. Root navigation SHALL use medium (`md`) tabs; controls slightly below 48px are accepted for the current design. Contextual breed details SHALL remain without root navigation tabs.

Keyboard activation of a root tab SHALL retain focus on that tab after its retained subtree is reparented. Keyboard voting SHALL restore focus to the equivalent decision button on the next ready discovery card only while focus remains in the discovery context; it SHALL NOT steal focus after the user moves elsewhere. Outgoing discovery content SHALL be excluded from focus as well as pointer input and semantics. Underline tabs continue without focus outlines by explicit design decision.

Page titles and section headings SHALL expose native heading semantics. Loading and recovery copy SHALL expose polite live-region semantics, with recovery actions remaining separate accessible controls. These additions SHALL preserve native text selection, layout, transitions and scroll restoration.

#### Scenario: Narrow or enlarged interface
- **WHEN** the viewport is 320 logical pixels wide or text is enlarged
- **THEN** long breed names and details remain readable and all applicable actions remain reachable
- **AND** design-reference canvas heights do not impose fixed device heights

#### Scenario: Button-only discovery
- **WHEN** the user uses only buttons and links
- **THEN** both voting decisions, details, catalog, return, and recovery journeys are available

### Requirement: Evaluation identifiers
The relevant UI elements SHALL expose the assignment identifiers cat_card, cat_breed_name, like_button, dislike_button, like_counter, breeds_tab, and retry_button through Semantics. The counter SHALL expose its current value and session meaning as a single non-interactive semantic label; changes SHALL use native polite live semantics.

#### Scenario: Inspect controls
- **WHEN** the corresponding content or recovery control is displayed
- **THEN** its required identifier is exposed for evaluation

### Requirement: Root tabs switch retained views
Discover, Breeds and Settings root tabs SHALL select views within one application shell, without pushing or popping Navigator routes. Selecting the active tab SHALL be a no-op. Mounted views SHALL retain their local state and scroll position; inactive views SHALL not receive keyboard focus or pointer interaction. Navigator remains available for contextual detail pages. Tab changes SHALL create history entries through Flutter Router. Browser Back/Forward and platform Back SHALL restore recorded tab selections without recreating the shell or retained views. Selecting the active tab SHALL not add an entry. View changes SHALL use a 200ms crossfade, disabled for reduced motion. Outgoing content SHALL immediately stop accepting input and exposing semantics.

### Requirement: Settings appearance selection
The application SHALL expose Settings in its primary navigation with Light, Dark and System appearance. System is the initial preference. Selection SHALL apply immediately throughout the application and persist across launches when local preferences storage is available. Settings SHALL present System, Light and Dark as illustrated preference cards with a selected border/radio, keyboard focus and horizontal scrolling when needed. Measurement units SHALL use the compact segmented control below a divider in the same preferences layout. Theme changes SHALL retain native theme interpolation and reduced-motion behavior.

#### Scenario: Explicit appearance and system changes
- **WHEN** Light or Dark is selected
- **THEN** the app uses that appearance independently of device brightness
- **WHEN** System is selected
- **THEN** the app follows current and subsequent device brightness changes

#### Scenario: Return from Settings
- **WHEN** the user returns to Discover through its tab or history
- **THEN** the current discovery encounter and queue are preserved
- **AND** selecting the active Settings tab does not push another route

#### Scenario: Preference restoration
- **WHEN** the app restarts after a saved selection
- **THEN** it restores the selection before first render
- **AND** unavailable storage does not prevent launch or session-local selection

### Requirement: Native text selection
Read-only selection regions SHALL be skipped by Tab/Shift+Tab traversal while remaining directly focusable for native text selection and copy shortcuts. Controls SHALL remain outside text-only traversal exclusions and remain keyboard-traversable. Read-only application text SHALL support native selection and copying, including headings, breed information, Settings explanations and status messages. The draggable discovery card title SHALL remain non-selectable so a drag beginning over its text reaches the existing card swipe recognizer; this exception SHALL NOT affect catalog or detail text selection. Action labels and navigation controls SHALL retain their existing interactions. Selected text SHALL use the brand700 background and white foreground while retaining native selection, copying and platform menus. Intrinsically colored emoji may retain their colors. Selecting text SHALL NOT vote or navigate; photograph swipes and photograph/link details entry SHALL remain available.

### Requirement: Measurement preference
Settings SHALL offer Metric and Imperial using the existing tab controls. Metric is the initial preference. Selection SHALL apply immediately to breed measurements and persist across launches when local storage is available. Storage failure SHALL leave the session choice usable. Preference changes SHALL NOT alter discovery, voting or navigation history beyond normal navigation between views.

#### Scenario: Restore measurement choice
- **WHEN** the user selects Imperial and restarts the app with working local storage
- **THEN** Imperial remains selected and Details prefers supplied imperial measurements

Recovery content SHALL grow to accommodate enlarged text and remain part of the owning page’s vertical scroll, without an independent photo-slot scroller. Loaded photographs SHALL retain their designed heights. Status regions SHALL omit their decorative minimum height when the viewport is shorter than that minimum, while preserving content padding and recovery actions.

### Requirement: Optional like haptics
Settings SHALL offer a persisted Haptic feedback On/Off preference, initially On. It SHALL apply immediately and restore before first render when local storage is available; unavailable storage SHALL NOT prevent session-local use. The control SHALL reuse the md border HorizontalTabs variant and remain keyboard-traversable.

When enabled, each accepted positive discovery decision SHALL request one native light-impact haptic immediately, whether initiated by swipe or button. Dislikes, skipped photos, rejected/repeated decisions, preference changes and view restoration SHALL NOT request this feedback. Haptics SHALL NOT wait for vote submission or animation completion. Unsupported or failed device feedback SHALL NOT block discovery, roll back the like count or show recovery. The preference controls this explicit like feedback, not operating-system accessibility feedback.
