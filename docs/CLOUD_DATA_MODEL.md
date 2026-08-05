# 云端统一数据模型

> 文档状态：规划草案
> 数据库目标：PostgreSQL
> 实施状态：未建表、未执行迁移

## 1. 建模原则

### 已决定

1. 所有业务实体使用稳定 UUID 主键，不使用列表长度、数组下标或单纯时间戳。
2. 除 `users` 等系统根实体外，用户业务数据必须直接或间接归属 `household_id`；服务端每次读写都校验当前用户的有效家庭成员关系。
3. 新客户端离线创建的实体可先生成 UUID，并在上传成功后沿用同一个 ID。现有演示字符串 ID 通过客户端本地 `id_map(entity_type, local_id, server_id)` 一次性映射，不改写历史记录引用。
4. 可同步可变实体统一包含：`created_at`、`updated_at`、`deleted_at`、`version`、`last_operation_id`。
5. 服务端时间使用 UTC `timestamptz`；API 使用带 `Z` 或偏移量的 RFC 3339。用户时区仅用于计划计算和显示。
6. `operation_id` 是一次客户端业务意图的 UUID；相同用户、设备、操作 ID 重放必须得到同一结果。
7. 图片二进制不入 PostgreSQL；`media_assets` 只保存对象键、校验和、类型、大小和授权信息。
8. 重复规则保存结构化 JSON，并以版本化 JSON Schema/服务端校验约束，不保存“每天”等展示字符串作为规则事实。

### 通用列

除表格中特别注明外，下列列应用于所有可同步业务表：

| 字段 | 类型 | 约束与用途 |
|---|---|---|
| `id` | uuid | 主键；客户端可离线生成，服务端校验格式 |
| `created_at` | timestamptz | 服务端首次接收时间，UTC，不可由客户端覆盖 |
| `updated_at` | timestamptz | 服务端最后写入时间，UTC |
| `deleted_at` | timestamptz nullable | 软删除墓碑；非空时普通列表不可见 |
| `version` | bigint | 从 1 递增，用于乐观并发控制 |
| `last_operation_id` | uuid nullable | 最近成功业务操作；完整去重记录在 `sync_operations` |

## 2. 关系概览

```mermaid
erDiagram
  USERS ||--o{ USER_IDENTITIES : binds
  USERS ||--o{ HOUSEHOLD_MEMBERS : joins
  HOUSEHOLDS ||--o{ HOUSEHOLD_MEMBERS : contains
  HOUSEHOLDS ||--o{ PETS : owns
  PETS ||--o{ PET_RECORDS : has
  PETS ||--o{ REMINDERS : plans
  REMINDERS ||--o{ CARE_TASKS : generates
  CARE_TASKS ||--o{ CARE_COMPLETIONS : resolves
  CARE_COMPLETIONS o|--o| PET_RECORDS : links
  REMINDERS ||--o{ NOTIFICATION_SCHEDULES : schedules
  USERS ||--o{ DEVICES : registers
  PETS ||--o{ MEDIA_ASSETS : relates
  USERS ||--|| USER_PREFERENCES : configures
  USERS ||--o{ SYNC_OPERATIONS : submits
  USERS ||--o{ DELETION_REQUESTS : requests
  USERS ||--o{ AUDIT_EVENTS : acts
```

## 3. 核心实体

下表中的“生命周期/同步”明确各实体是否软删除、是否允许离线创建以及版本/操作要求。所有标记“通用”的实体均使用第 1 节通用列。

### 3.1 身份与家庭

| 实体 | 主键与归属 | 核心字段 | 生命周期/同步 | 索引 | 隐私与离线 |
|---|---|---|---|---|---|
| `users` | `id`; 系统根实体 | `status(active/disabled/deletion_pending/deleted)`、`display_name`、`locale`、`disabled_at` | 通用字段；删除为注销状态机，不允许客户端直接软删；服务端创建 | `status`、`deleted_at` | 个人信息；不允许离线创建云用户 |
| `user_identities` | `id`, `user_id -> users` | `provider(wechat_mini/apple/phone/email/...)`、`provider_app_scope`、`provider_subject_hash`、`provider_subject_ciphertext`、`union_id_hash/ciphertext`、`verified_at`、`last_used_at` | 通用字段；解绑软删；绑定/解绑必须在线并审计 | 唯一 `(provider, provider_app_scope, provider_subject_hash)`；`user_id` | 高敏身份标识；不允许离线创建；明文不写日志 |
| `households` | `id`, `created_by_user_id` | `name`、`status`、`default_timezone` | 通用字段；软删除；创建必须在线 | `created_by_user_id`、`status` | 私有；MVP 首次注册自动建立个人家庭 |
| `household_members` | `id`, `household_id`, `user_id` | `role(owner/admin/caregiver/viewer)`、`status(invited/active/revoked)`、`joined_at`、`revoked_at` | 通用字段；撤销保留墓碑；权限变更必须在线 | 唯一 `(household_id,user_id)`；`user_id,status` | 权限数据；不得离线授予权限，不得共享密码 |

身份标识的密文用于必要的服务端调用或支持流程，确定性哈希用于唯一查找。加密密钥由云密钥管理服务托管，不写入数据库或代码仓库。

### 3.2 宠物与记录

| 实体 | 主键与归属 | 核心字段 | 生命周期/同步 | 索引 | 隐私与离线 |
|---|---|---|---|---|---|
| `pets` | `id`, `household_id`, `created_by_user_id` | `name`、`species`、`management_unit`、`breed_option_id`、`custom_breed_name`、`sex`、`birth_date`、`arrival_date`、`neutered`、`chip_number_ciphertext`、`notes_ciphertext`、`species_profile jsonb`、`legal_status_snapshot` | 通用字段；软删除；允许离线创建/编辑 | `(household_id,deleted_at)`、`species`、`updated_at` | 名称/备注/芯片可能敏感；自定义物种不自动获得专业规则 |
| `pet_records` | `id`, `household_id`, `pet_id`, `created_by_user_id` | `record_type`、`custom_type_name`、`title`、`content_ciphertext`、`occurred_at`、`value_numeric`、`unit`、`source_task_id`、`supersedes_record_id` | 通用字段；软删除；允许离线创建；事实更正优先新增修订记录 | `(pet_id,occurred_at desc)`、`record_type`、`source_task_id` | 健康/用药/病历可能敏感；允许离线，日志不得包含正文 |
| `media_assets` | `id`, `household_id`, `uploaded_by_user_id` | `pet_id`、`record_id`、`object_key`、`mime_type`、`byte_size`、`sha256`、`width`、`height`、`upload_status`、`scan_status`、`captured_at` | 通用字段；软删除后异步清理对象；离线只创建本地占位，完成上传后云端可用 | `(household_id,created_at)`、`record_id`、唯一 `object_key`、`sha256` | 图片高敏；私有桶，短时签名访问；数据库不存二进制 |

`breed_option_id` 只引用经过内容治理的物种/品种词典；用户自定义名称只保存在对应宠物，不写回公共词典。法律状态为创建时的审核快照，不构成“全国绝对合法”承诺。

### 3.3 提醒与今日照护

| 实体 | 主键与归属 | 核心字段 | 生命周期/同步 | 索引 | 隐私与离线 |
|---|---|---|---|---|---|
| `reminders` | `id`, `household_id`, `pet_id`, `created_by_user_id` | `type`、`title`、`notes_ciphertext`、`start_at`、`timezone`、`repeat_rule jsonb`、`priority`、`is_pinned`、`is_important`、`enabled`、`generated_record_type` | 通用字段；软删除；允许离线创建/编辑 | `(pet_id,enabled,start_at)`、`household_id,updated_at` | 用药备注可能敏感；离线可编辑，通知调度以服务端确认版本为准 |
| `care_tasks` | `id`, `household_id`, `pet_id`, `source_reminder_id` | `title`、`task_type`、`scheduled_at`、`due_at`、`status`、`priority`、`repeat_rule_snapshot`、`generated_record_type`、`resolved_at`、`skip_reason` | 通用字段；取消/删除保留历史；服务端计划生成，允许客户端离线完成既有任务 | `(household_id,scheduled_at,status)`、`(pet_id,scheduled_at)`、唯一生成键 | 照护事实；不允许客户端任意伪造来源提醒任务 |
| `care_completions` | `id`, `household_id`, `task_id`, `pet_id`, `completed_by_user_id` | `completed_at`、`note_ciphertext`、`linked_record_id`、`is_override`、`override_reason`、`client_completed_at` | 通用字段；完成事实不物理删除，纠错以补偿事件；允许离线创建 | `(task_id,completed_at)`、`(pet_id,completed_at desc)`；普通完成唯一 `(task_id) where is_override=false` | 执行人和健康备注敏感；强制重复完成必须有原因 |
| `notification_schedules` | `id`, `household_id`, `reminder_id`, `task_id` nullable | `channel`、`scheduled_at`、`timezone`、`status`、`payload_version`、`notification_key`、`last_error_code`、`sent_at`、`cancelled_at` | 通用字段；服务端创建/更新，不允许离线直接写；取消保留 | 唯一 `notification_key`；`(status,scheduled_at)`、`device_id` | 负载只含最小提示信息，不含病历/备注正文 |

#### 结构化重复规则 v1

```json
{
  "schemaVersion": 1,
  "frequency": "daily | every_n_days | weekly | once",
  "interval": 1,
  "weekdays": [1, 3, 5],
  "localTime": "08:00",
  "timezone": "Asia/Shanghai",
  "endsAt": null
}
```

`weekdays` 使用 ISO 8601（周一为 1）；`once` 不生成下一任务。服务端用记录的 IANA 时区解释本地计划时间，最终保存 UTC 时间。

### 3.4 设备、偏好和同步

| 实体 | 主键与归属 | 核心字段 | 生命周期/同步 | 索引 | 隐私与离线 |
|---|---|---|---|---|---|
| `devices` | `id`, `user_id` | `installation_id_hash`、`platform`、`push_provider`、`push_token_ciphertext`、`app_version`、`locale`、`timezone`、`last_seen_at`、`revoked_at` | 通用字段；卸载/登出撤销；注册必须在线 | 唯一 `(user_id,installation_id_hash)`、`last_seen_at` | 设备/推送标识敏感；不将原始 Token 写日志 |
| `user_preferences` | `id`, `user_id`; 每用户一行 | `current_pet_id`、`weight_unit_preference`、`in_app_reminders_enabled`、`gentle_motion_enabled`、`locale` | 通用字段；通常不删除；允许离线修改后同步 | 唯一 `user_id`、`current_pet_id` | 低敏；当前宠物必须属于用户可访问家庭 |
| `sync_operations` | `id = operation_id`, `user_id`, `device_id`, `household_id` | `entity_type`、`entity_id`、`action`、`base_version`、`payload_hash`、`status`、`result_version`、`error_code`、`processed_at` | 不使用普通软删除；按审计/去重期限归档；服务端接收 | 唯一 `(user_id,id)`、`(device_id,created_at)`、`status` | 元数据；不保存完整健康正文，必要载荷加密或短期保留 |

服务端另维护单调递增的 `change_sequence`（可作为业务表公共列或独立变更日志），供 `/sync/changes` 增量拉取。它不是实体版本号；`version` 用于单行冲突，游标用于“我看过哪些变更”。

### 3.5 注销与审计

| 实体 | 主键与归属 | 核心字段 | 生命周期/同步 | 索引 | 隐私与离线 |
|---|---|---|---|---|---|
| `deletion_requests` | `id`, `user_id` | `scope(account/export/pet/media)`、`status`、`requested_at`、`confirmed_at`、`scheduled_for`、`completed_at`、`cancelled_at`、`failure_code` | 不允许客户端删除；仅通过状态机更新，版本化；必须在线 | `(user_id,status)`、`scheduled_for` | 高敏权利请求；不在普通日志暴露原因正文 |
| `audit_events` | `id`, `actor_user_id` nullable, `household_id` nullable | `event_type`、`target_type`、`target_id`、`request_id`、`result`、`ip_prefix_or_hash`、`user_agent_class`、`occurred_at`、`metadata_redacted jsonb` | 追加写，不软删；服务器生成；按经批准期限归档/销毁 | `(household_id,occurred_at desc)`、`actor_user_id`、`target_id`、`request_id` | 只存脱敏元数据；禁止写宠物健康备注、Token 或图片地址签名 |

## 4. 关键关系和不变量

1. `pets.household_id` 必须对应当前用户有效的 `household_members`，不能仅比较 `pets.created_by_user_id`。
2. `pet_records.pet_id`、`care_tasks.pet_id`、`care_completions.pet_id` 与目标家庭必须一致。
3. 一个提醒可以生成多个任务；一个任务只有一个普通完成事实，明确的强制重复操作可新增 `is_override=true` 的完成事实并记录原因。
4. 完成任务的服务端事务顺序：锁定任务 → 校验版本/权限/重复规则 → 写完成事实 → 可选写关联记录 → 更新任务 → 生成唯一下一任务 → 写同步变更。
5. `care_completions.linked_record_id` 与 `pet_records.source_task_id` 双向可追踪，但只由服务端事务设置。
6. 跳过写入任务状态与跳过原因，不创建伪 `care_completion` 或普通完成记录。
7. 删除宠物只软删除其可见入口，并通过后台策略处理子数据；不得在一次请求中无审计地物理级联健康资料和媒体。

## 5. ID、版本和幂等

- **对象 ID**：UUID；新离线对象在客户端生成，服务器接受并验证唯一性。
- **用户 ID**：只能由服务端创建；微信 `openId` 只存在于身份表，不作主键。
- **操作 ID**：每次用户意图生成一个 UUID。重试必须复用原 `operationId`，不能每次点击重新生成。
- **版本**：成功改变实体语义时 `version + 1`。更新请求携带 `expectedVersion`；不匹配返回 `409 VERSION_CONFLICT`。
- **内容哈希**：同一个 operationId 若请求载荷哈希不同，返回 `409 IDEMPOTENCY_KEY_REUSED`，不覆盖原结果。

## 6. 删除语义

- 列表默认过滤 `deleted_at is null`，同步接口必须继续下发墓碑。
- 删除事件保留足够时间让所有活跃设备收到；具体墓碑和备份期限为“待决定”。
- 恢复不是把 `deleted_at` 直接清空的普通编辑，而是受权限控制的独立操作。
- 账号注销由 `deletion_requests` 编排，先撤销会话和共享权限，再按法律/合同要求删除或匿名化数据；备份中的删除遵循确定的过期周期。

## 7. 隐私分级

| 级别 | 示例 | 默认控制 |
|---|---|---|
| 高敏 | 身份标识、手机号/邮箱、芯片号、健康/病历/用药备注、私有图片 | 字段或存储加密、最小权限、审计、禁止普通日志 |
| 中敏 | 宠物名称、家庭成员、照护执行人、设备标识 | 家庭隔离、访问审计、最小化展示 |
| 低敏 | 通用偏好、物种分类代码、非个人化内容版本 | 仍需鉴权写入，允许受控缓存 |

健康记录在产品语义上具有高风险，即使未必构成法律定义上的人类医疗信息，也按高敏用户数据保护。

## 8. 与现有 Drift 的映射

| 当前本地对象 | 云端目标 | 迁移说明 |
|---|---|---|
| `Pet` / `pets` 表 | `pets` | 补 `household_id`、`version`、云同步状态；保留本地 ID 映射 |
| `UserPreferences` | `user_preferences` | 本地先写，登录后按字段/版本同步 |
| 内存 `PetRecord` | `pet_records` | 先改异步仓储并进入 Drift，再开放云同步 |
| 内存 `PetReminder` | `reminders` | 展示标签拆成结构化规则；通知调度单独建模 |
| 内存 `CareTask` | `care_tasks` | 由服务端生成或确认；本地缓存当天窗口 |
| 内存 `CareCompletion` | `care_completions` | `completedBy` 文案改为稳定 `completed_by_user_id`，展示层再显示“我” |
| 本地图片路径 | `media_assets` + 对象存储 | 先上传对象，再以完成接口确认可引用 |

## 9. 数据库工程工具

### 已决定

- 使用 Prisma ORM 为 NestJS 基础设施层提供 PostgreSQL 类型安全客户端。
- 使用 Prisma Migrate 管理版本化迁移；生成的 SQL 必须人工审查并进入 Git，不允许生产环境静默自动改表。
- Prisma Schema 不直接作为 API DTO 或客户端共享模型。NestJS 模块通过 Repository/应用服务隔离 ORM，以便测试和未来替换。
- 选择原因包括 PostgreSQL 关系模型支持、类型安全、可审查 SQL 迁移、清晰的 NestJS 集成边界，以及便于自动化测试和后续 Codex 维护。

## 10. 待决定事项

- 高敏备注采用应用层字段加密还是磁盘/数据库透明加密与访问控制组合；需结合检索需求决定。
- 家庭角色的精确权限矩阵、所有权转移和最后一个 owner 的处理。
- 数据保存期限、注销冷静期、导出格式和备份删除 SLA。
- 服务端 ID 是否统一采用 UUIDv7；在实现前需确认所有端稳定库与数据库版本支持，未决定前使用通用 UUID 语义。
