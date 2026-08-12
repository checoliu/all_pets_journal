---
name: app-ui-polish
description: Polish and validate UI or interaction behavior in the 万宠日记 Flutter App while preserving verified product truth, persistence boundaries, accessibility, originality, and repository safety. Use for Flutter page, widget, form, navigation, empty/loading/error state, copy, responsive layout, semantics, motion, contrast, or interaction-consistency tasks in this repository; also use when fixing a visible App UI bug without changing backend or persistence architecture.
---

# App UI Polish

Use this workflow for UI and interaction work in the 万宠日记 Flutter repository. Treat `AGENTS.md` and `docs/APP_ONTOLOGY.md` as binding constraints, not optional background.

## Preconditions

Before planning or editing:

1. Read repository `AGENTS.md` completely.
2. Read `docs/APP_ONTOLOGY.md` completely.
3. Read only the product documents directly relevant to the task.
4. Run the Git safety check: current directory, branch, HEAD, status, recent log, remote, and `git diff --check`.
5. Identify each touched datum's persistence state.
6. Identify each touched capability's product capability state.
7. Identify whether the request depends on D2 persistence.
8. Define the smallest file and behavior scope that can satisfy the request.

If Ontology and current code materially conflict, stop and report the exact conflict before editing. Do not silently update the implementation or Ontology to whichever is easier.

## Required Execution Order

Do not skip or reorder these steps:

1. Repository instructions
2. Ontology
3. Relevant source
4. Existing tests
5. Current runtime behavior
6. Classify the issue
7. Determine the persistence boundary
8. Plan the minimal change
9. Implement
10. Widget tests
11. `dart analyze`
12. `flutter analyze`
13. `flutter test`
14. Web build
15. iOS Simulator build
16. iPhone runtime
17. 320px Web runtime
18. Accessibility
19. Text scaling
20. Contrast
21. Git diff audit
22. Human review

If a required runtime or validator cannot execute, report it as unverified. A build is not a substitute for runtime validation, and a structural check is not the official validator.

## Classify Before Editing

For every touched surface, record:

- domain entity, if any;
- persistence state: `PERSISTED`, `IN_MEMORY`, `STATIC_DEMO`, `DERIVED`, or `NOT_IMPLEMENTED`;
- capability state: `REAL`, `DEMO_BUT_ACCURATE`, `PLACEHOLDER`, `PLANNED`, or `UNAVAILABLE`;
- action state: `AVAILABLE`, `DISABLED_WITH_REASON`, `PLACEHOLDER_WITH_REASON`, or `HIDDEN`;
- relevant interaction states such as `SUBMITTING`, `SUCCESS`, or `ERROR`;
- whether a D2 dependency exists.

Never preserve or create a dead interaction. Do not use fake success or permanent-storage wording for in-memory data.

## Implementation Rules

- Reuse the existing Material 3 design system, spacing, type, cards, sheets, form fields, loading, error, and empty-state components.
- Keep one visual and hit-test unit in one viewport and clipping lifecycle.
- Keep visible labels, selected backgrounds, icons, semantics, and hit regions synchronized.
- Give writes an immediate submission lock when repetition is possible; emit at most one success feedback event.
- Make dates, times, pets, record targets, and Demo boundaries visible when they affect user intent.
- Preserve iOS safe areas, keyboard behavior, scrolling, desktop width constraints, and 320px layouts.
- Add meaningful semantics to clickable cards, quick actions, calendar days, guide cards, and navigation tiles.
- Test Chinese text, text scaling, focus order, reduced motion, and contrast; do not hard-code unvalidated accessibility claims.
- Keep UI, copy, icons, and interaction original. Do not reproduce competitor layouts or content.

Do not turn a synchronous in-memory Repository into an asynchronous persistence layer solely to standardize UI code. That belongs to D2.

## D1b Allowed Scope

For the current D1b implementation, include only:

1. Stop fabricating arrival dates.
2. Express Records and Reminders memory boundaries accurately.
3. Make Reminder time visible and editable instead of silently defaulting it.
4. Present static Guide articles as demonstration content, not formally reviewed publication.
5. Remove or accurately disable dead Settings interactions.
6. Do not present preference switches without downstream consumers as active features.
7. Provide truthful Home and Reminder empty states.
8. Add semantics to key clickable cards and Calendar dates.
9. Use Chinese character-count semantics.
10. Fix Action Color contrast based on validation.
11. Use a visually accurate dog icon.
12. Prevent duplicate Help Feedback actions and Snackbar stacking.

Allow Care History duplicate-title cleanup or an extremely low-risk hierarchy adjustment only when trivial and contained.

## Separate Web Persistence Blocker

Treat Web `sharedIndexedDb` refresh data loss as `SEPARATE_BLOCKER`. Do not investigate or change Drift, WASM, worker, executor, schema, or database configuration during D1b. Require a separate Web Persistence Investigation plan and stop conditions.

## Forbidden Actions

Without a separate, explicit task approval, do not:

- modify Drift Schema or run a migration;
- add or upgrade dependencies;
- modify Backend, Website, or Mini Program repositories;
- rewrite Router or Riverpod architecture;
- implement authentication, cloud sync, or system notifications;
- implement real image upload, CMS, API integration, or feedback delivery;
- build an unsaved-changes system, record detail, or full custom-species workflow;
- perform a major home redesign or giant design-system rewrite;
- create fake Backend behavior, fake upload, fake send, or fake success to fill a UI gap.

## Validation Contract

Before Human Review, verify all applicable items:

- `dart analyze` has no issues;
- `flutter analyze` has no issues;
- all tests pass;
- Web build succeeds;
- iOS Simulator build succeeds;
- `git diff --check` passes;
- iPhone 17 flow passes;
- 320px Web flow passes without overflow;
- D1a `AppChoice` scrolling and clipping regression passes;
- touched scope has no fake success or dead interaction;
- accessibility semantics, text scaling, contrast, keyboard, safe area, sheets, dialogs, scrolling, and back navigation are checked;
- persistence wording matches actual implementation;
- Drift Schema and dependencies are unchanged;
- Git diff contains only the approved scope.

Report actual results and any unverified requirement. Stop for Human Review after the agreed commit or uncommitted handoff; do not continue into D2.
