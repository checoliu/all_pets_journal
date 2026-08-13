# D2 本地持久化契约

| 文档字段 | 值 |
| --- | --- |
| 状态 | D2.1 设计 Gate，尚未实施 |
| 范围 | `PetRecord`、`Reminder`、`CareTask`、`CareCompletion` |
| 当前 Schema | v1 |
| 目标 Schema | v2 |

## 1. 目的与优先级

本文件定义 Flutter App D2 本地 SQLite / Drift 实现必须遵守的领域、Schema、事务、迁移和验收边界。它把当前 UI 演示模型收敛为可持久化契约，不表示表、Repository 或迁移已经存在。

适用优先级：当前 D2 任务要求 → `APP_ONTOLOGY.md` → 本文件 → `CARE_LOOP_SPEC.md` → 面向未来云端的 `DATA_MODEL.md`。后两份文档包含更宽的长期模型；本地 Schema v2 只实现本文明确列出的内容。

D2 只覆盖四个实体，不包括图片附件、提醒发生项、Household、账号、云同步元数据、Guide、HealthEvent 或 Backend 身份。

## 2. 总体不变量

1. `PetRecord` 是已经发生的事实，`Reminder` 是计划规则，`CareTask` 是一次可执行实例，`CareCompletion` 是完成事实；四者不得互相冒充。
2. 四个实体都必须显式属于且只属于一只 `Pet`；创建或主动变更时该 Pet 必须未删除，Pet 后续软删除时历史外键继续保留。
3. 任务完成、可选关联记录、任务终态和下一任务必须由一个数据库事务完成。
4. UI 提交锁只能改善体验；主键、唯一约束、外键和事务才是最终一致性保护。
5. D2 不将中文 UI 文案保存为 enum 值。数据库保存稳定 snake_case code，中文由 Dart extension / presentation mapper 提供。
6. 用户输入的未知时间保持 `null`；不得用当前时间补造未知事实。
7. 当前 App 是设备本地单人模式；执行人身份为稳定的 `localActorId`，UI 将其显示为“我”，不把展示文案、Backend User ID 或账号 ID 当作本地身份。

## 3. 实体 Ontology

### 3.1 `PetRecord`

| 维度 | 契约 |
| --- | --- |
| Identity | `recordId`，稳定 `TEXT` 主键 |
| Ownership | 通过 `petId` 属于且只属于一只 `Pet` |
| Meaning | 某只宠物在 `occurredAt` 已经发生的一条事实记录 |
| Lifecycle | 创建 → 可编辑 → 软删除；D2 不做修订历史 |
| Persistence target | Native 为 `PERSISTED`；Web build 可用，但 reload durability 受 WEB-P0 阻断 |
| Mutation authority | `PetRecordRepository`；照护生成记录只能由照护事务服务写入 |
| Capability after D2 | 本地记录为 `REAL`；云同步与图片仍为 `NOT_IMPLEMENTED` |

必填字段：`id`、`petId`、`recordType`、`title`、`occurredAt`、`createdAt`、`updatedAt`。

可选字段：`content`、`customTypeName`、`valueLabel`、`weightValue`、`weightUnit`、`deletedAt`。

语义约束：

- `occurredAt` 是事实发生时间，`createdAt` 是录入时间，二者不能互换；事后补记允许 `occurredAt < createdAt`。
- 新建时 `occurredAt` 不得晚于提交时刻；数据库不使用依赖当前时间的 `CHECK`，由 Repository / Service 校验并测试。
- `title` 去除首尾空格后必填；目标最大长度 100。
- `customTypeName` 仅在 `recordType = custom` 时存在，去除首尾空格后长度 1–20。
- `recordType = weight` 时，`weightValue > 0` 且 `weightUnit` 为 `kg` 或 `g`；其他类型不写重量列。
- `valueLabel` 保存当前 App 已使用、尚无独立结构列的简短观察值（例如水温或水质摘要），去除首尾空格后最大 100 字符；它不是 enum，也不能作为重量计算的事实源。重量展示优先从 `weightValue + weightUnit` 派生。
- 当前 Dart enum 和添加记录选项仍暴露 `photo`，但演示种子中没有 `PetRecordType.photo` 记录实例。D2 实现需将它从 v2 持久化 mapper 和可保存选项中移除；这只是现有 Demo 到未来图片阶段的映射事项，不构成 v1 → v2 数据迁移，也不能据此保留不可完成的 database code。

### 3.2 `Reminder`

| 维度 | 契约 |
| --- | --- |
| Identity | `reminderId`，稳定 `TEXT` 主键 |
| Ownership | 通过 `petId` 属于且只属于一只 `Pet` |
| Meaning | 独立存在的未来计划规则，不是一次执行事实 |
| Lifecycle | 创建 → 编辑 / 启停 → 软删除；规则修改不改写历史任务与完成 |
| Persistence target | Native 为 `PERSISTED`；Web 受 WEB-P0 边界约束 |
| Mutation authority | `ReminderRepository`；涉及既有任务取消或重建时进入应用事务服务 |
| Capability after D2 | App 内计划为 `REAL`；系统通知仍为 `NOT_IMPLEMENTED` |

必填字段：`id`、`petId`、`reminderType`、`title`、`scheduledAt`、`repeatKind`、`isEnabled`、`isPinned`、`isImportant`、`createdAt`、`updatedAt`。

可选字段：`repeatIntervalDays`、`repeatWeekdaysMask`、`repeatMonthDay`、`deletedAt`。

明确结论：

- Reminder 独立存在、必须绑定 Pet、可以重复、有 `scheduledAt`、结构化 repeat rule 和 enabled 状态。
- Reminder 本身没有 completion state。执行结果属于 `CareTask` / `CareCompletion`。
- 当前模型的 `isCompleted` / `completedAt` 是 D1 演示 UI 状态，不进入 v2 Reminder 表；D2 实现时提醒勾选必须解析为对应 CareTask 的完成动作，不能继续把规则本身当作完成证据。
- 单次 Reminder 对应的任务处理后停用；重复 Reminder 在任务完成或跳过事务中推进下一 `scheduledAt`。
- 创建一个启用的 Reminder 时，必须在同一个事务中创建其首个 CareTask；不能出现规则已保存但没有可执行任务。
- 编辑计划时间或重复规则时，保留历史 Task / Completion，取消尚未解决的旧 Task，并在同一事务中生成唯一替代 Task；停用或软删除时取消未来 pending Task。
- `isPinned` 与 `isImportant` 只影响 App 内排序和展示，不代表 OS 通知优先级。
- v2 不包含通知 ID、权限或系统调度状态，也不得显示为已安排系统通知。

### 3.3 `CareTask`

| 维度 | 契约 |
| --- | --- |
| Identity | `taskId`，稳定 `TEXT` 主键 |
| Ownership | 通过 `petId` 属于且只属于一只 `Pet` |
| Meaning | 某一计划时间需要执行的一次照护任务 |
| Lifecycle | `pending` → `completed` / `skipped` / `cancelled`；终态不可直接恢复 |
| Persistence target | Native 为 `PERSISTED`；Web 受 WEB-P0 边界约束 |
| Mutation authority | 普通查询由 `CareTaskRepository`；完成、跳过与取消必须走照护事务服务 |
| Capability after D2 | 本地今日照护与历史为 `REAL` |

必填字段：`id`、`petId`、`taskType`、`title`、`scheduledAt`、`status`、`priority`、`repeatKind`、`createdAt`、`updatedAt`。

可选字段：`dueAt`、`repeatIntervalDays`、`repeatWeekdaysMask`、`repeatMonthDay`、`sourceReminderId`、`generatedRecordType`、`skipReason`、`resolvedByLocalActorId`、`resolvedAt`。

规则：

- `scheduledAt` 是计划锚点，`dueAt` 是可选到期边界；二者不等价。
- `pending AND dueAt < now` 在应用层投影为 `overdue`。v2 不持久化 `overdue`，避免时间变化却需要数据库写入。
- 来自 Reminder 的每个 `(sourceReminderId, scheduledAt)` 最多一个 Task。
- 重复任务必须来自一个 Reminder；手动任务在 v2 为单次。重复规则在 Task 上保存生成时快照，下一次仍以当前启用的 Reminder 规则计算。
- `generatedRecordType` 为空时完成不创建记录；非空时必须在完成事务中创建一条关联 `PetRecord`。
- `completed` 必须存在匹配的 `CareCompletion`；不能只改 Task status。
- `skipped` 必须有 `skipReason`、`resolvedByLocalActorId` 和 `resolvedAt`，且不创建 `CareCompletion` 或虚假 `PetRecord`。

### 3.4 `CareCompletion`

| 维度 | 契约 |
| --- | --- |
| Identity | `completionId`，稳定 `TEXT` 主键 |
| Ownership | 通过 `(taskId, petId)` 同时绑定一条 Task 和同一只 Pet |
| Meaning | 一条仍可完成的 CareTask 被实际完成的一次不可静默覆盖事实 |
| Lifecycle | 只追加；D2 不提供编辑、删除、撤销或修订链 |
| Persistence target | Native 为 `PERSISTED`；Web 受 WEB-P0 边界约束 |
| Mutation authority | 只有 `CareTaskActionService.completeCareTask()` 可以创建 |
| Capability after D2 | 本地完成证据为 `REAL`；多人 Caregiver 仍未实现 |

必填字段：`id`、`taskId`、`petId`、`completedByLocalActorId`、`completedAt`、`idempotencyKey`、`createdAt`。

可选字段：`note`、`linkedRecordId`、`overrideReason`。

明确结论：

- 每条 CareCompletion 一定引用一条 CareTask 和同一只 Pet。
- 每条 CareTask 在 D2 最多一条 CareCompletion，即 `CareTask 1 → 0..1 CareCompletion`。
- 同一 Task 已完成后，即使快速重复点击或使用另一 idempotency key，也不能创建第二条 Completion 或 Record。
- 重复操作警告的“强制继续”只允许完成另一条仍为 pending 的 Task；不能绕过同一 Task 唯一约束。存在警告时 `overrideReason` 必填。
- 每条 Completion 可引用 0 或 1 条 PetRecord；一条 PetRecord 最多被 1 条 Completion 引用。当前产品没有多个 Completion 共享同一 Record 的真实用例，D2 不为该未来可能性放宽历史事实关系。
- 自动生成 Record 的 ID 稳定地从 `completionId` 派生；非空 `linkedRecordId` 在数据库中唯一。
- `completedByLocalActorId` 保存 `localActorId`，不保存中文“我”；UI 负责映射显示。未来 Caregiver / Backend User 映射属于后续显式迁移，不能重新解释这个本地 ID。
- 更正链和多版本 Completion 属于后续协作 / 审计阶段，不进入 Schema v2。

## 4. 稳定 enum code

所有 code 均以显式 mapper 编解码；禁止依赖 `enum.name` 或中文 label 作为长期存储协议。未知 code 读取时进入安全诊断，不静默映射成医疗语义。

### 4.1 `PetRecordType`

`daily_note`、`feeding`、`drinking`、`elimination`、`weight`、`health`、`vaccine`、`deworming`、`medication`、`walk`、`cage_cleaning`、`molt`、`water_temperature`、`water_change`、`water_quality`、`aquarium_cleaning`、`temperature`、`humidity`、`shed`、`lighting_check`、`activity`、`custom`。

`photo` 明确不属于 v2 persisted code。未来图片阶段必须先更新 Ontology、定义 Attachment capability 和 migration，再决定是否重新加入该类型；不能创建 `recordType = photo` 却没有任何可持久化图片的记录。

### 4.2 `ReminderType`

`vaccine`、`deworming`、`checkup`、`bathing`、`medication`、`nail_trim`、`water_change`、`enclosure_cleaning`、`feeding`、`drinking`、`walk`、`water_quality`、`lighting_check`、`custom`。

这些 code 覆盖产品规定类型和当前演示数据；不包含医疗周期默认值。

### 4.3 `CareTaskType`

`feeding`、`drinking`、`elimination_observation`、`deworming`、`medication`、`walk`、`weight`、`cage_cleaning`、`health_observation`、`water_temperature`、`water_quality`、`water_change`、`temperature`、`humidity`、`lighting_check`、`activity_observation`、`custom`。

### 4.4 状态、优先级与重复规则

- Task persisted status：`pending`、`completed`、`skipped`、`cancelled`。
- UI derived status：`overdue`，不入库。
- Priority：`low`、`normal`、`high`。
- Repeat kind：`once`、`daily`、`every_n_days`、`weekly`、`monthly`。
- Weight unit：`kg`、`g`。

## 5. 最小重复规则

D2 实现单次、每日、每 N 天、每周指定星期，以及 MVP 已承诺的每月指定日期。前四种复用当前 `CareScheduleService` 语义；月度规则在 D2 实现时补充为纯计算能力，不引入通用 RRULE 引擎。

| repeat_kind | interval_days | weekdays_mask | month_day | 约束 |
| --- | --- | --- | --- | --- |
| `once` | `NULL` | `NULL` | `NULL` | 不生成下一任务 |
| `daily` | `NULL` | `NULL` | `NULL` | 按本地日历日推进 |
| `every_n_days` | 1 以上整数 | `NULL` | `NULL` | 从规则锚点推进，不从延迟完成时间无限漂移 |
| `weekly` | `NULL` | 1–127 bit mask | `NULL` | bit 0–6 对应周一到周日，至少选择一天 |
| `monthly` | `NULL` | `NULL` | 1–31 | 短月份取月末，下月仍使用原锚点日 |

`scheduleLabel` 从上述字段派生，不入库。当前 MVP 文档还要求月度提醒，因此 v2 增加 `monthly`，以 `repeatMonthDay`（1–31）保存用户选择的锚点日；短月份取该月最后一天，但下月仍按原锚点计算，不从截短日期继续漂移。工作日、RRULE、结束条件、时区 ID 与复杂例外日期不属于 v2。

所有重复规则都按设备的 **本地日历和墙上时钟** 计算，而不是对 UTC 时间统一加固定 `Duration`：

1. 将已保存的 UTC `scheduledAt` 转成设备本地时间；
2. 保留本地时、分、秒，以本地年 / 月 / 日执行 daily、every-N-days、weekly 或 monthly 日历运算；
3. weekly 使用 Dart / ISO 8601 weekday：周一为 1、周日为 7；数据库 mask 的 bit 0–6 分别对应 1–7；
4. monthly 始终保留用户最初选择的 1–31 anchor。短月将当次日期 clamp 到月末，但下一月继续使用原 anchor，例如 1 月 31 日 → 2 月 28/29 日 → 3 月 31 日；
5. 用 `DateTime(year, month, day, hour, minute, second)` 构造下一本地墙钟时间，再 `toUtc()` 持久化。

D2 不引入时区数据库。若本地墙钟时间因 DST 不存在，接受 Dart `DateTime` 本地构造器归一到相邻时区后的结果；若同一墙钟时间存在两次，接受该构造器选择的 occurrence，不自行改选 earlier / later。实现必须测试“输出等于 Dart 构造结果”，不得另写固定偏移或硬编码 `Asia/Shanghai`。敏感提醒的时区变更确认属于后续能力。

## 6. CareTask 状态机

```mermaid
stateDiagram-v2
    [*] --> pending
    pending --> completed: completeCareTask transaction
    pending --> skipped: skipCareTask transaction
    pending --> cancelled: reminder/pet/manual cancellation
    completed --> [*]
    skipped --> [*]
    cancelled --> [*]
```

`overdue` 是 `pending` 的时间派生视图，因此仍可进入 completed、skipped 或 cancelled。D2 不支持终态直接恢复；更正需要未来显式审计契约。

## 7. `completeCareTask` 原子事务

唯一合法写边界为 `CareTaskActionService.completeCareTask(command)`，底层使用同一个 `AppDatabase.transaction`：

1. 按 `idempotencyKey` 查询既有 Completion；相同 key 重放返回原结果。
2. 读取 Task 与 Pet，确认 Pet 未软删除、Task persisted status 为 `pending`。
3. 检查 `taskId` 是否已有 Completion；若有则返回 already resolved，不再写入。
4. 执行产品级重复窗口检查；若用户选择 override，校验 `overrideReason` 非空。该 override 不能绕过同 Task 唯一性。
5. 生成稳定的 `completionId`；如配置了 `generatedRecordType`，同时生成稳定 `recordId` 并插入 PetRecord。
6. 插入 CareCompletion，写入可选 `linkedRecordId`。
7. 以 `WHERE id = taskId AND status = pending` 条件更新 Task 为 `completed`，写入 `resolvedAt` / `resolvedByLocalActorId`。
8. 若来源 Reminder 仍启用且规则重复，按规则锚点计算下一计划时间，以唯一 `(sourceReminderId, scheduledAt)` 插入下一 Task，并推进 Reminder `scheduledAt`；单次 Reminder 停用。
9. COMMIT 后一次性发布 Provider 状态和成功反馈。

步骤 2–8 必须全部原子。任何 required linked record、Completion、Task 状态、下一 Task 或 Reminder 推进失败都回滚，不允许“Completion 成功但 Record 失败”或“Task completed 但 Completion 不存在”。

`skipCareTask` 同样在单事务中条件更新当前 Task、保存跳过原因 / actor / 时间，并幂等生成下一 Task；它不创建 Completion 或普通记录。

## 8. 幂等与并发

- `care_completions.task_id` 唯一：数据库保证同一 Task 最多一个 Completion。
- `care_completions.idempotency_key` 唯一：同一次提交重试返回同一结果。
- `care_tasks(source_reminder_id, scheduled_at)` 唯一：同一规则同一计划时间最多一个任务；SQLite 允许多行 `NULL` source，单次手动任务不受误伤。
- `care_completions.linked_record_id` nullable unique：SQLite 允许多行 `NULL`，但同一非空 Record ID 只能属于一个 Completion。
- Completion 自动生成 Record 使用由 `completionId` 派生的稳定 ID，Record PK 防止重复。
- Task 状态更新使用条件写；受影响行数不是 1 时事务按 already resolved / conflict 处理。
- UI 双击锁继续保留，但不被视为数据库一致性措施。

## 9. 关系与删除语义

### 9.1 Cardinality

- `Pet 1 → N PetRecord`
- `Pet 1 → N Reminder`
- `Pet 1 → N CareTask`
- `Pet 1 → N CareCompletion`
- `Reminder 1 → N CareTask`
- `CareTask 1 → 0..1 CareCompletion`
- `CareCompletion 1 → 0..1 PetRecord`
- `PetRecord 1 ← 0..1 CareCompletion`

### 9.2 Foreign-key policy

所有新增关系使用 `ON DELETE RESTRICT`，不使用级联物理删除。现有 `user_preferences.current_pet_id → pets.id` 的 `SET NULL` 保持不变。Pet、Record、Reminder 在 D2 使用软删除；Task 使用 cancelled 终态；Completion 保留为完成证据。

同宠物一致性由复合外键保护：

- `(care_tasks.source_reminder_id, care_tasks.pet_id)` → `(reminders.id, reminders.pet_id)`；
- `(care_completions.task_id, care_completions.pet_id)` → `(care_tasks.id, care_tasks.pet_id)`；
- `(care_completions.linked_record_id, care_completions.pet_id)` → `(pet_records.id, pet_records.pet_id)`。

对应父表需要明确的复合唯一索引。`linkedRecordId = NULL` 时复合外键不生效。

该设计可由当前 Drift 2.34.x / SQLite 表达：父表通过 `Table.uniqueKeys`（或等价 table-level UNIQUE）声明 `(id, pet_id)`，复合外键通过 table `customConstraints` 声明，普通单列 FK 继续使用 Drift references。实现阶段必须用生成 Schema 和真实 SQLite migration test 验证，而不是只依赖 Dart 类型检查；当前 `beforeOpen` 已启用 `PRAGMA foreign_keys = ON`。

### 9.3 删除 Pet

删除宠物必须由一个 lifecycle transaction 执行，而不是依赖 cascade：

1. 设置 `pets.deleted_at`；
2. 软删除并停用该 Pet 的 Reminder；
3. 将该 Pet 尚未解决的 Task 标记为 `cancelled`，记录操作时间和本地 actor；
4. 保留 PetRecord、已解决 Task 和 CareCompletion，不额外软删除已有 Record；所有正常查询通过活动 Pet 作用域排除该已删除 Pet 的关联历史；
5. 修复 `currentPetId` 到另一只活动 Pet 或 `NULL`。

上述步骤必须在同一个 Pet lifecycle transaction 中提交。这样既停止未来照护，又为误删恢复和未来合规删除策略保留历史。D2 不实施物理 purge；仅内部诊断 Repository 可以显式 `includeDeleted` 查询历史，普通 UI Repository 不公开该开关，D2 不建设复杂归档浏览器。

### 9.4 删除 Record

用户删除 Record 只设置 `deletedAt`，日历和时间线立即隐藏。若 Completion 引用了该行，关系仍保留，历史可显示“关联记录已删除”；物理删除受 `RESTRICT` 阻止，不能破坏 Completion 事实。

删除 Reminder 只软删除规则、停用并取消其未来 pending Task；历史 Task / Completion 不删除。D2 不提供 CareCompletion 删除。

## 10. Date / Time 语义

| 字段 | 含义 |
| --- | --- |
| `occurredAt` | 事实实际发生时间，由用户选择或明确默认后确认 |
| `scheduledAt` | Reminder 下一计划时间 / Task 计划锚点 |
| `dueAt` | Task 可选到期边界，空值表示没有独立截止边界 |
| `completedAt` | 实际完成时间 |
| `createdAt` | 当前行首次写入时间 |
| `updatedAt` | 当前可变行最近修改时间 |
| `resolvedAt` | Task 完成、跳过或取消的处理时间 |
| `deletedAt` | 软删除时间 |

实现保持现有项目边界：领域和 UI 使用设备本地 `DateTime`；Mapper 写入前调用 `toUtc()`，Drift `DateTimeColumn` 使用 SQLite 默认 UTC Unix seconds（INTEGER），读取后调用 `toLocal()`。不硬编码 `Asia/Shanghai`，不保存格式化中文时间字符串。

Reminder / CareTask 重复计算继续使用设备本地日历日。D2 是本机模式，不承诺跨设备时区同步；IANA timezone 与服务端 UTC 同步属于后续云端阶段。

当前 Drift `DateTimeColumn` 默认以 **Unix seconds** 存储，精度为秒。v2 沿用该现有精度，`scheduledAt` 的 recurrence occurrence identity 也归一到秒；创建命令和稳定 ID / unique key 在写入前必须使用同一个秒精度值，避免同一瞬间因内存微秒差异绕过 `(sourceReminderId, scheduledAt)`。D2 不引入毫秒列。

## 11. 本地执行人契约

`localActorId` 是 D2 单机执行人的最小稳定身份：

- **来源**：现有 persistence 没有 installation ID、device actor ID 或可复用账号身份，因此由未来 `LocalActorIdentityService` 在第一次需要记录照护执行人时生成 UUID v4；实现应使用安全随机源，不把现有带前缀业务 ID 当成 UUID。它不使用昵称“我”，也不伪造 `userId` / `accountId`。
- **保存位置**：复用现有 `app_metadata` 表，固定 key 为 `local_actor_id`，value 为 UUID 文本；不为 D2 新增账号或 actor 表。
- **生命周期**：同一份本地数据库内跨 App 重启稳定。普通 Pet / Record CRUD 不改变它。
- **清除语义**：用户确认“清除本地数据”时，在同一 reset transaction 中删除 `local_actor_id` metadata；下一次需要执行人时生成新的 UUID。数据库整体重建也允许生成新 ID。
- **生成所有权**：只有 `LocalActorIdentityService.getOrCreate()` 能生成和保存；照护事务服务只读取其结果，不允许页面或 Repository 各自造 ID。
- **云端边界**：它不是 Backend User ID、Caregiver ID 或跨设备身份。未来 Auth / Household 接入必须新增明确 mapping / migration，把既有本地事实归入用户确认的账号作用域；不能直接把 `localActorId` 当成服务端主键。

Task 的 `resolved_by_local_actor_id` 与 Completion 的 `completed_by_local_actor_id` 都引用同一个语义值；本地 v2 不对 metadata value 建 SQLite 外键，因为 metadata 是 key-value 配置而非实体父表，但 Service 必须保证写入非空有效 UUID。

## 12. Schema v2 计划

### 12.1 现有 `pets`

真实 v1 `Pets` Drift table 已有 nullable `DateTimeColumn deletedAt`，生成列名为 `deleted_at`，并已有 `(owner_id, deleted_at)` 索引；D2 继续复用该正式 soft-delete capability，不新增、不回填 Pet 列。现有行的 `deleted_at = NULL`，保持活动状态。

### 12.2 `pet_records`

| Column | SQLite / Drift type | Null | Key / default / constraint |
| --- | --- | --- | --- |
| `id` | TEXT | NO | PK |
| `pet_id` | TEXT | NO | FK `pets.id` RESTRICT |
| `record_type` | TEXT | NO | allowed code CHECK |
| `title` | TEXT | NO | trim non-empty, length ≤ 100 |
| `content` | TEXT | YES | blank normalized to NULL |
| `custom_type_name` | TEXT | YES | iff custom；trim length 1–20 |
| `value_label` | TEXT | YES | 简短观察值，trim length ≤ 100 |
| `weight_value` | REAL | YES | iff weight；value > 0 |
| `weight_unit` | TEXT | YES | iff weight；`kg` / `g` |
| `occurred_at` | DATETIME / INTEGER | NO | UTC instant |
| `created_at` | DATETIME / INTEGER | NO | UTC instant |
| `updated_at` | DATETIME / INTEGER | NO | UTC instant |
| `deleted_at` | DATETIME / INTEGER | YES | soft delete |

Indexes：

- unique `(id, pet_id)`，供复合 FK；
- `(pet_id, deleted_at, occurred_at DESC, id DESC)`，服务时间线和日期范围；
- `(pet_id, record_type, deleted_at, occurred_at DESC)`，服务最近体重和类型历史。

### 12.3 `reminders`

| Column | SQLite / Drift type | Null | Key / default / constraint |
| --- | --- | --- | --- |
| `id` | TEXT | NO | PK |
| `pet_id` | TEXT | NO | FK `pets.id` RESTRICT |
| `reminder_type` | TEXT | NO | allowed code CHECK |
| `title` | TEXT | NO | trim non-empty, length ≤ 60 |
| `scheduled_at` | DATETIME / INTEGER | NO | 下一计划时间 |
| `repeat_kind` | TEXT | NO | default `once`；allowed code CHECK |
| `repeat_interval_days` | INTEGER | YES | only every_n_days；≥ 1 |
| `repeat_weekdays_mask` | INTEGER | YES | only weekly；1–127 |
| `repeat_month_day` | INTEGER | YES | only monthly；1–31 |
| `is_enabled` | INTEGER / BOOL | NO | default true |
| `is_pinned` | INTEGER / BOOL | NO | default false |
| `is_important` | INTEGER / BOOL | NO | default false |
| `created_at` | DATETIME / INTEGER | NO | UTC instant |
| `updated_at` | DATETIME / INTEGER | NO | UTC instant |
| `deleted_at` | DATETIME / INTEGER | YES | soft delete |

Indexes：

- unique `(id, pet_id)`，供复合 FK；
- `(pet_id, deleted_at, is_enabled, is_pinned DESC, is_important DESC, scheduled_at)`，服务当前宠物计划与排序。

### 12.4 `care_tasks`

| Column | SQLite / Drift type | Null | Key / default / constraint |
| --- | --- | --- | --- |
| `id` | TEXT | NO | PK |
| `pet_id` | TEXT | NO | FK `pets.id` RESTRICT |
| `task_type` | TEXT | NO | allowed code CHECK |
| `title` | TEXT | NO | trim non-empty, length ≤ 100 |
| `scheduled_at` | DATETIME / INTEGER | NO | 计划锚点 |
| `due_at` | DATETIME / INTEGER | YES | 若存在则 ≥ scheduled_at |
| `repeat_kind` | TEXT | NO | default `once` |
| `repeat_interval_days` | INTEGER | YES | repeat CHECK |
| `repeat_weekdays_mask` | INTEGER | YES | repeat CHECK |
| `repeat_month_day` | INTEGER | YES | repeat CHECK；monthly 为 1–31 |
| `status` | TEXT | NO | default `pending`；四种 persisted status |
| `priority` | TEXT | NO | default `normal` |
| `source_reminder_id` | TEXT | YES | 与 pet_id 组成复合 FK |
| `generated_record_type` | TEXT | YES | allowed v2 PetRecordType code；不含 `photo` |
| `skip_reason` | TEXT | YES | skipped 时必填 |
| `resolved_by_local_actor_id` | TEXT | YES | 终态 `localActorId` |
| `resolved_at` | DATETIME / INTEGER | YES | 终态时间 |
| `created_at` | DATETIME / INTEGER | NO | UTC instant |
| `updated_at` | DATETIME / INTEGER | NO | UTC instant |

Indexes / constraints：

- unique `(id, pet_id)`，供复合 FK；
- unique `(source_reminder_id, scheduled_at)`，防重复生成；
- `(pet_id, status, scheduled_at)`，服务当前宠物今日任务；
- `(status, due_at)`，服务全部宠物待办与派生逾期；
- `(pet_id, status, resolved_at DESC)`，服务照护历史；
- 非 once repeat 必须有 `source_reminder_id`；
- pending 的 resolution 字段必须为空；completed / skipped / cancelled 必须有 `resolved_by_local_actor_id`、`resolved_at`；skipped 还必须有非空 `skip_reason`。
- `(source_reminder_id, scheduled_at)` 的 `source_reminder_id = NULL` 行不互相冲突，这是 SQLite nullable UNIQUE 的预期行为；多个合法 standalone 单次任务可以具有相同 `scheduled_at`。

### 12.5 `care_completions`

| Column | SQLite / Drift type | Null | Key / default / constraint |
| --- | --- | --- | --- |
| `id` | TEXT | NO | PK |
| `task_id` | TEXT | NO | unique；与 pet_id 组成复合 FK |
| `pet_id` | TEXT | NO | FK `pets.id` RESTRICT |
| `completed_by_local_actor_id` | TEXT | NO | `localActorId` UUID，trim non-empty |
| `completed_at` | DATETIME / INTEGER | NO | 实际完成时间 |
| `note` | TEXT | YES | blank normalized to NULL |
| `linked_record_id` | TEXT | YES | 与 pet_id 组成复合 FK，RESTRICT |
| `override_reason` | TEXT | YES | 有重复 override 时 trim non-empty |
| `idempotency_key` | TEXT | NO | unique，trim non-empty |
| `created_at` | DATETIME / INTEGER | NO | 落库时间 |

Indexes：

- unique `task_id`；
- unique `idempotency_key`；
- unique `linked_record_id`；多个 NULL 合法，同一非空 Record 只能被一个 Completion 引用；
- `(pet_id, completed_at DESC)`，服务历史；
- unique `linked_record_id` 同时服务记录关联检查，无需再建重复普通索引。

所有作为复合 FK 父键的表都显式声明 unique `(id, pet_id)`：`reminders`、`care_tasks`、`pet_records`。`care_completions(task_id, pet_id)` 和 `care_completions(linked_record_id, pet_id)` 分别引用这些父 unique key；D2 migration test 必须实际开启 foreign keys 并验证同宠物约束。

## 13. Query contract

### 13.1 PetRecord

- `watchByPet(petId)`：未删除，`occurredAt DESC, id DESC`；
- `watchByPetAndRange(petId, startInclusive, endExclusive)`：日历范围；
- `getById(recordId)`；
- `getLatestByType(petId, recordType)`：重量单位与档案摘要；
- `create`、`update`、`softDelete`。

### 13.2 Reminder

- `watchActiveByPet(petId)`：未删除计划，按 pinned、important、scheduledAt；
- `watchUpcomingByPet(petId, until)`：enabled 且计划时间在范围内；
- `getById(reminderId)`；
- `create`、`update`、`setEnabled`、`softDelete`。

### 13.3 CareTask

- `watchTodayByPet(petId, localDayRange)`；
- `watchTodayForActivePets(localDayRange)`；
- `watchPendingAndDue(now)`：包含派生 overdue；
- `watchHistoryByPet(petId, range)`：completed、skipped、cancelled 与当前逾期投影；
- `getById(taskId)`。

### 13.4 CareCompletion

- `getByTaskId(taskId)`；
- `getByIdempotencyKey(key)`；
- `watchHistoryByPet(petId, startInclusive, endExclusive)`；
- `watchByDateRange(startInclusive, endExclusive)`，用于全宠物历史。

D2 不建设全文搜索、复杂统计、服务端分页或图片查询。

## 14. Repository 与 Provider 契约

- `PetRecordRepository`、`ReminderRepository`、`CareTaskRepository` 改为异步 / Stream 契约，并由 Drift 实现替换当前内存实现。
- 保留独立 `CareCompletionRepository`，但它对页面只提供读取；不公开 `addIfAbsent` / `upsert` 写入口。
- `CareTaskRepository` 不公开把任务直接改为 completed 的方法。
- `CareTaskActionService` 是 `completeCareTask`、`skipCareTask` 和由规则推进下一任务的唯一事务边界；它持有同一个 `AppDatabase`，不能由 UI 顺序调用多个 Repository 拼装成功。
- `ReminderSchedulingService` 负责 Reminder 创建、计划编辑、启停、软删除与对应 pending CareTask 的原子协调；普通标题、置顶和重要状态更新仍可由 ReminderRepository 完成。
- `PetLifecycleService.deletePet()` 负责 Pet 软删除、Reminder 停用、pending Task 取消与 `currentPetId` 修复的唯一原子边界；页面不得只调用 PetRepository 标记删除。
- `CareScheduleService` 保持纯计算职责，不读写数据库；事务服务调用它并把结果原子落库。
- `LocalActorIdentityService` 复用 `AppMetadataRepository`，独占 `localActorId` 的 get-or-create 生命周期；UI 不生成、不保存 actor identity。
- Provider 使用数据库 watch stream 派生当前宠物记录、提醒、今日任务和历史；不再拼接 `mockRecords`、care generated records 和用户内存列表来冒充一个事实源。
- 示例数据仍为 `STATIC_DEMO`。只有用户明确“加载示例档案”时才能以确定 ID 导入；v1 → v2 migration 不自动补种、不重复导入。

## 15. v1 → v2 Migration plan

当前 `appDatabaseSchemaVersion = 1`；D2 实现目标为 2。

迁移是 additive：

1. 在集中 `runAppDatabaseMigration(from: 1, to: 2)` 中依次创建 `pet_records`、`reminders`、`care_tasks`、`care_completions` 及其索引 / 外键约束。
2. 不修改、删除或重建现有 `app_metadata`、`pets`、`user_preferences`；v1 `pets.deleted_at` 已存在，无需 ALTER TABLE 或回填。
3. 保留所有 Pet、当前 Pet、重量单位和偏好原值。
4. 新表初始为空；不 reset 数据、不自动重新导入样例、不创建虚假历史。
5. 新安装通过 `createAll()` 直接得到完整 v2。
6. `DatabaseResetService` 在 D2 实现时按 Completion → Task → Reminder → Record → Preference → Pet 顺序清除本地数据，并删除 `local_actor_id`；继续保留其他既有 metadata 语义。
7. 迁移失败进入现有恢复流程，不采用 destructive fallback。

D2 实现前先保存可复现的 v1 Schema fixture / export，增加真实文件数据库 migration test；正式生成的 `app_database.g.dart` 必须与 v2 同步，不能加入 `.gitignore`。

## 16. Acceptance plan

### 16.1 Native / SQLite required

A. 创建 PetRecord → 关闭数据库 → 重开 → 记录及 occurredAt 保留。

B. Reminder 创建、编辑、启停、置顶、重要、软删除 → 重开后状态正确；Reminder 不产生虚假完成证据。

C. CareTask 创建 → 重开 → 计划、状态、重复快照保留；逾期由时钟派生。

D. 完成 Task 的事务同时得到唯一 Completion、按配置唯一 linked Record、completed Task 和唯一 next Task；任一步注入失败均完整回滚。

E. 相同 idempotency key 重放返回原结果；不同 key 重复完成同 Task 仍被 unique taskId 阻止；快速多次提交不新增 Completion / Record / next Task。

F. 删除 Pet 后未来 Reminder 停用、pending Task cancelled、正常查询隐藏关联数据，历史行仍存在；删除 linked Record 不破坏 Completion。

G. v1 文件迁移到 v2 后 Pet、currentPetId、偏好和 metadata 完整，新表为空；无 reset、无样例重导入。

H. 清除本地数据后关闭重开仍为空；显式样例导入幂等且不会与 migration 混淆。

I. `localActorId` 首次使用生成一次、关闭重开保持一致；清除本地数据后旧值消失且下一次使用生成新值，不被当成云端 User ID。

J. daily / every-N-days / weekly / monthly 均先按本地日历墙钟计算后转 UTC；weekly 1–7 与 mask 映射正确，月末 clamp 不改变原 anchor，DST 边界结果与 Dart 本地 `DateTime` 构造行为一致。

### 16.2 Repository / domain required

- enum code 双向映射和未知 code 安全诊断；
- UTC 写入 / local 读取及今天、昨天、跨年显示回归；
- date range 使用 `[startInclusive, endExclusive)`；
- Record、Reminder、Task、Completion 严格按 pet 隔离；
- Reminder / CareTask 重复规则合法性和 next task 唯一性；
- non-null `linkedRecordId` 不能被第二条 Completion 引用；NULL 不互相冲突；
- 同一 Reminder + 秒精度 scheduledAt 不能生成第二条 Task，NULL source 的 standalone Task 可同刻共存；
- 复合 FK 拒绝跨 Pet 的 Task / Completion / Record 关联；
- UI / Provider 不绕过 `CareTaskActionService`。

### 16.3 Web boundary

- `flutter build web` 必须通过；
- 普通 Repository、mapper、规则和事务测试必须通过；
- `sharedIndexedDb transaction → immediate page reload` 标记为 `BLOCKED_BY_WEB_P0`，既不是 D2 PASS，也不是 D2 FAIL；
- 禁止 dummy write、fake preference、delay、拆事务、close/reopen、App VFS flush 或移除 transaction 来制造通过。

## 17. 图片边界

D2 persisted `PetRecordType` 不包含 `photo`，并且不增加 `imagePath`、`imageUrl`、attachment table、BLOB、对象存储字段或图片迁移。当前 `photoIds`、`PetPhoto`、添加记录“照片”选项与 `other` 快捷项只作为实现阶段需要隔离的旧 Demo 表面，不进入 v2 表或 mapper。图片本地持久化只能在 PetRecord v2 通过 Human Review 后作为独立阶段更新 Ontology、capability 和 migration。

## 18. D2 实现预计文件范围

预计新增：

- 四个 Drift table 文件；
- 四组 row mapper；
- Drift Repository 实现；
- `CareTaskActionService`；
- `LocalActorIdentityService`；
- v1 Schema fixture 与 v1 → v2 migration / persistence tests。

预计修改：

- `app_database.dart`、`database_constants.dart`、正式生成文件；
- 四个领域模型的持久化必需字段与稳定 code mapper；
- Repository interface、Provider、bootstrap / reset / example import；
- 记录、提醒、照护与日历的数据源接线；
- 当前内存演示边界文案与相关测试。

不在范围：Router 重写、页面视觉重构、依赖升级、图片、系统通知、Backend、云同步、账号与 Household。
