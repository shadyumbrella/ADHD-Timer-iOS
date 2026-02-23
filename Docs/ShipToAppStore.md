# Ship ADHD Timer iOS to App Store

Owner: Codex ("Expert Engineer + Top Executive + Project Manager Developer: Code Ninja")
Repo: `ADHD-Timer-iOS` (`claude/enhance-app-features-WkZ62`)
Target: iPhone app, iOS 17+, App Store-ready

## Status

- Current phase: Phase 1 complete + project bootstrap complete (ready for Xcode preview/run)
- Overall readiness: Not ready for App Store
- Biggest blockers from audit: no real tests yet, no CI, legal/privacy docs missing, App Store release assets/metadata missing

## Phase 0 — Audit + Plan

### Implementation Notes (before coding)

- Audit the existing Swift source-only repo and document concrete gaps against the Definition of Done.
- Prioritize Phase 1 hardening first because timer correctness and persistence reliability affect all other flows and tests.
- Build verification is currently blocked by the absence of an `.xcodeproj`; creating a production project and test targets is scheduled after core hardening.

### Audit Findings / Gap Analysis

#### Project / Build System

- `ADHDTimer.xcodeproj` and scheme were added via `xcodegen` (`project.yml`) with app + unit test + UI test targets.
- Placeholder bundle ID/versioning now exists in project settings (`com.shadyumbrella.adhdtimer`, `1.0.0` / build `1`) and builds in Simulator.
- Launch screen is generated via Info.plist setting; app icon assets and release signing polish still pending.
- No entitlements file, no release configuration audit, no warnings audit.

#### Core Timer Reliability (High Risk)

- `TimerViewModel` uses a `Timer.publish(...every: 1)` decrement loop, which can drift and is not deterministic under background/foreground transitions.
- Background restoration uses elapsed time from a stored `backgroundDate` only, and does not persist `expected end time`; app termination/background reclaim will lose timer state.
- `appWillEnterForeground()` has a completion accounting bug (`elapsedInSession += timeRemaining` after `timeRemaining = 0`).
- Timer state is implicit (`phase` + `isRunning`) rather than a testable state machine.
- Timer completion notifications are always scheduled; permissions are requested on init (no opt-in behavior).

#### Persistence / Data Integrity

- `PersistenceService` has no schema version key or migration path.
- `resetAllData()` wipes the entire `UserDefaults` domain (including settings/onboarding), which is unsafe and not user-friendly.
- No normalization/deduplication for tasks/sessions/achievements on save/load.
- No persisted active timer snapshot for restoration.

#### UX / Accessibility / Polish

- Task empty state exists; stats empty state is partial only (moods), no overall empty state.
- Destructive actions (task delete via context menu) do not confirm.
- Animations are not Reduce Motion aware (multiple unconditional spring/linear animations).
- Accessibility labels/hints and dynamic type audits are incomplete.

#### App Store / Legal / Privacy / QA

- No tests (unit or UI).
- No CI workflow.
- No privacy policy/terms/privacy screen docs.
- No App Store listing copy/screenshots plan/release checklist docs.

## Master Checklist (Definition of Done)

Legend: `[ ]` not started, `[-]` in progress, `[x]` done

- [ ] App builds and runs on physical device + simulator with zero runtime crashes
- [-] Timer reliability hardening (deterministic engine, background/foreground correctness, interruptions)
- [-] Onboarding + core flows polished (Focus, Tasks, Stats, Settings)
- [ ] Accessibility pass (VoiceOver, Dynamic Type, contrast, Reduce Motion)
- [ ] Privacy defaults + in-app privacy screen (local-only by default)
- [ ] Tests (timer state machine, streak/achievement, persistence, UI smoke)
- [ ] GitHub Actions CI for PR build + tests
- [ ] App Store assets (icons, launch screen, screenshots plan, listing copy, privacy inputs, versioning)
- [ ] Release mode polish (bundle ID placeholders, signing-ready, no debug deps, clean warnings)

## Phase 1 — Product Hardening

### Implementation Notes (before coding)

- Introduce a deterministic timer state machine/engine that computes remaining time from wall-clock `expectedEndDate`, not tick-counting.
- Persist an active timer snapshot (including `sessionStartTime` and `expectedEndTime`) so foreground restore is correct and later relaunch restore is possible.
- Add persistence schema versioning + safer reset behavior + save normalization to reduce duplicate/corrupt data risks.
- Polish UX where risk is highest now: empty states, destructive confirmations, and reduce-motion-safe animations in key flows.

### Phase 1A — Timer Correctness & Background Behavior

- [x] Deterministic timer engine/state machine implemented (idle/running/paused/completed/stopped + events)
- [x] `TimerViewModel` refactored to use engine
- [x] Persist active timer snapshot with expected end time
- [x] Foreground/background restore logic corrected
- [x] Notification scheduling is opt-in for timer completion
- [x] Sound/haptics toggles respected consistently

### Phase 1B — Data Model & Persistence

- [x] Add schema versioning and migration entry point in `PersistenceService`
- [x] Safe reset content-only flow (no full-domain wipe)
- [x] Dedup/normalize tasks/sessions/achievements on save/load
- [x] Protect against duplicate session writes around completion/interruptions

### Phase 1C — UX Polish

- [x] Add/upgrade empty states for Tasks/Stats
- [x] Add confirmation dialogs for destructive actions
- [x] Reduce Motion friendly animations in core flows

### Phase 1 Verification Notes

- Core timer/services/models and edited view files were Swift typechecked successfully using `xcrun swiftc` (with a temporary `AddTaskView` stub for view-module compilation only).
- Full app build is now unblocked. Generated Xcode project builds successfully for iPhone Simulator.
- Existing source issue still present outside Phase 1 scope: `AddTaskView.swift` triggers a Swift compiler complexity error during full-source command-line typecheck.

## Phase 2 — App Store Requirements

### Implementation Notes (placeholder)

- Pending after Phase 1 hardening.

## Phase 3 — Testing + CI

### Implementation Notes (placeholder)

- Pending after project/targets exist.

## Phase 4 — Release Prep

### Implementation Notes (placeholder)

- Pending after tests and CI are in place.
