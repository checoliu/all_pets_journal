# 万宠日记 App Ontology

## 1. 文档定位

本文定义当前 Flutter App 中 Domain、Persistence、UI State、Demo State 与 User-visible Action 的统一语义。它不替代 Backend Domain Model，也不承诺规划能力已经实现。

适用规则：

- 任何界面、状态、文案或交互改动，先按本文分类，再实施最小修改。
- 产品文档描述目标；当前源码与测试证明现状。两者冲突时不得用目标掩盖现状。
- 本文只记录已经由源码确认的状态或明确的 D1b 边界，不使用“差不多实现”“基本支持”等模糊表述。

## 2. Domain Entity

| Entity | 当前语义 | 关键关系 |
| --- | --- | --- |
| `Pet` | 一个宠物个体、群体、笼舍或鱼缸管理单元 | 属于一种 `Species`，可关联 `Breed`、记录、提醒与照护数据 |
| `Species` | 猫、狗、鸟类、水族、爬宠、小宠或其他大类 | 驱动字段、快捷记录、提醒候选与攻略过滤，不直接生成医疗判断 |
| `Breed` | 某物种下的审核白名单选项或当前宠物的自定义名称 | 常用名优先；法律状态与专业能力不能由自定义名称推导 |
| `PetRecord` | 以 `recordId` 标识、属于且只属于一只宠物的已发生事实 | `occurredAt` 不等于录入时间；可来自用户添加或照护完成；D2 使用 Drift 持久化 |
| `Reminder` | 以 `reminderId` 标识、属于且只属于一只宠物的计划意图 | 包含计划时间、重复规则、启停、重要和置顶；执行完成属于 `CareTask` / `CareCompletion`，不属于规则本身 |
| `CareTask` | 以 `taskId` 标识的单次可执行照护实例 | 持久化状态为待完成、完成、跳过或取消；逾期由时间派生；与 `Reminder`、`CareCompletion`、`PetRecord` 可关联 |
| `CareCompletion` | 以 `completionId` 标识的一次真实完成证据 | D2 中每个任务最多一条、每条记录最多关联一条 Completion；必须记录任务、宠物、`localActorId` 和完成时间 |
| `Guide` | 按物种过滤的图文内容条目 | 内容状态决定能否声称经过审核或正式发布 |

计划不等于事实，提醒不等于完成，完成也不能自动伪造未经配置的健康事实。

## 3. Persistence State

每个用户可见数据对象必须明确属于且只属于以下主状态之一：

| State | 定义 | 用户文案边界 |
| --- | --- | --- |
| `PERSISTED` | 已写入当前正式本地持久化实现，按其已验证平台边界可在重启后恢复 | 可以准确使用“已保存”；不得自动扩展为“已同步”或“云端已保存” |
| `IN_MEMORY` | 仅存在于当前进程或 Provider/Repository 生命周期，重启可能恢复种子而不是用户改动 | 必须说明当前演示或会话边界；不得暗示永久保存 |
| `STATIC_DEMO` | 随 App 打包或由演示种子提供，不是用户正式数据 | 必须以示例或演示内容呈现，不得声称来自正式服务 |
| `DERIVED` | 从其他源数据即时计算，可重新生成 | 不应当独立声称已保存；源状态和计算规则决定可靠性 |
| `NOT_IMPLEMENTED` | 当前没有真实数据能力 | 只能隐藏、禁用并说明原因，或作为明确规划文档；不得伪装可用 |

### 3.1 当前实现快照

| 对象 | State | 源码依据与限制 |
| --- | --- | --- |
| `Pet` | `PERSISTED` | `AppDatabase` 包含 `Pets` 表，`petRepositoryProvider` 使用 `DriftPetRepository` |
| Current Pet | `PERSISTED` | `UserPreferences.currentPetId` 由 `DriftUserPreferenceRepository` 保存 |
| User Preferences | `PERSISTED` | 重量单位、App 内提醒偏好、轻柔动效偏好写入 `UserPreferenceEntries`；保存不等于已有下游行为 |
| `PetRecord` | `PERSISTED` | `recordRepositoryProvider` 生产默认使用 `DriftRecordRepository`；照护关联记录在完成事务内原子写入 |
| `Reminder` | `PERSISTED` | `reminderRepositoryProvider` 生产默认使用 `DriftReminderRepository`，计划变更由 `ReminderSchedulingService` 协调 Task |
| `CareTask` | `PERSISTED` | `careTaskRepositoryProvider` 生产默认使用 `DriftCareTaskRepository`；`overdue` 仍是读取时派生状态 |
| `CareCompletion` | `PERSISTED` | `careCompletionRepositoryProvider` 生产默认使用 `DriftCareCompletionRepository`；写入只由 `CareTaskActionService` 的原子事务完成 |
| Guide | `STATIC_DEMO` | 本地静态攻略按当前物种过滤，尚无正式来源、审核和发布治理链 |
| Calendar data | `DERIVED` | 由已持久化的记录、提醒与照护数据聚合；日历本身不重复存储 |
| Care history | `DERIVED` | 从已持久化的 Task 终态与 Completion 完成事实派生，不是独立数据表 |

`IN_MEMORY` 对象附近不得出现“永久保存”“已同步”“云端已保存”。若使用“已保存”，必须同时有自然、清楚的本地演示或当前会话边界，避免用户理解为跨重启持久化。

## 4. Product Capability State

| State | 定义 |
| --- | --- |
| `REAL` | 当前真实实现、可执行、结果与文案一致，并通过对应验证 |
| `DEMO_BUT_ACCURATE` | 交互真实可用，但数据源、持久化或服务边界仍是 Demo；界面准确说明限制 |
| `PLACEHOLDER` | 仅用于展示将来位置，必须带原因且不能制造成功或可用错觉 |
| `PLANNED` | 只在规划中存在，不进入正常可用交互 |
| `UNAVAILABLE` | 当前明确不可用，应隐藏或禁用并说明原因 |

能力状态与持久化状态是两个维度。例如提醒编辑可为 `DEMO_BUT_ACCURATE`，其数据仍是 `IN_MEMORY`。

## 5. User-visible Action State

| State | 定义 | 合法表现 |
| --- | --- | --- |
| `AVAILABLE` | 用户可以执行且得到真实、准确的结果 | 明确点击反馈、状态变化和必要错误处理 |
| `DISABLED_WITH_REASON` | 当前不能执行，用户需要知道原因 | 禁用交互并给出简短原因，不显示虚假成功 |
| `PLACEHOLDER_WITH_REASON` | 为已确认规划保留位置 | 清楚标注尚未提供；不得看起来已可提交 |
| `HIDDEN` | 当前展示没有用户价值或会造成误解 | 不占用正常导航和视觉层级 |

`DEAD INTERACTION` 不是合法状态。看起来可点击却没有行为的卡片、列表行、导航或图标必须改为上述四种状态之一。导航型 `ListTile` 必须满足 `HAS_DESTINATION`，否则只能 `DISABLED_WITH_REASON` 或 `HIDDEN`。

## 6. Date Semantics

日期值统一区分：

- `KNOWN`：用户输入或可信来源提供了具体日期；
- `UNKNOWN`：没有该信息；
- `NOT_APPLICABLE`：该字段不适用于当前管理单元。

核心不变量：

> `UNKNOWN != TODAY`

如果用户没有提供 `birthDate` 或 `arrivalDate`，系统不得用当前日期创造一个看起来真实的值。UI 只展示真实已有日期；领域模型暂不能表达未知时，实施任务必须先说明模型约束，不能继续静默伪造。

## 7. Reminder Semantics

`Reminder` 至少具有：

- `title`
- `scheduledAt`
- `repeatRule`
- `importance`
- `pinned`
- `enabled`
- `persistenceState`

当前 Dart 模型以 `scheduledAt` 保存计划时间，`dueAt` 仅作为旧 UI 访问别名；重复信息由结构化 `CareRepeatRule` 保存，`scheduleLabel` 只从规则派生展示。Reminder 没有 `isCompleted` / `completedAt`；勾选提醒解析为对应 `CareTask` 的完成动作，生成 append-only `CareCompletion`，不提供假撤销。

提醒时间是用户意图的一部分。任何默认时间必须满足以下其一：

1. `VISIBLE` 且 `EDITABLE`；
2. 明确属于用户选择的 `QUICK_ACTION`，并在执行前或结果中显示该时间。

禁止用户只输入标题，系统静默生成不可见的“一小时后”时间，再把它当作用户明确选择。提醒保存在当前设备；系统通知仍为 `NOT_IMPLEMENTED`。

## 8. Guide Content State

| State | 定义 |
| --- | --- |
| `DEMO_CONTENT` | 用于验证物种过滤、排版和导航的本地示例内容 |
| `REVIEWED_CONTENT` | 已记录来源、作者或审核者、适用范围、风险等级与复审时间，但未必正式发布 |
| `PUBLISHED_CONTENT` | 经内容治理流程批准并在发布渠道正式提供的内容 |

当前静态 Guide 是 `DEMO_CONTENT`。在没有真实来源、审核人、风险等级和正式治理记录前，不得显示为“万宠日记内容组正式发布”“已审核内容”或等价表述。健康和医疗相关内容不得冒充兽医诊断、治疗或处方。

## 9. Settings Semantics

设置项必须属于以下类型：

| Type | 定义 |
| --- | --- |
| `FUNCTIONAL` | 改变后存在已验证的 downstream consumer，并真实影响产品行为 |
| `PREFERENCE_ONLY_BUT_CONSUMED` | 保存偏好且至少有一个真实消费者，但可能不覆盖所有平台能力 |
| `PLANNED_DISABLED` | 已规划但当前没有行为消费者，必须禁用并说明原因 |
| `INFORMATIONAL` | 只展示信息或导航到真实信息页面，不伪装成开关 |

仅把值写入数据库不等于功能已生效。当前“App 内提醒”和“轻柔动效”虽已持久化偏好，但缺少完整 downstream consumer，不得以正常已生效功能开关呈现；D1b 实施阶段在 `PLANNED_DISABLED` 与 `HIDDEN` 中选择最小准确方案。

“隐私政策与用户协议”和“关于万宠日记”若没有真实 destination，属于 dead interaction，必须禁用并说明原因或隐藏。

## 10. Success Semantics

用户可见成功表示对应真实操作已完成：

- `Pet` 成功写入 Drift 后，可以显示“已保存宠物资料”；
- `IN_MEMORY` 数据的反馈必须保留演示或当前会话边界，不得暗示跨重启持久化；
- Feedback preview 没有真实发送通道时不得显示“已发送”；
- Repository 写入失败不得显示成功；
- 一次操作最多产生一次成功反馈，提交锁必须防止重复写入和 Snackbar 堆叠。

统一禁止 `FAKE_SUCCESS`。界面反馈不能把“已接受本地输入”“已更新内存状态”扩大成上传、发送、同步或发布成功。

## 11. Empty State Contract

当最近记录、推荐攻略、提醒或其他集合为空时，合法空状态至少说明：

1. **What happened**：当前没有什么；
2. **Whether it is normal**：这是正常初始状态、筛选结果为空，还是加载异常；
3. **Next action**：只有真实可用且有帮助时才提供下一步。

不得只留下空卡片、空标题或大片空白，也不得为填满页面制造无意义 CTA。加载失败与正常为空必须使用不同状态和文案。

## 12. Interaction State

交互组件按适用范围使用：

- `IDLE`
- `PRESSED`
- `SELECTED`
- `DISABLED`
- `SUBMITTING`
- `SUCCESS`
- `ERROR`

写操作必须在首次触发时同步进入 `SUBMITTING` 或等价锁定状态，防止双击、重复导航和重复提示。成功、失败与重试状态必须来自真实结果。不得为了统一形式强行把当前同步内存 Repository 改成异步，也不得借此提前进入 D2。

## 13. Accessibility Contract

### 13.1 Interactive Semantics

可点击的 `AppCard`、Quick Action、Calendar Day、Guide Card 与 Navigation Tile 必须在辅助功能树中具有：

- 与可见内容一致的 label；
- 正确的 button、selected、enabled 等状态；
- 不重复朗读装饰图标；
- 足够点击区域与可预测的焦点顺序。

Calendar Day 至少表达完整日期、是否选中、事件数量和 button semantics；离开 viewport 的项目不得保留可点击命中区域。

### 13.2 Text and Scaling

- 中文界面使用中文计数与提示，不得读取“characters remaining”等英文系统语义。
- 文字缩放后不得遮挡关键值、按钮或导航；320px 宽度不得横向溢出。
- 不通过截断隐藏健康、时间或状态等关键事实。

### 13.3 Contrast

普通正文、关键小字号文字和交互状态颜色必须通过 Contrast Validation。Ontology 不写死未经测量的颜色值；不得把已知对比不足的 Action Color 用于关键正文。

## 14. Motion Preference

如果界面暴露“轻柔动效”或等价设置，`MotionPreference` 必须有真实消费者，并尊重平台 reduced motion / accessibility motion preference。没有消费者时不能作为已实现设置展示，应禁用说明或隐藏。具体动效消费方式留给经批准的实施任务。

## 15. DemoDataNotice Contract

`DemoDataNotice` 用于在最容易产生永久保存误解的位置准确说明当前演示或内存边界。

- 文案必须短、自然，不制造焦虑，不出现 Repository、Provider 等开发者术语。
- 不在每个页面顶部重复放置巨大警告。
- D1b 候选位置为 Records 与 Reminders。
- Care 已有准确说明时不得叠加重复提示。
- Notice 只说明事实，不把未实现能力包装成即将完成的承诺。

## 16. D1b Governance Scope

### 16.1 P1 — Included

1. 到家日期不得伪造。
2. Records / Reminders 的内存边界表达准确。
3. Reminder 时间不得静默隐藏。
4. 静态 Guide 不得表现成正式审核内容。
5. 清除或准确禁用 dead Settings interaction。
6. 无行为消费者的 preference 开关不得表现成真实生效功能。
7. Home / Reminder 使用真实 Empty State。
8. 关键可点击卡片和 Calendar Day 提供正确 Semantics。
9. 使用中文字符计数。
10. Action Color 通过对比度验证。
11. Dog icon 视觉语义准确。
12. Help Feedback 防止重复 Snackbar 与重复动作。

### 16.2 Limited P2

仅在改动极小、风险极低且不扩大文件范围时允许：

- Care History 重复标题；
- 极低风险视觉层级小修。

### 16.3 Explicitly Excluded

- D2 persistence；
- `sharedIndexedDb` investigation / fix；
- unsaved-changes system；
- Record detail；
- system notifications；
- image upload；
- real feedback backend；
- authentication；
- cloud sync；
- custom species full workflow；
- Guide CMS；
- major home redesign。

## 17. Web Persistence P0 Isolation

WEB-P0 已完成隔离调查，当前状态为 `KNOWN_UPSTREAM_BLOCKER`，严重程度为 `RELEASE_BLOCKER_FOR_WEB_PERSISTENCE`。完整版本证据、根因、复现契约、禁止 workaround、D2 验收边界和未发布的 upstream issue 草案见 [`WEB_PERSISTENCE_BLOCKER.md`](WEB_PERSISTENCE_BLOCKER.md)。

该 blocker 不再阻止 D2、原生持久化、UI 或非 Web 业务开发；但在官方或 upstream 认可的修复通过真实浏览器 transaction → immediate reload 回归前，不得宣称 Web reload durability 或 Web 本地持久化已达到生产可用。任何后续任务不得顺手调整 Drift、Web executor、WASM、Worker、持久化 Schema，或以业务层假写掩盖该问题。

## 18. D1b Acceptance Contract

未来 D1b Implementation 必须同时满足：

- `dart analyze` clean；
- `flutter analyze` clean；
- all tests pass；
- Web build pass；
- iOS Simulator build pass；
- `git diff --check` pass；
- iPhone 17 runtime validation；
- 320px Web runtime validation；
- D1a `AppChoice` regression pass；
- touched scope 中无 fake success 与 dead interaction；
- accessibility semantics verified；
- text scaling tested；
- contrast validated；
- persistence wording accurate；
- 0 Drift Schema change；
- 0 dependency change；
- Git diff scope audit 与 Human Review 完成。

## 19. D2 Persistence Contract Gate

D2.1 已把 `PetRecord`、`Reminder`、`CareTask`、`CareCompletion` 的 identity、ownership、生命周期、稳定 enum、四表 Schema、原子完成事务、`localActorId`、删除、v1 → v2 migration 和验收边界集中定义在 [`D2_PERSISTENCE_CONTRACT.md`](D2_PERSISTENCE_CONTRACT.md)。D2 v2 不持久化 `photo` RecordType；当前 Demo 中暴露的“照片”选项必须等待后续图片 capability 和独立 migration。

D2.2 已实现 Schema v2、Drift Repository、原子完成事务、提醒调度、Pet 删除协调和真实 v1 → v2 迁移测试，四个对象在 Native 边界内为 `PERSISTED`。WEB-P0 不阻止 D2 Native 实现，但 Web immediate reload durability 继续为 `BLOCKED_BY_WEB_P0`。
