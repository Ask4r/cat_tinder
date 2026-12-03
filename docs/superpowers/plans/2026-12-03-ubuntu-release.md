# Ubuntu release automation implementation plan

Goal: Implement the approved Ubuntu-only validation, manual golden-update PRs,
manual version-bump PRs, and signed draft APK release pipeline.

Architecture: PR/push validation gates release preparation at the triggering SHA.
Manual maintenance workflows generate reviewable PRs; they never push to main.
Python helpers own version validation and safe release/PR operations. Flutter
and GitHub Actions own builds and execution. No application-state changes.

Constraints: Preserve unrelated working-tree changes. Do not push, commit or
publish during implementation. Keep production secrets out of test/golden jobs.
Use Ubuntu 24.04 x64 and Flutter 3.47.8. Retain real-font Linux goldens and the
existing screenshot coverage. Never replace published release assets or tags.

- [x] Add tested version/release planning and maintenance helpers, including
  downgrade/build-number rejection, existing draft handling, and SHA checks.
- [x] Add Ubuntu setup/validation and manual baseline-update/version-PR workflows.
- [x] Add release signing, APK verification and draft-only upload workflow.
- [x] Generate Linux baselines if a Linux runtime is available; otherwise keep
  CI failing closed and document the bootstrap baseline-update workflow.
- [x] Document exact repository/environment secrets, permissions and settings.
- [x] Run helper tests, YAML/action lint, Flutter checks and independent review.

Review focus: bot PR check triggering; stale manual target refs; failed/partial
uploads; existing versions on later commits; missing signing configuration.

## Approved Actions simplification

Replace custom PR commits/push/API creation with pinned create-pull-request; replace
release creation/uploads with pinned action-gh-release. Retain branch/SHA, version,
APK and asset-integrity checks. Keep tag reservation in the serialized writer, since
drafts do not guarantee tags. Inline temporary signing input preparation. Verify
helper contracts, workflow syntax and signing-input encoding, then independent review.
No application changes, remote writes or new credentials are required.

Completed: both pinned Actions wired; custom PR/publishing operations removed;
signing helper removed; documentation updated. Final review fix: named golden base
prevents Action rebasing onto newer source (real-Git test RED→GREEN). Nine helper
tests, actionlint, signing-input fixture checks and whitespace checks pass.
