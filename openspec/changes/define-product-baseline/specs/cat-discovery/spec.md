# Cat discovery

## Purpose

Let people browse random cat photographs and express preferences without waiting for remote vote confirmation.

## ADDED Requirements

### Requirement: Usable discovery card
Discover SHALL show a random API image and its associated breed name. A ready card SHALL have a usable photograph and breed identity. Horizontal drags starting over the card title SHALL use the same swipe recognition, threshold and animation as drags on its other non-control surfaces. The title SHALL remain accessible text but SHALL NOT start text selection. The application SHALL prepare the next image and photograph ahead of the next action when possible.

#### Scenario: First launch
- **WHEN** the app opens
- **THEN** Discover loads a random cat and shows its photograph and breed once usable
- **AND** content loading does not disable navigation

#### Scenario: Prepared next card
- **WHEN** the current encounter is decided and a prepared card is ready
- **THEN** the next card appears without waiting for vote confirmation or showing an intervening loading alert

### Requirement: Shared discovery queue
The application SHALL own an ordered session queue of image entities whose head is the current image. A successful refill SHALL append usable entities in response order without replacing queued encounters. Malformed or unusable records SHALL be skipped individually; valid repeated image IDs SHALL not be deduplicated. Low-water refill and photograph preloading near the head SHALL prepare future cards. No explicit queue capacity, discovery history, or image-ID duplicate check is required. Each accepted vote SHALL capture the head for submission and pop that encounter exactly once.

#### Scenario: Refill while browsing
- **WHEN** a refill completes while cards remain queued
- **THEN** its results append without changing the current head
- **AND** that retrieval execution is consumed only once even if listeners remount or cached results are observed again

#### Scenario: Overlapping refill triggers
- **WHEN** multiple consumers or transitions trigger the same pending refill
- **THEN** no unintended redundant refill or repeated consumption occurs
- **AND** repeated image IDs returned by the API remain separate valid encounters

### Requirement: Equivalent primary decisions
Like and Dislike SHALL be the primary product actions, available only on a ready, undecided discovery card. Like/button or right swipe SHALL submit a positive image vote; Dislike/button or left swipe SHALL submit a negative image vote. Both SHALL advance discovery.

#### Scenario: Like
- **WHEN** the user presses Like or completes a right swipe
- **THEN** one positive vote submission is attempted for the displayed image and discovery advances

#### Scenario: Dislike
- **WHEN** the user presses Dislike or completes a left swipe
- **THEN** one negative vote submission is attempted for the displayed image and discovery advances

### Requirement: One decision per encounter
The application SHALL accept only the first decision for a displayed encounter. It SHALL NOT queue repeated decisions during its transition. It SHALL distinguish photograph taps, voting gestures, cancelled gestures, and vertical scrolling.

#### Scenario: Rapid or overlapping input
- **WHEN** multiple taps or gestures target a card being decided or replaced
- **THEN** that encounter produces only one vote attempt and one progression

#### Scenario: Non-voting gestures
- **WHEN** the user taps the photograph, scrolls vertically, or cancels a swipe
- **THEN** no vote is submitted
- **AND** only a photograph tap opens Details

#### Scenario: Repeat image
- **WHEN** the API returns an image seen in an earlier encounter, including the immediately previous one
- **THEN** the app treats it as a new encounter without duplicate checks or suppression
- **AND** the next deliberate decision can submit another vote

### Requirement: Independent best-effort voting
Vote submission SHALL run independently of discovery. Success, failure, or uncertain delivery SHALL NOT block navigation, revert a decision, show an alert, or trigger content-error UI. Failures SHALL be handled without unhandled exceptions. No delivery guarantee, automatic resubmission, or persistent delivery queue is required.

#### Scenario: Slow or failed vote
- **WHEN** the vote endpoint is slow, fails, or returns an uncertain outcome
- **THEN** discovery remains usable and advances as soon as its next card is available
- **AND** the app neither claims confirmed delivery nor offers vote retry

#### Scenario: Next image fails after a decision
- **WHEN** vote submission is attempted but fetching the next card fails
- **THEN** the discovery recovery state appears independently of the vote outcome
- **AND** retrying content does not resubmit the vote

### Requirement: Session likes counter
The application SHALL count all accepted positive votes in the current app session, starting at zero. Button and swipe decisions SHALL increment the same count exactly once per accepted encounter. The increment SHALL happen with local advancement, independently of API submission success, and SHALL NOT be rolled back or block discovery on vote failure. Dislike, cancelled/incomplete swipes, skipped photographs, retries and duplicate activation of an already-decided encounter SHALL NOT increment the count. Repeated images received as new encounters SHALL count independently when liked.

The aggregate SHALL survive tab/history changes, both detail contexts, content recovery and background/resume within the same running session. A fresh app launch or browser reload SHALL reset it to zero. The count SHALL NOT be persisted, fetched from the API or reconstructed from browser history. No per-image/breed/global count, account identity or retained vote history is required.

The shared header SHALL show the count on mobile and desktop, using the restored Figma heart-and-text component, including zero and singular/plural labels. It SHALL expose `like_counter` semantics with the current session meaning and remain readable with enlarged text. Each increment SHALL immediately change the header heart to a brand-colored outline and matching fill, and enlarge it to 120% without changing its layout slot, then linearly return its scale, fill and outline color to normal over the same 500ms. Another Like during the fade SHALL restart the feedback at full brand color. Mounting a header with an existing count SHALL NOT replay the feedback. Reduced motion SHALL use the normal static heart.

#### Scenario: Independent positive votes
- **WHEN** a ready encounter is liked using a button or swipe
- **THEN** the count increments once immediately and the next encounter is shown
- **AND** a slow or failed API vote does not undo the increment
- **AND** duplicate activation of that encounter does not increment again

#### Scenario: Session continuity and reset
- **WHEN** the user changes tabs, opens/returns from details, recovers content or resumes the running app
- **THEN** the same total is displayed
- **WHEN** a new app session starts
- **THEN** the displayed total starts at zero

### Requirement: Resume photograph preparation after recovery
When a retried current photograph successfully displays, the app SHALL clear prior photograph failures on queued encounters and resume preparation within the existing three-encounter prefetch window. It SHALL retain encounter order and successful photograph data. Failed browser prefetch attempts SHALL be eligible again; stale failures completing from before recovery SHALL not permanently block preparation. Explicit retry at queue exhaustion SHALL resume fetching and preparation of the next cards. This SHALL NOT retry votes, clear an independent refill outage after only a photograph succeeds, or create a background retry loop.

### Requirement: Skip transition
Skipping a failed photograph SHALL crossfade the outgoing card over 260ms while the next card uses its existing entrance transition. Reduced motion SHALL switch immediately. Skip SHALL remove only the current encounter without submitting a vote, and outgoing controls SHALL remain excluded from input, focus and semantics.
