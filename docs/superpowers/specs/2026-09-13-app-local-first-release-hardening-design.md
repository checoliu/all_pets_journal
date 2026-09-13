# App Local-First Release Hardening Design

## Status

- Document status: `READY_FOR_HUMAN_SPEC_REVIEW`
- Design direction: Human-approved local-first release hardening
- Implementation status: not started in this run
- Baseline commit: `81cba0d7e31d347205f88add769c551dcb02c023`
- Baseline branch before this document: `feature/app-xiaowan-media-icons`
- Working branch: `feature/app-local-first-hardening`
- Native persistence target: iOS and other supported native SQLite platforms
- Web persistence status: buildable, but production persistence release remains blocked by `WEB-P0`

This document is the release-hardening design gate for the existing Flutter App. It records the current architecture, the target user-visible contract, test boundaries, issue priorities, and safe implementation phases. It does not authorize a dependency change, a Drift schema change, a backend integration, or a product capability expansion.

## Goal

Make the existing local-first App reliable and coherent enough for a controlled Demo V1 / native release review by hardening the complete journey:

`first run → create or import a pet → choose current pet → home → care → records → calendar → profile → reminders → settings → process restart`

The result must preserve user-entered data, keep every state truthful, recover safely from expected local failures, and remain usable on iPhone-class and narrow Web layouts. This phase improves correctness, resilience, copy, and interaction quality around capabilities already present; it does not add a new product system.

## Current Baseline

The audited baseline already contains:

- `MaterialApp.router` with `go_router`, a root bootstrap gate, and a stateful four-tab shell.
- Main tabs: 首页、日历、小万、我的.
- Drift schema version 4.
- Persisted `Pet`, user preferences, `PetRecord`, `Reminder`, `CareTask`, `CareCompletion`, pet photos, and record-media relationships.
- Application Support storage for the native database and App-managed media copies.
- Explicit first-run creation and sample import; the database is not silently seeded.
- Transaction boundaries for reminder scheduling, care completion, pet lifecycle deletion, and record-media creation/deletion.
- Recovery UI for database open or verification failures.
- A truthful local-only Xiaowan product shell with no real provider call, upload, recognition, or generated reply.
- A known upstream Web persistence durability blocker documented in `docs/WEB_PERSISTENCE_BLOCKER.md`.

The current route graph is centered in `lib/app/router.dart`. Persistence initialization and repair are centered in `lib/core/persistence/app_bootstrap_controller.dart`, `lib/core/persistence/app_database.dart`, and repository providers. Feature UI remains feature-first under `lib/features/`.

Current cold-start behavior is important to distinguish from the target design: a ready workspace opened at `/splash` currently shows an entry action before `/home`; an empty workspace is intercepted by the bootstrap gate and shown the first-launch experience.

## Product Principles

1. **Local first is a real storage promise on native platforms.** If the UI says data is saved on this device, a process restart must restore it.
2. **No silent data invention.** Empty storage stays empty until the user creates data or explicitly imports examples.
3. **No partial facts.** Care completion, linked records, task state, recurrence advancement, and reminder advancement remain atomic.
4. **Plans and facts stay distinct.** A `Reminder` is a schedule rule, a `CareTask` is one executable occurrence, and a `CareCompletion` is an append-only completion fact.
5. **The current pet is a persisted workspace scope.** All pet-scoped screens must agree on it or show an explicit no-pet state.
6. **Media failures degrade locally and understandably.** A missing file must not crash the App or make unrelated data inaccessible.
7. **Destructive actions are explicit and recoverable where the ontology allows.** The App does not imply that soft-deleted history was physically erased.
8. **Capability truth outranks visual completeness.** Unavailable notifications, feedback delivery, AI, cloud sync, and Web durability must not look operational.
9. **Responsive behavior is part of correctness.** A 320 px viewport, keyboard, safe area, large text, and scroll position must not hide the primary action.
10. **No release-hardening workaround may weaken domain invariants.** Especially, WEB-P0 must not be hidden with dummy writes, delays, transaction splitting, or fake success.

## In Scope

- First-run, empty-workspace, loading, ready, and recovery routing behavior.
- Pet creation, editing, photo selection boundary, deletion confirmation, and origin-aware return behavior.
- Multi-pet list, switcher, persisted current-pet repair, and cross-page pet scope consistency.
- Home hierarchy, empty states, Today Care, quick record, recent records, media, and navigation entry points.
- Today Care completion, skip, duplicate warning, all-pet scope, history, failure feedback, and terminal-state presentation.
- Record creation, custom type, occurred time, weight unit, zero-to-nine local photos, list/calendar/profile presentation, and safe deletion.
- Calendar date scoping and date-linked record/reminder presentation.
- Pet profile and history states, including explicit empty and unavailable media states.
- Reminder creation, editing, ordering, pin/important state, deletion, linked task completion, and system-notification truthfulness.
- My, persisted settings, local-mode explanation, help, feedback boundary, local data clearing, and recovery messaging.
- Xiaowan local draft usability and truthful unavailable state without changing its capability boundary.
- Native process-restart and database-reopen acceptance.
- iPhone-class and 320/390/430 px layout, keyboard, sheet/dialog, safe-area, scroll, and back-navigation quality.
- Automated and Human acceptance coverage needed to support the above.

## Out of Scope

- Any backend, cloud sync, account, social login, household collaboration, or cross-device conflict resolution.
- System notification scheduling, notification permissions, remote push, or background execution.
- Real feedback delivery or support-ticket backend.
- Real AI, provider integration, PetVision, media upload, generated replies, or knowledge retrieval.
- New media types, video, arbitrary files, crop packages, cloud object storage, or image editing.
- New Drift tables, columns, indexes, migrations, or schema-version changes.
- Changing `Pet`, `PetRecord`, `Reminder`, `CareTask`, or `CareCompletion` ontology.
- Restoring Guide as a primary product surface.
- Resolving WEB-P0 with a business-layer workaround.
- Android release certification, App Store submission, Web production release, website work, backend work, or mini-program work.
- New third-party dependencies or unrelated package upgrades.

## Existing Architecture

| Concern | Current implementation | Hardening boundary |
| --- | --- | --- |
| App composition | `lib/app/app.dart` uses `MaterialApp.router` | Keep one router-based entry; do not add platform-specific fake roots |
| Routing | `lib/app/router.dart` uses root `ShellRoute` and `StatefulShellRoute.indexedStack` | Correct bootstrap redirects, back behavior, and state retention without changing the four-tab information architecture |
| Bootstrap | `lib/core/persistence/app_bootstrap_controller.dart` opens, verifies, classifies, retries, repairs current pet, imports examples, and clears local data | Keep destructive recovery user-initiated; make all transitions deterministic and testable |
| Database | `lib/core/persistence/app_database.dart`, schema version 4 | No schema changes in Phase 4; verify reopen and migration behavior already defined |
| Pet state | Drift repository plus Riverpod providers in pet/mock provider layers | UI mutations continue through controller/repository/service boundaries, never a global mutable list |
| Preferences | `DriftUserPreferenceRepository` | Persist current pet and supported preferences; unavailable preferences remain non-actionable |
| Records | `DriftRecordRepository` and record providers | Retain occurred-time semantics, pet scoping, soft delete, and stable ordering |
| Record media | media assets, links, `RecordMediaService`, App-managed files | Retain 0–9 invariant, transaction/compensation rules, reference-aware cleanup, and neutral missing-file UI |
| Reminders | `DriftReminderRepository`, providers, `ReminderSchedulingService` | Reminder stays schedule-only; create/edit/delete must coordinate pending tasks through the service boundary |
| Care | Drift task/completion repositories, `CareTaskActionService`, care providers | Completion remains append-only and transactional; UI must not expose a destructive undo |
| Pet lifecycle | `PetLifecycleService` | Soft-delete pet, disable reminders, cancel pending tasks, preserve history, repair current pet atomically |
| Pet media | `PetMediaService`, `MediaStorageService`, `PersistedPetAvatar` | Copy into App-controlled storage; compensate failed writes; missing media must degrade safely |
| Xiaowan | controller/service contracts with unavailable production implementations | Keep drafts local to page lifetime and provider calls at zero |
| Responsive UI | `ResponsivePage`, shared cards, choices, status views, feedback primitives | Reuse the design system; fix feature-local overflow and focus issues without redesigning unrelated pages |

The production provider graph should remain replaceable: pages consume Riverpod state and feature controllers; repositories own persistence; multi-entity invariants belong to domain services. Release hardening must not move database calls directly into widgets.

## Local Persistence Invariants

1. `Pet`, current-pet selection, supported preferences, `PetRecord`, `Reminder`, `CareTask`, `CareCompletion`, pet media metadata, and record-media links are native-persisted state.
2. Example data is imported only after an explicit user action, only into an empty active-pet workspace, and only once for the same stored import marker.
3. Bootstrap repairs a stale `currentPetId` to the first active pet or `null`; it never fabricates a pet.
4. `occurredAt` is the event time and must not be replaced by `createdAt` or a fresh `DateTime.now()` during restore.
5. Stored instants keep the existing UTC/Unix-second database semantics; recurrence keeps the existing local wall-clock calendar semantics.
6. Pet deletion uses `PetLifecycleService`; direct pet-row deletion from a page is prohibited.
7. Care completion uses `CareTaskActionService`; direct multi-repository writes from a page are prohibited.
8. Reminder lifecycle changes that affect tasks use `ReminderSchedulingService`.
9. A completion is append-only. Repeating a completion request returns the existing terminal result or an idempotent outcome; it does not delete or rewrite the completion.
10. A completed task has exactly one completion. A linked generated record, completion row, task terminal state, recurrence task, and reminder advancement commit or roll back together.
11. Skipping a task records the reason and terminal metadata but does not create a completion or fake record.
12. Record media creation persists record, assets, and ordered links atomically after file import; database failure triggers safe file compensation.
13. A missing or corrupt managed media file does not invalidate the owning pet or record row.
14. Clearing local data covers all user-owned rows, supported preferences, import markers, local actor identity, and App-managed media. A partial media cleanup failure is reported explicitly.
15. Database open/verification failure never triggers silent reset. Retry and diagnostic rebuild remain separate, user-initiated actions.
16. Web `sharedIndexedDb` immediate-reload durability remains `BLOCKED_BY_WEB_P0`; native acceptance evidence must not be generalized into a Web persistence claim.

## First-Run and Empty States

### Target state routing

| Bootstrap state | Target surface | Required behavior |
| --- | --- | --- |
| Loading | Full-page loading state | One concise local-storage label; no actionable product content underneath |
| Empty | First-launch page | Offer “添加宠物” and explicit “导入示例”; explain local storage without implying login or cloud |
| Ready | Restored product entry | Enter the current pet workspace directly; an ornamental splash must not require an extra tap on every cold start |
| Recoverable failure | Recovery page | Explain that existing data is not automatically deleted; provide retry and separately confirmed diagnostic rebuild |
| Fatal unsupported storage | Explicit unavailable state | State the actual platform/storage limitation; never fall back to memory while claiming persistence |

First launch must remain usable without a pet photo, login, network, notification permission, or example import. System back/cancel from pet creation must return to the same empty workspace without creating a row. Reopening an empty database remains empty.

The existing ready-workspace `/splash` tap is a confirmed product-friction observation, not a data defect. Phase 4.1 should resolve the post-bootstrap destination deterministically while keeping the branding moment non-blocking.

## Pet Creation and Editing

- Creation requires only fields already required by the current form contract; optional birth, arrival, weight/management information, and photo must not become hidden blockers.
- Photo selection is optional. A pending photo remains form-local until the pet mutation succeeds.
- Successful creation writes one pet. Rapid repeated submission cannot create duplicates.
- Origin behavior remains explicit:
  - first launch and switcher origin may set the newly created pet as current;
  - all-pets management origin returns to the list without silently changing the previous current pet.
- Cancel, back, picker cancel, validation failure, and repository failure create no pet and no managed media asset.
- Edit loads the requested pet by ID, pre-fills the current persisted values, updates the same ID, and preserves pet count.
- Species remains governed by the existing taxonomy and legality review; release hardening does not reinterpret custom species or legal status.
- Photo replacement/removal must keep the current reference-safe cleanup behavior. The original managed file is deleted only after the new reference state is known and only when no remaining entity references it.
- Delete continues to use strong confirmation and `PetLifecycleService`; history preservation and current-pet repair are visible after navigation returns.
- Loading, missing-pet, and repository-failure surfaces must each provide a clear next action instead of a blank form.

## Multi-Pet / Current Pet

- One persisted `currentPetId` is the authoritative App workspace scope.
- Home, Calendar, Records, Reminders, Profile, Today Care, and Xiaowan context must either use that same pet or clearly label an all-pets scope.
- A provider may defensively display the first active pet while bootstrap repair completes, but the persisted ID must be repaired; a UI-only fallback is not sufficient.
- Selecting a pet from the switcher persists the choice before dependent surfaces claim that the switch is complete.
- The all-pets page distinguishes selection from deletion and keeps the bottom add action reachable above the safe area.
- Deleting the current pet selects another active pet deterministically or returns to the first-launch empty state when none remain.
- A stale task, reminder, record, or route parameter must not crash a widget through an unchecked `firstWhere` or forced async value. It should be omitted from the active scope or shown as unavailable while preserving stored history.

## Home

Home is the restored local workspace, not a marketing page. Its release target is:

1. Current pet identity and photo state.
2. Current-pet switch and profile/reminder entry points.
3. Today Care with clear current/all-pets scope.
4. Quick Record actions appropriate to the current species category.
5. Recent persisted records and their media.
6. Explicit add-pet/all-pets access without duplicate ambiguous icons.

Required states:

- No pet: one calm empty state with a primary add action and optional explicit example import route.
- Pet present but no tasks: “今天暂时没有照护任务”; do not generate a task for visual fullness.
- Pet present but no records: explain how to create the first record.
- Missing avatar bytes: neutral photo-unavailable/add-photo presentation, never a fake species portrait.
- Record/media stream loading or failure: preserve the rest of Home and isolate the affected section.

The Home hero should use one shared spacing track. The audited duplicate horizontal spacer between the portrait and identity content is a P2 visual observation for Phase 4.6, not a reason to restructure Home.

## Today Care

- Default scope is the current pet. “全部宠物” is an explicit temporary scope and is visibly labeled.
- Ordering remains: overdue, soon due, normal pending, completed, skipped.
- Actionable states are pending and derived overdue. Completed, skipped, and cancelled states are terminal in the current contract.
- Complete opens one confirmation surface with pet, task, local actor “我”, optional note, and a synchronous submit lock.
- Duplicate-risk rules remain product safeguards rather than veterinary standards. Force-continue requires an override reason where the existing rule requires it.
- Skip requires a reason and never creates a completion or ordinary completion record.
- Completion success returns once, updates the task immediately from persisted provider state, and appears in care history with the note and linked-record indicator.
- A second completion request must be idempotent and must not expose a fake undo.
- Failure leaves the dialog open, restores its action, and shows one understandable error.
- Pet lookup for a task must tolerate stale/deleted relationships. The current synchronous forced lookup is a P1 release-risk observation to harden without changing foreign-key policy.
- Bird/reptile process disclaimers remain concise and must not imply legal or professional husbandry approval.

## Records and Record Media

- A `PetRecord` is an occurred fact for exactly one pet.
- Record type persists a stable code. A custom record persists `recordType = custom` plus the trimmed, validated per-record custom name.
- `occurredAt` is selected explicitly, cannot be in the future, and is the value saved and later grouped by Calendar.
- Weight stores structured value and unit. Display labels must never be concatenated back into an editable numeric field.
- Record creation accepts zero through nine validated photos using the existing picker and media service.
- Photos are copied into App-controlled storage before their paths are treated as durable.
- Picker cancel preserves existing draft text and selected photos; form cancel creates no record, media row, link, or managed file.
- Create failure cannot leave a visible record with missing links or orphan managed files when compensation is safe.
- Record deletion keeps the existing soft-delete and reference-aware media cleanup semantics.
- Missing or corrupt photo bytes render a neutral failure tile and leave record text/time readable.
- Recent records, Calendar, and Pet Profile read the same persisted record stream and use the same preferred custom-type label.
- Phase 4 does not add media reordering, photo editing, captions, video, arbitrary files, cloud URLs, or image metadata columns.

## Calendar

- Calendar is scoped to the current pet and the device-local calendar date.
- Records are grouped by `occurredAt`; reminders are grouped by their next scheduled time; neither uses row creation time as a substitute.
- Changing month or day updates the selected-date list without changing the current pet.
- Days with no events show an intentional empty state and a clear record action.
- Each visible record/reminder remains readable if its media is absent.
- The existing Calendar is a browsing surface, not a record-detail editor. Phase 4 must not invent an unimplemented detail route merely to make a card appear tappable.
- Care History remains a separate explicit entry unless Human approves information-architecture consolidation.
- Process restart restores database content but does not need to persist transient selected calendar day or scroll offset.

## Pet Profile / History

- The header uses the actual current pet photo when available and a neutral photo state otherwise.
- Identity, species/category, breed/type, dates, weight/management data, and species-specific details reflect the persisted pet row.
- Edit always targets the current profile pet ID and returns to the same profile after a successful update.
- History uses persisted records and media, ordered by occurred time.
- A pet with no history receives an explicit empty-history explanation and record action; a blank gap is not an acceptable release state.
- A deleted or missing route pet shows an unavailable/not-found state and a safe route back, never another pet’s data.
- Profile does not infer medical conclusions from photos, species, or record trends.

## Reminders

- `Reminder` is a future schedule rule with pet, title/type, scheduled time, repeat rule, enabled, pinned, important, and lifecycle metadata.
- It has no completion boolean. The visible completion action resolves the current linked `CareTask`; the resulting `CareCompletion` remains append-only.
- Creating an enabled reminder and its first task is one transaction.
- Editing schedule fields coordinates cancellation/replacement of pending occurrences through `ReminderSchedulingService`.
- Pin and important state persist on the same reminder ID and determine stable sorting before scheduled time.
- Delete requires confirmation, soft-deletes/disables the rule, and cancels future pending tasks while retaining historical tasks/completions.
- No notification permission is requested and no OS schedule is claimed. The page keeps the explicit “目前不会发送系统通知” boundary.
- Completion, edit, and delete use independent submit/processing locks; success appears once and failure is the only reason for an error surface.
- Empty state, picker cancel, invalid title, storage failure, and no-actionable-linked-task states all remain operable.

## My / Settings / Help & Feedback

- “我的” accurately identifies the current mode as local and not logged in.
- Current-pet count and management link use persisted active pets.
- Default weight-unit preference persists and does not retroactively convert historical values.
- “按宠物自动” follows the existing species/history rule and still allows a per-record unit override.
- App-internal notification preference or gentle-motion preference must not be presented as an effective switch until it has a complete downstream consumer. Current unavailable rows stay disabled/informational.
- Clear Local Data keeps the strong text confirmation, submit lock, transactional database clear, media cleanup result, and empty-workspace navigation.
- Help content describes the actual current navigation and capability boundaries.
- The feedback form validates local input only. It must continue to say that content was checked locally and not sent; it must not request contact information or show a fake ticket/success state.
- Privacy policy, user agreement, version, contact, and release metadata remain informational until real publishable content exists; Phase 4 may improve the unavailable state but may not fabricate legal completion.

## Xiaowan Boundary

- User-facing brand is “小万”; internal `Ai*` names may remain.
- Suggestions only fill the composer.
- Text and up to nine selected images are local page-lifetime drafts.
- Picker cancel, replace, and remove affect only the draft.
- Draft images do not create `MediaAsset`, do not become pet or record media, and are not restored after page-state disposal.
- Production service and uploader remain unavailable; send stays disabled.
- There is no fake loading, upload, recognition, assistant reply, completion success, provider key, or direct provider endpoint.
- The existing local pet-context visual may identify a selected pet only with its real pet photo; a species icon is taxonomy, not pet identity.
- Phase 4 may harden keyboard dismissal, accessibility, spacing, overflow, and truthful error/unavailable copy, but cannot enable AI behavior.

## Navigation

- The four-tab stateful shell remains 首页、日历、小万、我的 and retains tab state where the current architecture already does.
- Bootstrap gates data-dependent routes before product content builds.
- Empty-workspace routes are limited to first-launch and pet-creation paths; protected product routes cannot display a fabricated pet.
- Ready cold start should resolve to `/home` without a mandatory second entry tap.
- Push routes use one return result and one pop. No controller, focus node, `BuildContext`, or `setState` use is allowed after disposal/pop.
- Modal sheets and dialogs own their controllers and focus nodes in their own `State`.
- Cancel and system back are non-mutating unless an explicit destructive confirmation has completed.
- Deep routes with missing IDs show an explicit unavailable state and a deterministic safe destination.
- Bottom navigation remains visible only on shell destinations and must not overlap scrollable content or keyboard-resized composers.

## Lifecycle / Restart

Native release acceptance must cover both database reopen and real process termination:

1. Fresh install/open produces empty state.
2. Create pet and optional photo, terminate, reopen, and restore it.
3. Change current pet, terminate, reopen, and restore the same active pet.
4. Create/edit/delete reminder, terminate, reopen, and restore the schedule state.
5. Create record with occurred time and media, terminate, reopen, and restore text, time, order, and readable media.
6. Complete and skip care tasks, terminate, reopen, and restore terminal state, completion evidence, note/reason, and history.
7. Delete current pet, terminate, reopen, and retain repaired current-pet selection plus preserved historical rows.
8. Change supported settings, terminate, reopen, and restore them.
9. Clear local data, terminate, reopen, and remain empty without example re-import.
10. Import examples, terminate, reopen, retain the correct count, and reject a repeated import.

App pause/resume must not recreate providers in a way that duplicates writes. Process death between file copy and database commit is assessed against the existing compensation design; Phase 4 must not promise crash-consistent file transactions beyond what is implemented and tested.

## Media Failure Handling

| Failure | Required product behavior |
| --- | --- |
| Picker unavailable | Keep form usable without photo and explain that photos cannot be selected on this platform |
| User cancels picker | Preserve current fields and existing draft photos; no error |
| Unsupported/oversized/corrupt selection | Reject that selection with one concise explanation; preserve prior valid draft state |
| Managed directory creation/copy fails | Do not claim save success; compensate safe partial files; keep user on the form |
| Database transaction fails after import | Roll back rows and remove only newly imported, unreferenced files |
| Stored file missing | Show neutral unavailable media; retain text data and navigation |
| Stored file unreadable/corrupt | Same as missing; no crash and no fake replacement image |
| Old photo cleanup uncertain | Preserve the file rather than risk deleting a shared reference; record a non-sensitive diagnostic outcome |
| Local data clear removes rows but some files remain | Enter empty data state and explicitly report partial media cleanup failure |

Logs and diagnostics must not print pet names, notes, image bytes, database content, or user filesystem paths.

## Responsive / Interaction Quality

- Required layout widths: 320 px, 390-class, 430-class, and desktop Web with a bounded content track.
- No horizontal overflow, clipped primary action, inaccessible bottom button, or text hidden behind the letter index, keyboard, bottom navigation, or safe area.
- Scrollable pages reserve sufficient bottom space for fixed composers or bottom actions.
- Keyboard behavior includes explicit dismissal where needed and tap-outside dismissal where already supported; form state survives focus changes.
- Sheets/dialogs fit at 320 px, scroll their content, and keep cancel/confirm actions reachable.
- Text scale and long pet/reminder/custom-type names must wrap or ellipsize without moving actions outside the viewport.
- Loading, empty, error, disabled, pressed, selected, completed, and destructive states use the existing shared design primitives.
- Success feedback is lightweight, singular, and non-blocking. Repeated taps cannot queue multiple success messages.
- Icon-only actions have meaningful labels, a usable hit target, and do not rely on color alone.
- Pet identity uses real photos or neutral photo states; species PNGs stay category illustrations and use `BoxFit.contain` without changing taxonomy.

## Truthfulness Rules

The following claims are prohibited until their real capability exists:

- “已同步”“已上传”“已备份到云端”.
- “提醒已发送” or “系统通知已开启”.
- “反馈已提交” or a ticket number when the form remains local-only.
- AI analysis, recognition, diagnosis, response, media understanding, or generation.
- A fake signed-in identity or demo account presented as real.
- Web data described as durable while WEB-P0 remains unresolved.
- An empty or fallback in-memory store described as permanent local storage.
- Static Guide content described as medically reviewed or officially published without governance evidence.
- Species-level care rules described as veterinary standards or legal husbandry approval.

Every success state must correspond to an awaited, successful state mutation. Every disabled action must state why it is unavailable when that reason is not otherwise obvious.

## Issue Priority Model

### Priority definitions

| Priority | Definition | Release treatment |
| --- | --- | --- |
| P0 | Crash, data loss/corruption, privacy/security leak, false persisted-success claim, broken primary journey, or violated append-only/transaction invariant | Stop implementation/release, preserve evidence, fix and rerun full affected matrix |
| P1 | Recoverable failure without safe UI, inconsistent current-pet scope, cold-start/navigation friction on the primary journey, inaccessible primary action, or meaningful cross-page state mismatch | Must close before Demo V1 release review unless Human explicitly accepts the limitation |
| P2 | Visual rhythm, copy consistency, accessibility refinement, non-primary empty-state polish, maintainability risk without current user harm, or developer-document drift | Close in Phase 4.6 when bounded; otherwise record without expanding scope |

### Baseline audit observations

No confirmed P0 was found in this static design audit.

P1 observations:

1. A ready returning workspace currently lands on an actionable splash before Home. This adds a repeated cold-start gate and can make restored state look less immediate.
2. Today Care resolves a task’s pet through a forced async value and unchecked relationship lookup in the presentation path. A stale/deleted relationship can become a presentation exception instead of a safe unavailable state.

P2 observations:

1. Pet Profile history has no dedicated empty-history card before its add-record action.
2. Home contains a duplicated horizontal spacing element in the current-pet hero row.
3. The all-pets selection set is pruned during `build`, which is avoidable mutable work in rendering and a maintainability risk.
4. README wording still describes an earlier mock/prototype boundary and does not fully represent the current local persistence/media/Xiaowan shell. This is documentation drift, not a runtime defect.

These are observations only. This run does not implement or claim fixes for them.

## Testing Strategy

### Repository and domain tests

- Preserve the existing schema-v4 migration, mapper, index, foreign-key, idempotency, soft-delete, and reopen tests.
- Exercise pet create/update/delete, current-pet repair, explicit example import, and local clear across database reopen.
- Exercise reminder create/edit/disable/pin/important/delete with pending task coordination.
- Exercise task complete/skip, duplicate completion, repeat generation, linked record, and rollback at each transaction stage.
- Exercise record-media 0–9 limit, order, compensation, shared-reference cleanup, missing/corrupt file, and reset.
- Use temporary database and media directories only; never touch the installed App’s Application Support data.

### Widget tests

- Cover bootstrap loading/empty/ready/recovery route decisions.
- Cover each main page with no pet, no section data, loading, and recoverable repository failure where the provider contract allows injection.
- Cover current-pet switch propagation across Home, Calendar, Reminders, Profile, and care scope.
- Cover create/edit/cancel/double-submit and form-controller lifecycle for pets, records, reminders, care completion/skip, settings, and feedback.
- Cover 320 px overflow, keyboard, safe-area bottom actions, modal scrolling, long text, and bottom-navigation state retention.
- Assert truthful copy and absence of fake login, upload, notification, feedback-send, provider call, AI reply, and Web persistence claims.

### Native integration acceptance

- Use a clean iPhone 17 Simulator install for first-run evidence.
- Use real terminate/relaunch cycles, not only `pumpWidget`, for persistence claims.
- Validate media by selecting a test image through the system picker and verifying the App-managed copy after relaunch.
- Capture the first Flutter exception and project stack frame for any failure; framework assertions after it are treated as secondary until disproved.

### Web boundary

- `flutter build web` remains required.
- Repository/business/widget tests remain required where supported.
- 320 px and desktop layout, navigation, and console-error review remain required.
- `sharedIndexedDb transaction → immediate reload` stays `BLOCKED_BY_WEB_P0`; no test may be weakened or given a fake flush to mark it green.

## Human Acceptance Matrix

| Journey | Setup | Human action | Expected result | Failure class |
| --- | --- | --- | --- | --- |
| Fresh first run | Uninstalled App / empty support data | Launch | First-launch screen; no pet or sample is invented | P0 if fake/persisted data appears |
| Returning launch | Existing current pet | Terminate and relaunch | Restored current-pet Home without mandatory entry gate | P1 until target is implemented |
| Create pet | Empty workspace | Add valid pet, optionally choose photo | One pet saved; correct origin return; photo survives relaunch | P0 for false success/data loss |
| Cancel pet | Empty or existing workspace | Enter form, edit fields, cancel/back | No new pet/media; previous current pet unchanged | P0 for mutation |
| Edit pet | Existing pet | Edit fields/photo, save, relaunch | Same ID/count; new values and safe media reference retained | P0 for duplicate/loss |
| Switch pet | At least two pets | Switch, visit all scoped tabs, relaunch | Same pet and matching data everywhere | P1 for mismatch |
| Delete pet | Multiple then final pet | Confirm delete | History preserved, pending plan stopped, current pet repaired or empty | P0 for history corruption |
| Today Care complete | Pending task | Add note, confirm, rapidly tap again | One completion, correct task/record/next occurrence, no undo | P0 for partial/duplicate fact |
| Today Care skip | Pending task | Enter reason, confirm | Skipped terminal state, reason in history, no completion/record | P0 for fake completion |
| Add record | Existing pet | Choose occurred time/type/text/0–9 photos, save | One record, correct time/type/media, visible across surfaces/relaunch | P0 for false success/loss |
| Record picker cancel | Draft record | Cancel picker then continue/cancel form | Existing draft retained; no orphan persisted media | P1/P0 depending on data mutation |
| Calendar | Records/reminders on several dates | Navigate month/day | Correct current-pet date grouping and empty-day state | P1 for wrong scope/time |
| Profile history | Pet with and without records | Open profile, edit, add record | Correct identity/history; explicit empty state; safe return | P1/P2 |
| Reminder lifecycle | Existing pet | Create, edit, pin, important, delete, relaunch | Same ID updated; order/state persisted; no OS-notification claim | P0 for duplicate/false claim |
| Clear local data | Populated workspace | Cancel once, then confirm phrase and clear | Cancel preserves all; confirm empties rows/media and remains empty after relaunch | P0 for unintended or incomplete claimed clear |
| Recovery | Simulated open failure | Retry; separately choose diagnostic rebuild | Retry does not delete; rebuild requires explicit confirmation | P0 for silent reset |
| Help/feedback | Any local workspace | Validate and submit local form | Truthful “not sent” outcome; no contact data/network | P0 for fake send/privacy leak |
| Xiaowan | Any workspace | Fill suggestion, choose/remove images | Draft only; send unavailable; no upload/provider/reply | P0 for fake/network behavior |
| Narrow layout | 320 px viewport | Complete all primary flows | No overflow, hidden action, unsafe-area collision, or stuck keyboard | P1 |

## Escalation / Stop Conditions

Implementation must stop and request Human review if any of the following occurs:

1. A required fix needs a new dependency, schema migration, platform entitlement, signing change, or notification permission.
2. A proposed change weakens a transaction, foreign-key, idempotency, append-only, soft-delete, or current-pet invariant.
3. A media cleanup change cannot prove that a file is unreferenced.
4. A native persistence test shows data loss, duplicate rows, silent sample import, or false success.
5. A route correction would change the approved four-tab architecture or remove an existing user journey rather than harden it.
6. WEB-P0 would require a dummy write, delay, transaction split, forced close/reopen, transaction removal, or claim of successful Web durability.
7. Help, legal, notification, Xiaowan, or feedback copy would need to imply a capability that does not exist.
8. The worktree contains an unclassified change or a protected local Xcode/media file would be overwritten, staged, or normalized.
9. A failure cannot be reproduced without reading or logging user content that should remain private.
10. Human acceptance contradicts this contract or reveals a product decision rather than an implementation defect.

## Implementation Phasing Recommendation

The order is driven by dependency and release risk, not visual prominence.

### Phase 4.1 — First-run, current pet, and navigation correctness

Primary areas: `lib/app/router.dart`, bootstrap gate/controller, first-launch/local-mode screens, current-pet providers/controllers, and targeted route/bootstrap tests.

Exit condition: empty, ready, loading, and recovery states route deterministically; ready cold start restores the product workspace; current-pet repair and pet-origin return rules remain correct after relaunch.

### Phase 4.2 — Home and Today Care

Primary areas: Home composition, Today Care presentation/provider boundaries, care dialogs/history, and care widget/domain regression tests.

Exit condition: current/all-pet scope, ordering, complete/skip/idempotency, stale relationship handling, empty/loading/error states, and narrow layouts pass without changing care persistence semantics.

### Phase 4.3 — Records, Calendar, and Pet Profile

Primary areas: add-record flow, record/media presenters, Calendar, Pet Profile/history, and existing record/media persistence tests.

Exit condition: occurred-time, custom type, weight unit, 0–9 media, cross-page consistency, missing-media degradation, empty history, deletion, and native relaunch paths pass.

### Phase 4.4 — Reminders, My, Settings, and Help & Feedback

Primary areas: reminder page/dialogs, scheduling provider/service integration surfaces, Profile/Settings, local clear, help/feedback, and targeted widget tests.

Exit condition: reminder lifecycle and sorting persist; unavailable notification/legal/feedback states remain truthful; settings and clear-data flows survive restart and failure.

### Phase 4.5 — Lifecycle, recovery, and damaged/missing local state

Primary areas: bootstrap recovery, database reset/backup diagnostics, media read/cleanup boundaries, lifecycle test harnesses, and installed-App restart scenarios.

Exit condition: process death, reopen, stale current pet, missing/corrupt media, database open failure, retry, rebuild, import, and clear are deterministic with no silent reset or false success.

### Phase 4.6 — Release regression, visual, accessibility, and copy closure

Primary areas: shared status/feedback/responsive primitives plus only the feature-local UI needed to close recorded P2 observations; README may be updated only if separately included in the approved phase scope.

Exit condition: full analyzer/test/build suite passes, Human iPhone 17 and 320/390/430 px matrix passes, all user-visible capability claims match reality, and no P0/P1 remains open without explicit Human acceptance.

Phase 4.1 precedes feature polish because routing and scope determine which data every later surface renders. Phase 4.5 follows feature closure so failure injection exercises the final mutation paths. Phase 4.6 is last to prevent visual/copy changes from hiding unfinished state handling.
