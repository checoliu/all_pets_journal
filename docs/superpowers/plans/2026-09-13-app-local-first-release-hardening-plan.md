# App Local-First Release Hardening Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Harden the existing local-first Flutter App into a truthful, coherent end-to-end Native product experience before cloud/backend AI integration.

**Architecture:** Preserve the current GoRouter/Riverpod/Drift v4/repository/domain transaction architecture. Fix confirmed state, persistence, navigation, failure-handling and release-level UX defects in small reviewable slices without inventing backend contracts or changing the database schema by default.

**Tech Stack:** Flutter, Dart, Riverpod, GoRouter, Drift v4, existing image/media stack and existing project dependencies.

**Spec:** docs/superpowers/specs/2026-09-13-app-local-first-release-hardening-design.md

## Execution Contract

Implement the tasks in order. Each numbered task is one reviewable change and, after its targeted and nearby tests pass, one semantic commit. Do not combine tasks into a single release-sized commit.

Before each task:

```bash
git branch --show-current
git rev-parse HEAD
git status --short --untracked-files=all
git diff --check
```

The expected branch is `feature/app-local-first-hardening`. Preserve these local-only files exactly as they are and never stage them:

```text
ios/Runner.xcodeproj/project.pbxproj
ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme
ios/Runner/Base.lproj/Main.storyboard
assets/images/guides/guide_cat_water.jpg
```

Before every task commit, prove that the protected paths are absent from the index:

```bash
git diff --cached -- \
  ios/Runner.xcodeproj/project.pbxproj \
  ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme \
  ios/Runner/Base.lproj/Main.storyboard \
  assets/images/guides/guide_cat_water.jpg
```

Expected output: no output.

### Non-negotiable invariants

- Drift stays at schema version 4. This plan adds no table, column, index, migration, generated Drift change, or data reset.
- Do not add, remove, or upgrade dependencies. `pubspec.yaml` and `pubspec.lock` remain unchanged.
- `CareCompletion` remains append-only. Completing an already terminal task is idempotent and never becomes an undo.
- `Reminder` remains a schedule rule. It has no persisted completion flag and does not imply an OS notification.
- Pet, reminder, record, care, and media mutations continue through the existing repositories and domain services. Widgets do not write Drift rows directly.
- Pet deletion continues through `PetLifecycleService`; care completion continues through `CareTaskActionService`; reminder lifecycle continues through `ReminderSchedulingService`; record media continues through `RecordMediaService`.
- Pet and record media remain reference-safe. Missing or corrupt bytes degrade to a neutral unavailable state without inventing replacement media.
- Xiaowan remains a page-lifetime text-plus-0–9-image draft. Send remains unavailable. Provider calls, uploads, recognition, generated replies, fake loading, and fake success remain zero.
- Do not add backend, cloud, auth, security storage, provider endpoints, notification permissions, video/file attachments, Website, or Mini Program work.
- `WEB-P0` remains an upstream `sharedIndexedDb` commit-durability blocker. Do not add dummy writes, delays, transaction splitting, close/reopen, transaction removal, or a false Web durability claim.

### Escalation gates

Stop and request Human review before proceeding if a task requires any of the following:

1. A schema or dependency change.
2. A platform entitlement, signing, notification permission, backend, auth, provider, or secure-storage change.
3. A weaker transaction, foreign-key, idempotency, append-only, soft-delete, or reference-count invariant.
4. A destructive fallback, silent database reset, sample re-import, or data-loss behavior.
5. An ambiguous product decision, including adding a new route, record type, reminder meaning, media type, or care state.
6. A workaround for `WEB-P0` or a claim that Web immediate reload durability passed.
7. An unclassified dirty file or any protected local file entering the index.

## Task 1: Phase 4.1 — Restore returning users directly and stabilize current-pet navigation

**Files:**

- Modify: `test/app_test.dart`
- Modify: `test/local_persistence_test.dart`
- Modify: `lib/app/app.dart`
- Modify: `lib/features/pets/all_pets_page.dart`
- Inspect only unless a failing test proves a defect: `lib/app/router.dart`
- Inspect only unless a failing test proves a defect: `lib/core/persistence/bootstrap/app_bootstrap_controller.dart`
- Inspect only unless a failing test proves a defect: `lib/core/persistence/persistence_providers.dart`

**Interfaces consumed:** `AllPetsJournalApp.initialLocation`, `appRouterProvider`, `_AppBootstrapGate`, `AppBootstrapController.initialize`, `petsProvider`, `currentPetIdProvider`, `currentPetProvider`, `PetMutationController.selectPet`, `PetLifecycleService`.

**Produces:** deterministic startup routing for empty and ready workspaces, persisted current-pet repair evidence, and render-pure all-pets selection projection. It does not produce a new route or persistence field.

- [ ] **Step 1: Write the failing ready-workspace startup test**

  In `test/app_test.dart`, add a test that pumps `const AllPetsJournalApp()` without overriding `initialLocation`, using `seededPersistenceOverrides()`. Assert that, after `pumpAndSettle`, `Key('home-page')` is present and `Key('splash-page')` is absent.

  ```bash
  flutter test test/app_test.dart --plain-name '返回用户默认冷启动直接进入首页'
  ```

  Expected before implementation: **FAIL**, because `AllPetsJournalApp` defaults to `/splash`.

- [ ] **Step 2: Add the complete bootstrap/current-pet matrix before implementation**

  In `test/local_persistence_test.dart`, add or strengthen tests with real in-memory `AppDatabase` rows for:

  - zero pets → first-launch surface;
  - one pet with no `currentPetId` → repair to that pet and show Home;
  - multiple pets with a valid `currentPetId` → retain that pet and show its Home identity;
  - multiple pets with a stale `currentPetId` → persist the first active pet ID, then show that pet;
  - database reopen after selecting a different pet → restore the same selection;
  - cancelling/backing out of the first-pet flow → remain empty and create no pet;
  - ready-workspace back navigation from a pushed pet screen → return to Home without a splash loop.

  Keep the existing explicit `/splash` tests: `/splash` remains a valid explicit route, but is no longer the production default.

  ```bash
  flutter test test/local_persistence_test.dart --plain-name '冷启动按宠物数量和当前选择恢复正确入口'
  ```

  Expected before implementation: the ready/default-location case **FAILS**; existing empty and repair behavior should remain green.

- [ ] **Step 3: Add a render-purity regression for all-pets selection**

  In `test/app_test.dart`, enter batch mode, select a pet, update the injected repository so that pet is no longer active, pump the stream update, and assert:

  - no exception from `tester.takeException()`;
  - the displayed selected count excludes the removed ID;
  - the destructive action cannot target the no-longer-visible ID.

  ```bash
  flutter test test/app_test.dart --plain-name '全部宠物在列表变化时不会在 build 中修改选择集'
  ```

  Expected before implementation: **FAIL** or expose the current build-time `_selectedIds.removeWhere` behavior.

- [ ] **Step 4: Implement the smallest startup correction**

  In `lib/app/app.dart`, change only the production default:

  ```dart
  const AllPetsJournalApp({this.initialLocation = '/home', super.key});
  ```

  Do not remove `/splash`, add a timed redirect, or duplicate bootstrap logic in `main.dart`. `_AppBootstrapGate` remains responsible for loading, empty, ready, and recovery classification.

- [ ] **Step 5: Remove mutation from `AllPetsPage.build`**

  Replace the in-build `_selectedIds.removeWhere(...)` with a local projection:

  ```dart
  final visibleSelectedIds = _selectedIds.intersection(activeIds);
  ```

  Use `visibleSelectedIds` for count, selected state, button enablement, and the IDs passed to a user-triggered delete operation. Mutate `_selectedIds` only from event handlers such as selection, leaving batch mode, or a completed delete. Do not change `PetLifecycleService` or deletion semantics.

- [ ] **Step 6: Run targeted and nearby tests**

  ```bash
  flutter test test/app_test.dart
  flutter test test/local_persistence_test.dart
  flutter test test/b1_interaction_test.dart
  git diff --check
  git diff -- lib/app/app.dart lib/features/pets/all_pets_page.dart test/app_test.dart test/local_persistence_test.dart
  ```

  Expected: all pass; no route loop, fabricated pet, sample import, or protected-file diff.

- [ ] **Step 7: Commit only this slice**

  ```bash
  git add lib/app/app.dart lib/features/pets/all_pets_page.dart test/app_test.dart test/local_persistence_test.dart
  git diff --cached --check
  git commit -m "fix: restore returning user startup state"
  ```

## Task 2: Phase 4.2 — Harden Today Care relationship resolution and Home state projection

**Files:**

- Modify: `test/care_loop_test.dart`
- Modify: `test/stability_closeout_test.dart`
- Modify: `lib/features/care/presentation/today_care_section.dart`
- Modify: `lib/features/care/presentation/care_history_page.dart`
- Inspect only unless a test exposes a state defect: `lib/features/care/providers/care_providers.dart`
- Inspect only unless a test exposes a state defect: `lib/features/home/home_page.dart`

**Interfaces consumed:** `todayCareTasksProvider`, `careHistoryTasksProvider`, `petsProvider`, `currentPetProvider`, `careTaskScopeProvider`, `careLoopProvider`, `latestCareCompletionProvider`, `CareTaskActionService.completeTask`, `CareTaskActionService.skipTask`.

**Produces:** a safe presentation join between active pets and care facts. Actionable tasks require a resolvable active pet; historical terminal facts remain visible with a neutral deleted/unavailable-pet label. Domain rows and foreign-key policy do not change.

- [ ] **Step 1: Write stale-relation failing tests**

  In `test/care_loop_test.dart`, inject a `CareTask` whose `petId` is absent from `petsProvider`, then assert:

  - Today Care builds without an exception;
  - the orphan task has no completion or skip affordance;
  - valid tasks still render and remain actionable;
  - Care History preserves the orphan terminal task as `已删除的宠物 · <任务名>` without exposing its internal ID.

  ```bash
  flutter test test/care_loop_test.dart --plain-name '失效宠物关系不会让今日照护或历史崩溃'
  ```

  Expected before implementation: **FAIL** at the unchecked `firstWhere` or forced async value.

- [ ] **Step 2: Lock the current/all-pet behavior with regression cases**

  Add explicit cases for no task, one current-pet task, several pets in all-pets mode, completed/skipped/overdue ordering, and returning to current-pet scope. Assert that no cat/dog task is projected onto bird, aquatic, reptile, or small-pet identities.

  ```bash
  flutter test test/care_loop_test.dart --plain-name '今日照护在当前与全部宠物范围内稳定投影'
  ```

  Expected: existing valid-scope assertions pass; the stale relation remains the red case.

- [ ] **Step 3: Replace unsafe list joins with one map**

  In `TodayCareSection.build`, keep the `AsyncValue<List<Pet>>` and build:

  ```dart
  final petsById = <String, Pet>{for (final pet in pets) pet.id: pet};
  ```

  Resolve the pet once before opening `_CareCompletionDialog`; if absent, do not open the dialog and show one concise failure message. Pass only resolved task/pet pairs to `_CareTaskList`. Remove `.value!` and unchecked `firstWhere` from the presentation path.

  In `CareHistoryPage`, let `_HistoryCard` accept `Pet?`. Use the actual pet name when present and `已删除的宠物` when absent. Keep `CareCompletion`, note, linked-record indicator, and timestamps visible; never delete or rewrite history to fix rendering.

- [ ] **Step 4: Preserve the domain transaction and failure behavior**

  Do not alter `CareTaskActionService`, repository writes, recurrence calculation, completion append-only behavior, or the submit locks. Add/retain tests proving:

  - one completion and at most one linked record;
  - duplicate completion is idempotent;
  - repeated task generates one next occurrence;
  - skip generates no completion or ordinary record;
  - a failed persisted action leaves the dialog available and produces no success feedback;
  - task state and care history survive database reopen.

  ```bash
  flutter test test/stability_closeout_test.dart --plain-name '填写完成备注后成功提交且页面保持可操作'
  flutter test test/d2_persistence_test.dart --plain-name '重复完成请求保持幂等且完成事实只追加一次'
  ```

  Expected: **PASS** after the presentation fix; no transaction code change.

- [ ] **Step 5: Run the complete care neighborhood**

  ```bash
  flutter test test/care_loop_test.dart
  flutter test test/stability_closeout_test.dart
  flutter test test/d2_persistence_test.dart
  git diff --check
  git diff -- lib/features/care/presentation/today_care_section.dart lib/features/care/presentation/care_history_page.dart test/care_loop_test.dart test/stability_closeout_test.dart
  ```

  Do not alter Home spacing unless a new regression test or iPhone runtime reproduces a duplicate spacer. Current source inspection shows one deliberate `SizedBox` between pet portrait and identity, so speculative visual churn is excluded.

- [ ] **Step 6: Commit only the care slice**

  ```bash
  git add lib/features/care/presentation/today_care_section.dart lib/features/care/presentation/care_history_page.dart test/care_loop_test.dart test/stability_closeout_test.dart
  git diff --cached --check
  git commit -m "fix: harden today care state resolution"
  ```

## Task 3: Phase 4.3 — Keep records, media, Calendar, and Pet Profile consistent

**Files:**

- Modify: `test/app_test.dart`
- Modify: `test/local_persistence_test.dart`
- Modify: `test/record_media_ui_test.dart`
- Modify: `test/record_media_persistence_test.dart`
- Modify: `lib/features/pets/pet_profile_page.dart`
- Inspect only unless a failing test proves a defect: `lib/features/records/add_record_page.dart`
- Inspect only unless a failing test proves a defect: `lib/features/records/providers/record_providers.dart`
- Inspect only unless a failing test proves a defect: `lib/features/records/services/record_media_service.dart`
- Inspect only unless a failing test proves a defect: `lib/features/calendar/calendar_page.dart`
- Inspect only unless a failing test proves a defect: `lib/features/home/home_page.dart`

**Interfaces consumed:** `recordListProvider`, `currentPetRecordsProvider`, `RecordListNotifier.create`, `RecordMediaService.createRecord`, `RecordMediaService.deleteRecord`, `recordMediaForRecordProvider`, `PetRecord.occurredAt`, `PetRecord.displayTypeLabel`.

**Produces:** an explicit empty-history state and regression evidence that every current-pet surface reads the same persisted record stream. It adds no record detail route, media field, or schema change.

- [ ] **Step 1: Write the failing Pet Profile empty-history test**

  In `test/app_test.dart`, override `currentPetRecordsProvider` with an empty list, open Pet Profile, and assert the presence of `Key('pet-profile-empty-history')`, a short explanation, and the existing Add Record action.

  ```bash
  flutter test test/app_test.dart --plain-name '宠物档案在没有记录时显示明确成长空状态'
  ```

  Expected before implementation: **FAIL**, because the current page renders a blank gap below “成长时间轴”.

- [ ] **Step 2: Add one end-to-end local record projection test**

  Using the existing test repositories/provider overrides, create a record through `RecordListNotifier.create` with a chosen past `occurredAt`, a custom type name, and one pet ID. Pump Home, Calendar, and Pet Profile in turn and assert the same title, preferred custom type label, and event date on all three surfaces. Switch current pet and assert the record disappears from that pet’s scope.

  ```bash
  flutter test test/app_test.dart --plain-name '一条已保存记录在首页日历和档案中保持同一宠物与时间'
  ```

  Expected: if any surface still uses a different projection, **FAIL**; otherwise this becomes a characterization guard.

- [ ] **Step 3: Strengthen persisted media and reopen cases**

  Extend existing tests, without changing their fixtures, to cover:

  - zero photos saves one record;
  - one and several photos preserve link order after database reopen;
  - nine photos succeed and ten are rejected before persistence;
  - picker cancel preserves title/content/previous selections;
  - database failure compensates only newly imported unreferenced files;
  - missing/corrupt bytes do not hide record text or time;
  - deleting a record keeps the existing soft-delete/reference-safe cleanup behavior.

  ```bash
  flutter test test/record_media_ui_test.dart
  flutter test test/record_media_persistence_test.dart
  ```

  Expected: all established D2/media invariants remain **PASS**. Stop instead of changing schema if a missing field appears necessary.

- [ ] **Step 4: Implement only the confirmed empty-history UI**

  In `lib/features/pets/pet_profile_page.dart`, branch below the “成长时间轴” heading:

  ```dart
  if (records.isEmpty)
    const AppCard(
      key: Key('pet-profile-empty-history'),
      child: AppEmptyState(
        title: '还没有成长记录',
        message: '记录一次日常，它会出现在这里。',
        icon: Icons.auto_stories_outlined,
      ),
    )
  else
    // keep the existing persisted record cards
  ```

  Reuse the existing Add Record action. Do not make Calendar cards appear tappable and do not invent a record-detail route.

- [ ] **Step 5: Run the full records neighborhood**

  ```bash
  flutter test test/app_test.dart
  flutter test test/record_media_ui_test.dart
  flutter test test/record_media_persistence_test.dart
  flutter test test/pet_media_persistence_test.dart
  flutter test test/local_persistence_test.dart
  git diff --check
  git diff -- lib/features/pets/pet_profile_page.dart test/app_test.dart test/local_persistence_test.dart test/record_media_ui_test.dart test/record_media_persistence_test.dart
  ```

- [ ] **Step 6: Commit the cross-surface record slice**

  ```bash
  git add lib/features/pets/pet_profile_page.dart test/app_test.dart test/local_persistence_test.dart test/record_media_ui_test.dart test/record_media_persistence_test.dart
  git diff --cached --check
  git commit -m "fix: keep local record surfaces consistent"
  ```

## Task 4: Phase 4.4 — Make Reminder actions safe and keep local settings/help truthful

**Files:**

- Modify: `test/reminders_page_test.dart`
- Modify: `test/weight_unit_settings_test.dart`
- Modify: `test/app_test.dart`
- Modify: `lib/features/reminders/reminders_page.dart`
- Inspect only unless a failing test proves a defect: `lib/features/reminders/providers/reminder_providers.dart`
- Inspect only unless a failing test proves a defect: `lib/features/reminders/services/reminder_scheduling_service.dart`
- Inspect only unless a failing test proves a defect: `lib/features/settings/settings_section.dart`
- Inspect only unless a failing test proves a defect: `lib/features/settings/help_feedback_page.dart`

**Interfaces consumed:** `currentPetRemindersProvider`, `reminderListProvider`, `careLoopProvider`, `ReminderSchedulingService`, `weightUnitPreferenceProvider`, `userPreferenceControllerProvider`, `AppBootstrapController.clearLocalData`.

**Produces:** truthful availability for reminder completion, persisted reminder lifecycle coverage, and verified informational-only settings/help states. It does not add OS notification, legal, contact, or feedback-delivery capability.

- [ ] **Step 1: Write the failing no-actionable-task reminder test**

  In `test/reminders_page_test.dart`, render an enabled reminder without a pending/overdue linked `CareTask`. Assert that:

  - `Key('complete-reminder-task-<id>')` is not an enabled button;
  - the card explains `暂无可完成的照护任务` through visible or semantic text;
  - More/Edit/Delete remain available;
  - tapping the disabled state produces no write and no false success feedback.

  ```bash
  flutter test test/reminders_page_test.dart --plain-name '没有可执行关联任务的提醒不会显示假完成操作'
  ```

  Expected before implementation: **FAIL**, because every incomplete reminder currently renders an enabled completion icon and reports failure only after a tap.

- [ ] **Step 2: Resolve linked tasks before building the card**

  In `RemindersPage.build`, derive the actionable linked task from `careLoopProvider` once per reminder. Pass `CareTask? actionableTask` or an explicit `canComplete` plus the task ID to `_ReminderCard`. Render:

  - completed task → the existing non-undo completed icon/tooltip;
  - pending/overdue linked task → enabled completion button;
  - no actionable linked task → a neutral disabled status with `暂无可完成的照护任务`.

  Change `_completeLinkedTask` to accept the already resolved task but still rely on `completeTaskPersisted(taskId:)` for terminal/idempotency enforcement. Never add a reminder completion boolean or re-enable undo.

- [ ] **Step 3: Cover the complete reminder lifecycle and sorting**

  Add or retain tests for create, edit same ID, pin, important, stable order, delete confirmation, pending task coordination, double-tap lock, failure-only error, and database reopen. Confirm the page continues to state `目前不会发送系统通知`.

  ```bash
  flutter test test/reminders_page_test.dart
  flutter test test/b1_interaction_test.dart --plain-name '提醒'
  flutter test test/d2_persistence_test.dart --plain-name '提醒'
  ```

  Expected: all pass; no notification permission, schedule claim, or direct repository sequence in the widget.

- [ ] **Step 4: Add settings and help truthfulness/restart characterizations**

  Strengthen existing tests to assert:

  - `按宠物自动`, `kg`, and `g` persist without converting historical records;
  - App reminders remain informational and unavailable;
  - privacy/about rows do not navigate to fabricated documents;
  - help text matches current tabs and local capability;
  - feedback validation remains local, requests no contact data, performs no transport call, and reports `未发送` rather than `已提交`;
  - clear-data cancel leaves all rows unchanged; confirmed clear enters empty state; partial media cleanup uses the existing explicit warning.

  ```bash
  flutter test test/weight_unit_settings_test.dart
  flutter test test/app_test.dart --plain-name '帮助与反馈支持校验、模拟提交和取消返回'
  flutter test test/local_persistence_test.dart --plain-name '清除数据后重新启动仍为空'
  ```

  These are characterization tests. If they reveal a contradiction requiring new legal text, transport, notification permission, or preference semantics, stop for Human review rather than broadening this task.

- [ ] **Step 5: Run and inspect the bounded diff**

  ```bash
  flutter test test/reminders_page_test.dart
  flutter test test/weight_unit_settings_test.dart
  flutter test test/app_test.dart
  flutter test test/local_persistence_test.dart
  git diff --check
  git diff -- lib/features/reminders/reminders_page.dart test/reminders_page_test.dart test/weight_unit_settings_test.dart test/app_test.dart
  ```

- [ ] **Step 6: Commit only the reminder/settings/help slice**

  ```bash
  git add lib/features/reminders/reminders_page.dart test/reminders_page_test.dart test/weight_unit_settings_test.dart test/app_test.dart
  git diff --cached --check
  git commit -m "fix: keep reminders and local settings truthful"
  ```

## Task 5: Phase 4.5 — Degrade safely for stale state, missing media, and lifecycle recovery

**Files:**

- Modify: `test/record_media_ui_test.dart`
- Modify: `test/pet_media_persistence_test.dart`
- Modify: `test/local_persistence_test.dart`
- Modify: `test/ai_feature_test.dart`
- Modify: `lib/features/records/widgets/record_media_strip.dart`
- Inspect only unless a failing test proves a defect: `lib/core/persistence/bootstrap/app_bootstrap_controller.dart`
- Inspect only unless a failing test proves a defect: `lib/core/persistence/database_reset_service.dart`
- Inspect only unless a failing test proves a defect: `lib/core/persistence/local_data_clear_service.dart`
- Inspect only unless a failing test proves a defect: `lib/features/pets/media/media_storage_service.dart`
- Inspect only unless a failing test proves a defect: `lib/features/pets/services/pet_media_service.dart`

**Interfaces consumed:** `AppBootstrapController.initialize/retry/preserveDiagnosticAndRebuild/clearLocalData`, `DatabaseResetService`, `LocalDataClearService`, `MediaStorageService.read`, `recordMediaBytesProvider`, `petAvatarBytesProvider`, Xiaowan page-lifetime draft state.

**Produces:** accurate semantics for missing/corrupt record media and a complete regression matrix for reopen/recovery. It does not add a repair daemon, telemetry payload, or destructive automatic recovery.

- [ ] **Step 1: Write the failing unavailable-media semantics test**

  In `test/record_media_ui_test.dart`, provide a stored media row whose bytes provider returns `null` and assert that the semantic label is `记录照片 1 无法读取`, not `查看记录照片 1`. Repeat with a bytes decode error. Assert record text/time remain visible and `tester.takeException()` is null.

  ```bash
  flutter test test/record_media_ui_test.dart --plain-name '缺失或损坏的记录照片使用不可用语义且不影响记录'
  ```

  Expected before implementation: **FAIL**, because the current outer `Semantics` always says `查看记录照片` even when `_MissingRecordMedia` is shown.

- [ ] **Step 2: Make media semantics follow the bytes state**

  In `RecordMediaStrip`, move state-specific semantics inside `bytes.when`:

  - readable bytes: `image: true`, label `记录照片 <n>`;
  - loading: label `正在读取记录照片 <n>`;
  - null/error/decode failure: label `记录照片 <n> 无法读取`.

  Keep the existing neutral visual and `BoxFit.cover`. Do not invent a fallback photo, delete metadata, or expose a local path.

- [ ] **Step 3: Strengthen the native lifecycle matrix**

  In the existing persistence tests, use temporary database and media directories to cover:

  - valid and stale current-pet selection across database reopen;
  - pet/preferences/reminder/care completion/record-plus-media restoration;
  - missing and corrupt media after reopen;
  - database open failure → recovery state without deletion;
  - retry without reset;
  - diagnostic rebuild only after the explicit test action;
  - clear local data → reopen remains empty;
  - example import → reopen keeps exact count; repeated import adds zero rows.

  ```bash
  flutter test test/local_persistence_test.dart
  flutter test test/pet_media_persistence_test.dart
  flutter test test/record_media_persistence_test.dart
  ```

  Expected: all pass without changing schema or silently re-importing samples.

- [ ] **Step 4: Prove Xiaowan drafts remain ephemeral**

  In `test/ai_feature_test.dart`, enter text, select several draft images, dispose/recreate the page, and assert the draft is absent. Also assert no `MediaAsset`, pet media, or record-media row was created and the production service call count remains zero.

  ```bash
  flutter test test/ai_feature_test.dart --plain-name '小万草稿在页面释放后不持久化且不产生媒体记录'
  ```

  Expected: the existing truthful boundary should pass; if not, fix only page-state lifecycle and do not add storage.

- [ ] **Step 5: Run the lifecycle neighborhood and inspect**

  ```bash
  flutter test test/record_media_ui_test.dart
  flutter test test/pet_media_persistence_test.dart
  flutter test test/record_media_persistence_test.dart
  flutter test test/local_persistence_test.dart
  flutter test test/ai_feature_test.dart
  git diff --check
  git diff -- lib/features/records/widgets/record_media_strip.dart test/record_media_ui_test.dart test/pet_media_persistence_test.dart test/local_persistence_test.dart test/ai_feature_test.dart
  ```

- [ ] **Step 6: Commit only the resilience slice**

  ```bash
  git add lib/features/records/widgets/record_media_strip.dart test/record_media_ui_test.dart test/pet_media_persistence_test.dart test/local_persistence_test.dart test/ai_feature_test.dart
  git diff --cached --check
  git commit -m "fix: handle stale local media and recovery states"
  ```

## Task 6: Phase 4.6 — Close responsive, accessibility, copy, and project-description drift

**Files:**

- Create: `test/release_hardening_test.dart`
- Modify: `README.md`
- Modify only if a failing regression requires it: feature-local widgets already touched in Tasks 1–5
- Do not modify: shared design tokens or unrelated feature pages solely for visual preference

**Interfaces consumed:** `AllPetsJournalApp`, `ResponsivePage`, existing status/feedback primitives, four-tab `AppShell`, Xiaowan disabled composer and draft attachments, current pet identity widgets, existing routes.

**Produces:** one release-level responsive/truthfulness regression suite and an accurate repository README. It does not create a release, legal document, Web durability claim, or capability.

- [ ] **Step 1: Add a failing documentation drift check**

  Run the current README audit first:

  ```bash
  if rg -n 'Chrome Web 为主|本地模拟数据|当前不包含.*AI' README.md; then exit 1; fi
  ```

  Expected before implementation: **FAIL** because README still describes the earlier Web/mock prototype.

- [ ] **Step 2: Write the responsive release test before any UI correction**

  Create `test/release_hardening_test.dart` with a shared pump helper and explicit cases at 320×844, 390×844, and 430×932. At minimum cover:

  - default ready startup/Home and four-tab navigation;
  - First Launch and Add Pet primary actions;
  - Today Care current/all scope and completion/skip dialogs;
  - Add Record with keyboard, time picker, custom type, and nine-photo strip;
  - Calendar empty and populated dates;
  - Pet Profile empty history;
  - Reminder create/edit/more/delete sheets;
  - Settings clear confirmation and Help/Feedback keyboard;
  - Xiaowan keyboard dismissal, 0–9 draft images, suggestions, and disabled send.

  For each case, call `tester.takeException()` after `pumpAndSettle()` and fail on any `RenderFlex` overflow. Add one 200% text-scale case for the longest pet/reminder/custom-type labels.

  ```bash
  flutter test test/release_hardening_test.dart
  ```

  Expected before implementation: any real narrow-layout/accessibility gap **FAILS**. If the suite passes, do not manufacture UI churn.

- [ ] **Step 3: Correct only failures proven by Step 2**

  Reuse `ResponsivePage`, scrolling, safe-area padding, and existing sheet/dialog primitives. Do not redesign screens. Keep icon-only action semantics meaningful and fixed composer/bottom action spacing reachable with the keyboard.

  The prior audit listed a possible duplicate Home hero spacer, but current source inspection shows only one explicit spacer between portrait and identity. Do not change Home unless a coordinate/overflow regression or iPhone 17 runtime evidence reproduces the issue.

- [ ] **Step 4: Update README to the current truthful boundary**

  Replace only stale sections so README states:

  - Flutter native local-first App, with Web build support but `WEB-P0` blocking a production Web persistence claim;
  - Riverpod, GoRouter, Drift schema v4, App-managed pet/record media;
  - persisted Pet/preferences/records/reminders/care facts;
  - Xiaowan is an unavailable local draft shell with zero provider/upload/reply capability;
  - current validation commands and current feature-first directory roles.

  Do not add deployment, App Store, Android certification, legal completion, backend, sync, or AI availability claims.

- [ ] **Step 5: Run focused string and scope audits**

  ```bash
  if rg -n '已同步|已上传|提醒已发送|反馈已提交|Powered by|Web 原型' lib; then exit 1; fi
  if rg -n 'api[_-]?key|access[_-]?token|refresh[_-]?token|client_secret|BEGIN PRIVATE KEY|sk-[A-Za-z0-9]' lib README.md; then exit 1; fi
  if rg -n 'Chrome Web 为主|本地模拟数据|当前不包含.*AI' README.md; then exit 1; fi
  git diff -- pubspec.yaml pubspec.lock lib/core/persistence/app_database.dart lib/core/persistence/app_database.g.dart
  ```

  Expected: no prohibited user-facing success claim or credential; no dependency/schema/generated-file diff. Review any match contextually before changing text—technical transparency such as “不会上传” and internal `Ai*` names are allowed.

- [ ] **Step 6: Run the release-regression neighborhood**

  ```bash
  flutter test test/release_hardening_test.dart
  flutter test test/app_test.dart
  flutter test test/d1b_implementation_test.dart
  flutter test test/next_phase_truthfulness_test.dart
  git diff --check
  git diff --stat
  git diff --name-status
  ```

  Classify every changed file. Unknown files must equal zero before staging.

- [ ] **Step 7: Commit only the release-regression and truthful-copy slice**

  Stage the exact files actually changed by the proven responsive corrections, plus:

  ```bash
  git add README.md test/release_hardening_test.dart
  git diff --cached --check
  git diff --cached --name-status
  git commit -m "chore: complete app release hardening regression"
  ```

  If Step 2 required feature-local UI fixes, add those paths explicitly—never use `git add -A`.

## Task 7: Final gate — Full automated verification and Human native acceptance

**Files:** none by default. This is a verification gate, not an implementation commit.

**Interfaces consumed:** the completed App, all automated tests, Flutter Web compiler, iOS Simulator compiler, device discovery, and the approved Human acceptance matrix.

**Produces:** release-hardening evidence. It does not produce a commit or claim Web persistence durability.

- [ ] **Step 1: Re-read the complete diff and invariant-sensitive files**

  ```bash
  git status --short --untracked-files=all
  git diff main...HEAD --stat
  git diff main...HEAD --name-status
  git diff main...HEAD --check
  git diff main...HEAD -- pubspec.yaml pubspec.lock lib/core/persistence/app_database.dart lib/core/persistence/app_database.g.dart
  ```

  Expected: no dependency/schema diff, no protected file in a commit, no unknown file, and no whitespace error.

- [ ] **Step 2: Run the full required suite from the repository root**

  ```bash
  dart analyze
  flutter analyze
  flutter test
  flutter build web
  flutter build ios --simulator
  git diff --check
  flutter devices
  ```

  Expected: both analyzers report no issues; every test passes; Web and iOS Simulator builds succeed; diff check passes. `flutter build web` proves buildability only. Do not run or relabel the blocked `sharedIndexedDb transaction → immediate reload` scenario as passed.

- [ ] **Step 3: If iPhone 17 Simulator is available, run the 18-flow Human matrix**

  Use a clean install where stated and record the first Flutter exception plus first project stack frame if any flow fails:

  1. Fresh install → empty First Launch, no invented pet/sample.
  2. Returning launch with valid current pet → direct Home, no mandatory splash tap.
  3. Add first pet without a photo → one saved pet, correct Home.
  4. Add another pet with a real selected photo → managed photo survives terminate/relaunch.
  5. Enter Add Pet, edit fields/picker, then cancel/back → no pet or orphan media.
  6. Switch among multiple pets, visit Home/Calendar/Reminders/Profile, terminate/relaunch → same current pet everywhere.
  7. Edit current pet fields/photo → same ID/count; replacement/removal remains reference-safe.
  8. Delete a non-final current pet, then the final pet in a separate run → deterministic repair, preserved history, then empty state.
  9. Complete Today Care with a note and rapid repeated tap → one append-only completion/linked record/next occurrence, no undo.
  10. Skip Today Care with a reason → terminal skip/history, no completion or fake record.
  11. Add a past-time custom record with zero photos → appears on Home/Calendar/Profile after relaunch.
  12. Add one then several photos, cancel a picker, reach nine, attempt ten → order retained, ten blocked, draft text retained.
  13. Navigate Calendar month/day with populated and empty dates → correct current-pet `occurredAt`/reminder grouping.
  14. Open Pet Profile with no history, populated history, then missing/corrupt media → explicit states and readable text, no crash.
  15. Create/edit/pin/important/delete a reminder and relaunch → same ID/order/state; no OS-notification claim.
  16. Change weight preference, use Help/Feedback, cancel then confirm Clear Local Data, relaunch → truthful local outcomes and persistent empty state.
  17. Use Xiaowan suggestion, keyboard dismissal, add/replace/remove images, text+image, leave/reopen → draft only, no upload/provider/reply/persistence.
  18. Repeat primary navigation at 320, 390-class, and 430-class widths where available → no overflow, hidden action, safe-area collision, or stuck keyboard.

- [ ] **Step 4: Self-review every spec section**

  Check First Run, Pet Creation/Edit, Multi-Pet, Home, Today Care, Records/Media, Calendar, Profile, Reminders, Settings/Help, Xiaowan, Navigation, Lifecycle, Media Failure, Responsive, Truthfulness, and acceptance priority. Confirm:

  - no open P0;
  - both confirmed P1 items are closed;
  - Pet Profile empty history, all-pets render purity, and README drift are closed;
  - Home spacing remains unchanged unless reproduced and fixed with evidence;
  - no `WEB-P0` workaround or placeholder;
  - no fake success/capability, schema/dependency change, local absolute path, or scope leakage.

- [ ] **Step 5: Stop on failure; do not repair inside the final gate**

  If any command or Human flow fails, record exact reproduction, command, first error, and first project frame. Reopen only the owning task as a new bounded change. Do not weaken tests, bypass domain services, or create a “final fixes” grab-bag commit.

## Planned commit sequence

1. `fix: restore returning user startup state`
2. `fix: harden today care state resolution`
3. `fix: keep local record surfaces consistent`
4. `fix: keep reminders and local settings truthful`
5. `fix: handle stale local media and recovery states`
6. `chore: complete app release hardening regression`

The final gate creates no commit unless Human separately authorizes a bounded follow-up after a failed acceptance item.

## P2 disposition

Included because the corresponding implementation slice is directly touched:

- All-pets selection mutation during `build` → Task 1.
- Pet Profile explicit empty-history state → Task 3.
- README prototype wording drift → Task 6.

Deferred unless reproduced by a failing test or iPhone 17 evidence:

- Home duplicate horizontal spacer. Current source inspection shows one intentional spacer, so no speculative UI change is planned.

## Expected implementation result

After Task 7 passes, the Native App has deterministic first/returning launch behavior, one coherent persisted current-pet scope, safe Today Care joins, append-only care evidence, consistent local records/media across surfaces, truthful reminders/settings/help/Xiaowan behavior, explicit damaged-state degradation, and verified iPhone-class responsiveness. Web remains buildable, while production immediate-reload persistence remains explicitly blocked by `WEB-P0`.
