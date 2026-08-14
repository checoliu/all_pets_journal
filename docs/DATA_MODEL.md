# 核心数据模型

## 1. 设计目标

数据模型需要同时满足：

- 一个用户拥有多只、跨物种宠物；
- 每只宠物的数据严格隔离；
- 通用能力使用稳定表结构；
- 物种专属字段与记录可持续扩展；
- 文字、图片、结构化数据可组合；
- 提醒计划与实际完成历史分离；
- 攻略按物种、品种和生命阶段过滤；
- 删除可恢复、变更可审计、时间可正确换算。

本文为逻辑模型，不绑定 PostgreSQL、MySQL、SQLite 或具体云服务。服务端实现应根据最终技术栈补充物理字段类型、分区、约束和迁移脚本。

Flutter App D2 已实现该逻辑模型的本地子集：Schema v2 仅新增 `pet_records`、`reminders`、`care_tasks`、`care_completions`，使用 additive v1 → v2 migration，不包含图片、账号、家庭、云同步或 `ReminderOccurrence` 独立表。本地物理约束以 [`D2_PERSISTENCE_CONTRACT.md`](D2_PERSISTENCE_CONTRACT.md) 为准。

## 2. 总体关系

```mermaid
erDiagram
    USER ||--o{ AUTH_IDENTITY : has
    USER ||--o{ PET : owns
    USER ||--o{ IMAGE_ASSET : uploads
    USER ||--|| USER_PREFERENCE : has

    PET ||--o| PET_SPECIES_PROFILE : extends
    PET ||--o{ PET_RECORD : has
    PET ||--o{ REMINDER : has
    PET ||--o{ REMINDER_OCCURRENCE : receives
    PET }o--o| IMAGE_ASSET : avatar

    PET_RECORD ||--o{ RECORD_IMAGE : contains
    RECORD_IMAGE }o--|| IMAGE_ASSET : references
    PET_RECORD }o--o| REMINDER_OCCURRENCE : generated_from

    REMINDER ||--o{ REMINDER_OCCURRENCE : schedules

    GUIDE ||--o{ GUIDE_SPECIES : targets
    GUIDE ||--o{ GUIDE_CATEGORY_LINK : categorized_as
    GUIDE ||--o{ GUIDE_IMAGE : contains
    GUIDE_IMAGE }o--|| IMAGE_ASSET : references
    GUIDE_CATEGORY ||--o{ GUIDE_CATEGORY_LINK : groups
```

## 3. 枚举与稳定代码

界面使用本地化文案，数据库和接口使用稳定代码。

### 3.1 宠物大类 `species_code`

| 代码 | 中文 |
| --- | --- |
| `cat` | 猫 |
| `dog` | 狗 |
| `bird` | 鸟类 |
| `aquatic` | 水族 |
| `reptile` | 爬宠 |
| `small_pet` | 小型宠物 |
| `other` | 其他 / 自定义物种 |

`other` 必须同时保存用户可读的自定义物种名称；在没有明确规则包前，不得套用其他物种的提醒、攻略或食物安全结论。

### 3.2 性别 `sex`

- `male`
- `female`
- `unknown`
- `not_applicable`

### 3.3 绝育状态 `neutered_status`

- `yes`
- `no`
- `unknown`
- `not_applicable`

### 3.4 日期精度 `date_precision`

- `day`
- `month`
- `year`
- `unknown`

### 3.5 记录类型 `record_type`

通用稳定类型：

- `daily_note`
- `weight`
- `health`
- `vaccine`
- `deworming`
- `medication`
- `photo`
- `custom`

> `photo` 属于后续图片 / 云端内容模型，不进入本地 D2 Schema v2 的 persisted `PetRecordType`。D2 没有附件实体、图片路径、URL 或 BLOB；未来图片阶段需先更新 Ontology 并设计独立 migration，不能在 v2 保存没有附件事实的 `photo` 记录。

物种专属类型采用 `物种代码.类型代码`，例如：

- `dog.walk`
- `bird.molt`
- `aquatic.water_quality`
- `reptile.shed`
- `small_pet.bedding_change`

### 3.6 提醒类型 `reminder_type`

- `vaccine`
- `deworming`
- `checkup`
- `bath`
- `medication`
- `nail_trim`
- `water_change`
- `enclosure_cleaning`
- `custom`

更多物种建议项可使用稳定扩展代码，但 MVP 创建页至少支持以上九类。

## 4. 用户与认证

### 4.1 `users`

| 字段 | 类型建议 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | UUID / ULID | 是 | 用户主键 |
| `display_name` | string(50) | 否 | 用户显示名 |
| `avatar_image_id` | ID | 否 | 用户头像 |
| `status` | enum | 是 | `active`、`disabled`、`deletion_pending`、`deleted` |
| `created_at` | timestamp | 是 | 创建时间 |
| `updated_at` | timestamp | 是 | 更新时间 |
| `deleted_at` | timestamp | 否 | 软删除时间 |

`users` 不直接保存明文密码。

### 4.2 `auth_identities`

| 字段 | 类型建议 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | ID | 是 | 身份主键 |
| `user_id` | FK | 是 | 关联用户 |
| `provider` | enum | 是 | `phone`、`email`、`apple` 等 |
| `provider_subject` | string | 是 | 认证服务内稳定标识 |
| `verified_at` | timestamp | 否 | 验证时间 |
| `created_at` | timestamp | 是 | 创建时间 |

约束：

- `(provider, provider_subject)` 唯一；
- 密码哈希和验证码建议由成熟认证服务管理；
- 日志中不得输出验证码、令牌或完整账号标识。

### 4.3 `user_preferences`

| 字段 | 类型建议 | 必填 | 说明 |
| --- | --- | --- | --- |
| `user_id` | FK / PK | 是 | 一对一用户 |
| `current_pet_id` | FK | 否 | 当前宠物，必须属于用户且未删除 |
| `timezone` | IANA timezone | 是 | 默认 `Asia/Shanghai` 或设备时区 |
| `weight_unit_preference` | enum | 是 | `auto`、`kg`、`g`、`lb` |
| `locale` | string | 是 | 如 `zh-CN` |
| `notification_enabled` | boolean | 是 | App 内偏好，不代表系统权限 |
| `updated_at` | timestamp | 是 | 更新时间 |

## 5. 宠物

### 5.1 `pets`

| 字段 | 类型建议 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | UUID / ULID | 是 | 宠物主键 |
| `user_id` | FK | 是 | 所属用户 |
| `name` | string(30) | 是 | 宠物名称 |
| `avatar_image_id` | FK | 否 | 头像图片 |
| `species_code` | enum | 是 | 已支持物种代码之一 |
| `species_name_custom` | string(60) | 否 | `species_code=other` 时的用户可读物种名称 |
| `breed_code` | string | 否 | 品种库代码 |
| `breed_name_custom` | string(60) | 否 | 其他 / 自定义品种 |
| `sex` | enum | 是 | 性别 |
| `birth_date` | date | 否 | 已知日期部分的标准值 |
| `birth_date_precision` | enum | 是 | 日期精度 |
| `arrival_date` | date | 否 | 到家日期 |
| `arrival_date_precision` | enum | 是 | 日期精度 |
| `neutered_status` | enum | 是 | 绝育状态 |
| `chip_number_encrypted` | encrypted string | 否 | 加密或专门敏感字段存储 |
| `notes` | text | 否 | 自定义备注 |
| `management_unit` | enum | 是 | `individual` 或 `group_tank`；非水族默认 `individual` |
| `species_rule_version` | string | 是 | 建档 / 最近校验所用规则版本 |
| `last_used_at` | timestamp | 否 | 用于当前宠物回退 |
| `version` | integer | 是 | 乐观锁版本 |
| `created_at` | timestamp | 是 | 创建时间 |
| `updated_at` | timestamp | 是 | 更新时间 |
| `deleted_at` | timestamp | 否 | 软删除时间 |

约束：

- 所有宠物级写操作必须校验 `pets.user_id = authenticated_user_id`；
- `name` 去除首尾空格后不得为空；
- `species_code=other` 时 `species_name_custom` 必填，并经过长度和安全字符校验；
- `species_code` 建档后不可通过普通编辑跨大类变更；
- `management_unit = group_tank` 仅适用于 `aquatic`；
- `current_pet_id` 不得引用已删除宠物。

### 5.2 当前体重的来源

“当前体重”不应只作为一个不可追溯的宠物字段。推荐做法：

- 每次录入体重创建一条 `pet_records(record_type = weight)`；
- 查询最近一条有效体重作为当前体重；
- 可在 `pets` 或单独汇总表缓存 `latest_weight_normalized` 与 `latest_weight_recorded_at`，但它们是派生值；
- 编辑或删除最近体重记录时重算缓存。

### 5.3 `pet_species_profiles`

用于保存物种专属资料，一只宠物最多一条。

| 字段 | 类型建议 | 必填 | 说明 |
| --- | --- | --- | --- |
| `pet_id` | FK / PK | 是 | 关联宠物 |
| `species_code` | enum | 是 | 与 `pets.species_code` 一致 |
| `schema_version` | string | 是 | 扩展字段结构版本 |
| `profile_data` | JSON / typed object | 是 | 仅保存该物种允许字段 |
| `updated_at` | timestamp | 是 | 更新时间 |

示例：

```json
{
  "species_code": "aquatic",
  "schema_version": "aquatic-profile@1",
  "profile_data": {
    "water_type": "freshwater",
    "tank_volume_l": 60,
    "target_temperature_c": 25,
    "filtration_type": "external"
  }
}
```

使用 JSON 的约束：

- 服务端按 `species_code + schema_version` 验证字段和类型；
- 常用查询字段应提升为列或建立表达式索引；
- 不允许客户端任意写入未登记键；
- 旧版本数据读取时由迁移层补充默认值，不由页面猜测。

## 6. 宠物记录

### 6.1 `pet_records`

| 字段 | 类型建议 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | ID | 是 | 记录主键 |
| `user_id` | FK | 是 | 冗余归属，便于权限和查询 |
| `pet_id` | FK | 是 | 所属宠物 |
| `record_type` | string enum | 是 | 通用或物种专属类型 |
| `title` | string(100) | 否 | 标题 |
| `content` | text | 否 | 文字内容 |
| `occurred_at` | timestamp | 是 | 实际发生时间 |
| `timezone_offset` | string | 是 | 创建时展示偏移，如 `+08:00` |
| `structured_data` | JSON / typed object | 是 | 类型对应的结构化字段，默认 `{}` |
| `source_reminder_occurrence_id` | FK | 否 | 来源提醒发生项 |
| `schema_version` | string | 是 | 记录结构版本 |
| `version` | integer | 是 | 乐观锁 |
| `created_at` | timestamp | 是 | 创建时间 |
| `updated_at` | timestamp | 是 | 更新时间 |
| `deleted_at` | timestamp | 否 | 软删除时间 |

约束：

- `user_id` 必须与 `pet.user_id` 一致；
- `record_type` 必须在对应物种规则的允许列表中，通用类型对所有大类开放；
- 日常记录要求 `content` 或至少一张有效 / 上传中图片；
- 结构化数据按记录类型 schema 校验；
- 时间轴按 `occurred_at DESC, id DESC` 排序。

### 6.2 结构化数据示例

体重：

```json
{
  "value": 4.65,
  "unit": "kg",
  "normalized_grams": 4650
}
```

疫苗：

```json
{
  "vaccine_name": "示例疫苗名称",
  "batch_number": null,
  "clinic_name": null,
  "next_due_date": "2027-07-24"
}
```

用药：

```json
{
  "medication_name": "药物名称",
  "dose_value": 0.5,
  "dose_unit": "ml",
  "frequency_text": "遵医嘱",
  "course_start_date": "2026-07-24",
  "course_end_date": null
}
```

水质：

```json
{
  "temperature_c": 25.2,
  "ph": 7.0,
  "ammonia_mg_l": 0,
  "nitrite_mg_l": 0,
  "nitrate_mg_l": 15,
  "salinity_ppt": null
}
```

不同记录类型的完整允许字段见 `SPECIES_RULES.md`，实际接口 schema 在开发阶段生成并版本化。

## 7. 图片

### 7.1 `image_assets`

| 字段 | 类型建议 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | ID | 是 | 图片主键 |
| `owner_user_id` | FK | 否 | 用户私有图片必填；公共攻略图可为空 |
| `storage_scope` | enum | 是 | `private_user`、`public_guide` |
| `storage_key` | string | 是 | 对象存储键，不直接保存长期公开 URL |
| `thumbnail_key` | string | 否 | 缩略图键 |
| `mime_type` | string | 是 | 允许的图片格式 |
| `width` | integer | 否 | 像素宽 |
| `height` | integer | 否 | 像素高 |
| `byte_size` | integer | 否 | 文件大小 |
| `checksum` | string | 否 | 完整性 / 去重参考 |
| `upload_status` | enum | 是 | `pending`、`uploading`、`ready`、`failed` |
| `moderation_status` | enum | 否 | 公共内容或合规需要时使用 |
| `created_at` | timestamp | 是 | 创建时间 |
| `deleted_at` | timestamp | 否 | 软删除时间 |

### 7.2 业务关联

`record_images`：

| 字段 | 说明 |
| --- | --- |
| `record_id` | 记录 ID |
| `image_id` | 图片 ID |
| `sort_order` | 显示顺序 |
| `caption` | 可选说明 |

`guide_images`：

| 字段 | 说明 |
| --- | --- |
| `guide_id` | 攻略 ID |
| `image_id` | 图片 ID |
| `role` | `cover` 或 `body` |
| `sort_order` | 顺序 |
| `alt_text` | 无障碍替代文本 |
| `caption` | 图片说明 / 来源 |

头像直接由 `pets.avatar_image_id` 引用。删除记录时，只有在确认图片未被头像或其他对象引用后，才能进入实际清理队列。

访问规则：

- 私有图片通过短期签名地址访问；
- 用户只能获取自己拥有宠物关联的私有图片；
- 攻略图片可以走公共 CDN，但需使用权明确；
- EXIF 中的位置等敏感信息应在上传处理时移除。

## 8. 提醒

### 8.1 `reminders`

`reminders` 表示提醒计划或规则，不表示每一次完成。

| 字段 | 类型建议 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | ID | 是 | 提醒规则主键 |
| `user_id` | FK | 是 | 所属用户 |
| `pet_id` | FK | 是 | 所属宠物 |
| `reminder_type` | enum | 是 | 提醒类型 |
| `title` | string(100) | 是 | 标题 |
| `notes` | text | 否 | 说明 |
| `schedule_kind` | enum | 是 | `once`、`daily`、`weekly`、`monthly`、`interval_days` |
| `schedule_rule` | JSON | 是 | 规则详情 |
| `timezone` | IANA timezone | 是 | 计算到期时间所用时区 |
| `start_at` | timestamp | 是 | 首次生效时间 |
| `end_at` | timestamp | 否 | 可选结束时间 |
| `next_due_at` | timestamp | 否 | 下一次到期时间缓存 |
| `is_enabled` | boolean | 是 | 是否启用 |
| `notification_enabled` | boolean | 是 | 是否尝试系统通知 |
| `version` | integer | 是 | 乐观锁 |
| `created_at` | timestamp | 是 | 创建时间 |
| `updated_at` | timestamp | 是 | 更新时间 |
| `deleted_at` | timestamp | 否 | 软删除时间 |

规则示例：

```json
{
  "schedule_kind": "interval_days",
  "schedule_rule": {
    "interval": 30,
    "anchor_local_time": "09:00"
  }
}
```

### 8.2 `reminder_occurrences`

> 本地 D2 Schema v2 不新增 `reminder_occurrences`；Reminder 是规则，具体执行实例直接由 `CareTask` 承载。该表保留为后续云端、通知和复杂发生项模型，不能写成 D2 已实现。

`reminder_occurrences` 表示某次具体待办和完成历史。

| 字段 | 类型建议 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | ID | 是 | 发生项主键 |
| `reminder_id` | FK | 是 | 来源规则 |
| `user_id` | FK | 是 | 所属用户 |
| `pet_id` | FK | 是 | 所属宠物 |
| `due_at` | timestamp | 是 | 本次到期时间 |
| `status` | enum | 是 | `pending`、`completed`、`skipped`、`cancelled` |
| `completed_at` | timestamp | 否 | 完成时间 |
| `completion_notes` | text | 否 | 完成说明 |
| `notification_job_id` | string | 否 | 外部通知调度标识 |
| `created_at` | timestamp | 是 | 创建时间 |
| `updated_at` | timestamp | 是 | 更新时间 |

约束：

- `(reminder_id, due_at)` 唯一，防止重复生成；
- 完成重复提醒时，使用幂等操作更新当前发生项并生成下一项；
- 修改规则不修改已完成发生项；
- 删除宠物时关闭未来发生项和外部通知；
- 逾期是 `status = pending AND due_at < now` 的派生状态，不需要单独持久化。

## 9. 攻略

### 9.1 `guides`

| 字段 | 类型建议 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | ID | 是 | 攻略主键 |
| `slug` | string | 是 | 稳定标识 |
| `title` | string(150) | 是 | 标题 |
| `summary` | string(300) | 是 | 摘要 |
| `content_format` | enum | 是 | MVP 固定 `rich_text_image` |
| `content_body` | rich text / structured JSON | 是 | 只允许安全文字与图片节点 |
| `status` | enum | 是 | `draft`、`review`、`published`、`archived` |
| `risk_level` | enum | 是 | `general`、`health`、`high_risk` |
| `source_text` | text | 否 | 来源说明 |
| `reviewed_by` | string / FK | 否 | 审核人或审核记录 |
| `reviewed_at` | timestamp | 否 | 审核时间 |
| `published_at` | timestamp | 否 | 发布时间 |
| `updated_at` | timestamp | 是 | 更新时间 |

`content_body` 必须经白名单渲染，禁止脚本、视频、iframe 和任意外部嵌入。

### 9.2 `guide_species`

| 字段 | 说明 |
| --- | --- |
| `guide_id` | 攻略 ID |
| `species_code` | 明确大类（包括 `other`）或 `all` |
| `custom_species_key` | 可选；仅在内容有可靠依据适用于某个自定义物种时使用 |
| `breed_codes` | 可选品种代码集合；建议实际实现为关联表 |
| `life_stage_codes` | 可选生命阶段 |
| `environment_tags` | 如室内、淡水、热带等 |
| `match_weight` | 同候选集内排序权重 |

规则：

- `all` 表示全物种通用；
- 指定大类的攻略只进入该大类候选集；
- `other` 默认只匹配具有相同 `custom_species_key` 的内容；没有可靠匹配时展示通用建档与求助提示；
- 品种、阶段和环境标签用于次级排序或更细筛选；
- 一个攻略可适用于多个大类，但必须显式关联。

### 9.3 `guide_categories`

| 字段 | 说明 |
| --- | --- |
| `id` | 分类主键 |
| `code` | 稳定分类代码 |
| `name` | 展示名称 |
| `species_code` | 特定大类或 `all` |
| `sort_order` | 顺序 |
| `is_active` | 是否启用 |

`guide_category_links(guide_id, category_id)` 建立多对多关系。

## 10. 品种与规则配置

### 10.1 `breed_catalog`

| 字段 | 说明 |
| --- | --- |
| `code` | 稳定品种代码 |
| `species_code` | 所属大类 |
| `name_zh_cn` | 中文名 |
| `aliases` | 搜索别名 |
| `is_active` | 是否可选 |
| `sort_order` | 排序 |

用户选择“其他 / 不确定”时不强行新增全局品种，只写入 `breed_name_custom`。

### 10.2 规则包

规则可以来自服务端配置或随 App 内置，逻辑结构至少包括：

```json
{
  "species_code": "bird",
  "version": "bird@1",
  "profile_fields": [],
  "record_types": [],
  "reminder_templates": [],
  "guide_categories": [],
  "quick_actions": []
}
```

要求：

- 配置发布带版本号；
- 客户端保留最后一个可用版本；
- 新字段默认向后兼容；
- 未知字段不得导致整个宠物档案无法打开；
- 规则内容只决定可用能力，不绕过服务端权限和数据校验。

## 11. API 数据边界建议

### 11.1 当前宠物

`current_pet_id` 是用户偏好，不应作为宠物级 API 的隐式唯一参数。推荐：

- 页面请求显式携带 `pet_id`；
- 服务端验证 `pet_id` 的所有权；
- `current_pet_id` 仅用于恢复默认上下文；
- 写操作响应返回实际 `pet_id`，客户端据此校验。

### 11.2 幂等与并发

- 创建宠物、记录、提醒和完成提醒支持幂等键；
- 编辑使用 `version` 或 `updated_at` 进行乐观锁；
- 图片上传创建预签名任务，完成时校验所有者和校验和；
- 重复提醒发生项使用唯一约束避免并发重复生成。

### 11.3 分页

- 时间轴、记录、提醒历史和攻略列表使用游标分页；
- 游标包含稳定排序字段，不使用易漂移的页码；
- 月历使用日期区间聚合接口，避免下载整月全部正文和原图。

## 12. 索引建议

至少考虑：

- `pets(user_id, deleted_at, last_used_at DESC)`；
- `pet_records(pet_id, occurred_at DESC, id DESC)`；
- `pet_records(pet_id, record_type, occurred_at DESC)`；
- `reminder_occurrences(pet_id, status, due_at)`；
- `reminders(pet_id, is_enabled, next_due_at)`；
- `image_assets(owner_user_id, upload_status, created_at)`；
- `guides(status, published_at DESC)`；
- `guide_species(species_code, guide_id)`；
- `guide_category_links(category_id, guide_id)`。

## 13. 删除与保留策略

| 对象 | 用户操作 | 数据策略 |
| --- | --- | --- |
| 宠物 | 删除 | 软删除，停止未来提醒，隐藏全部关联数据 |
| 记录 | 删除 | 软删除，日历和时间轴立即隐藏 |
| 提醒 | 删除 | 软删除规则，取消未来发生项，保留已完成历史 |
| 图片 | 移除 | 解除业务关联；无引用后进入延迟清理 |
| 攻略 | 下线 | 状态改为 `archived`，客户端不可见 |
| 账号 | 注销 | 进入待删除状态，按法规与保留策略执行 |

生产前必须明确软删除保留天数、用户恢复入口、备份清理周期和法务要求。

## 14. 数据一致性验收

- 用户 A 无法通过修改 ID 读取或写入用户 B 的宠物数据；
- 猫的记录不会出现在狗的首页、日历、档案或时间轴；
- 切换宠物后旧请求返回不能覆盖新宠物界面；
- 当前体重等于最近一条有效体重记录的标准化值；
- 修改记录发生时间会同步改变日历归属；
- 完成重复提醒只产生一个下一发生项；
- 删除宠物会停止其未来系统通知；
- 私有图片只能由所有者访问，攻略公共图不暴露用户存储路径；
- 攻略候选集满足“大类精确匹配或 all”，不跨类泄漏；
- JSON 扩展字段必须通过对应版本 schema 校验。

## 15. 未来照护、协作、健康、内容与反馈模型

本节固化第二阶段及以后所需的逻辑模型，不代表当前原型已经实现。物理表名可采用下述蛇形复数形式，Dart 或领域层模型使用标题中的 PascalCase 名称。

设计边界：

- 照护计划、实际完成和业务记录必须分离，避免“勾选任务”等同于伪造记录；
- 协作者必须使用自己的账号和身份，不允许共享账号密码；
- 每次任务完成必须保留执行人、实际完成时间和写入时间；
- 健康异常是独立业务对象，不应只埋在普通日记正文中；
- 食物安全结论必须按物种建立，未知物种不得继承其他物种结论；
- 就医摘要只整理用户或医疗机构提供的材料，不生成诊断；
- 攻略和安全知识必须能追溯来源、版本、审核及更新时间。

### 15.1 未来关系概览

```mermaid
erDiagram
    USER ||--o{ CAREGIVER : joins
    USER ||--o{ CAREGIVER_PERMISSION : grants
    PET ||--o{ CAREGIVER_PERMISSION : scoped_to
    CAREGIVER ||--o{ CAREGIVER_PERMISSION : receives

    PET ||--o{ CARE_TASK : has
    PET_REMINDER o|--o{ CARE_TASK : generates
    CAREGIVER o|--o{ CARE_TASK : assigned
    CARE_TASK ||--o{ CARE_COMPLETION : completed_as
    CAREGIVER ||--o{ CARE_COMPLETION : performs
    CARE_COMPLETION o|--o| PET_RECORD : creates_or_links

    USER ||--o{ EXPENSE_ENTRY : owns
    PET o|--o{ EXPENSE_ENTRY : incurs
    USER ||--o{ INVENTORY_ITEM : owns
    PET }o--o{ INVENTORY_ITEM : uses

    PET ||--o{ HEALTH_EVENT : has
    HEALTH_EVENT }o--o{ PET_RECORD : evidenced_by
    HEALTH_EVENT o|--o{ MEDICATION_COURSE : relates
    PET ||--o{ MEDICATION_COURSE : receives
    PET ||--o{ MEDICAL_SUMMARY : has
    HEALTH_EVENT }o--o{ MEDICAL_SUMMARY : summarized_in

    CONTENT_SOURCE }o--o{ GUIDE_ARTICLE : supports
    CONTENT_SOURCE }o--o{ SAFETY_KNOWLEDGE_ENTRY : supports
    GUIDE_ARTICLE ||--o{ CONTENT_CORRECTION : corrected_by
    SAFETY_KNOWLEDGE_ENTRY ||--o{ CONTENT_CORRECTION : corrected_by

    USER o|--o{ FEEDBACK_ITEM : submits
```

图中的 `PET_REMINDER` 对应现有 `reminders`，`GUIDE_ARTICLE` 对应现有 `guides`，`PET_RECORD` 对应现有 `pet_records`。

### 15.2 `Caregiver` / `caregivers`

`Caregiver` 表示一个可审计的照护参与者，而不是一组共享凭据。宠物主人也应拥有自己的照护者记录，便于用统一方式记录执行人。

| 字段 | 说明 |
| --- | --- |
| `id` | 照护者关系主键 |
| `owner_user_id` | 邀请或管理此关系的宠物主人 |
| `linked_user_id` | 接受邀请后关联的独立 `User`；待接受邀请时可空 |
| `display_name` | 在该照护关系中的显示名 |
| `role` | `owner`、`family`、`temporary` |
| `status` | `invited`、`active`、`suspended`、`revoked`、`expired` |
| `invited_at` | 邀请时间 |
| `accepted_at` | 接受时间 |
| `valid_from` / `valid_until` | 临时照护有效期 |
| `created_at` / `updated_at` | 审计时间 |

约束：

- `active` 的非主人照护者必须关联自己的 `linked_user_id`；
- 不保存或传播主人密码，也不提供“共享登录”入口；
- 关系撤销后停止新操作权限，但历史完成记录保留当时的执行人快照；
- 邀请联系方式属于敏感数据，令牌只保存不可逆摘要并设置有效期。

### 15.3 `CaregiverPermission` / `caregiver_permissions`

权限必须按宠物、能力和有效期最小化授予，不能仅依赖前端隐藏按钮。

| 字段 | 说明 |
| --- | --- |
| `id` | 权限主键 |
| `caregiver_id` | 被授权的 `Caregiver` |
| `pet_id` | 授权范围内的 `Pet` |
| `granted_by_user_id` | 授权的主人 `User` |
| `scope_code` | 如 `task.complete`、`record.create`、`health.view`、`medication.complete`、`photo.add` |
| `access_level` | `view`、`operate`、`manage` |
| `valid_from` / `valid_until` | 权限有效期 |
| `revoked_at` / `revoked_by_user_id` | 撤销审计 |
| `created_at` / `updated_at` | 审计时间 |

建议唯一约束为 `(caregiver_id, pet_id, scope_code, valid_from)`。服务端每次读写都校验 `status`、有效期和对应范围；用药完成权限应独立授权。

### 15.4 `CareTask` / `care_tasks`

`CareTask` 是“某只宠物在某一时间应完成的一次照护”，可以来自重复提醒、单次计划或用户手动创建。

| 字段 | 说明 |
| --- | --- |
| `id` | 任务主键 |
| `owner_user_id` | 宠物主人 |
| `pet_id` | 所属 `Pet` |
| `source_reminder_id` | 可选，来源 `PetReminder` / `reminders` |
| `source_occurrence_id` | 可选，来源 `reminder_occurrences` |
| `task_type` | 稳定类型，如喂食、换水、用药或自定义 |
| `title` / `instructions` | 展示标题与执行说明 |
| `scheduled_for` | 计划执行时间 |
| `window_starts_at` / `window_ends_at` | 可接受执行窗口 |
| `assigned_caregiver_id` | 可选，指定执行人 |
| `status` | `pending`、`completed`、`skipped`、`overdue`、`cancelled` |
| `risk_level` | `low`、`medium`、`high` |
| `species_rule_version` | 生成任务时使用的物种规则版本 |
| `next_task_id` | 可选，已生成的下一任务 |
| `created_at` / `updated_at` | 审计时间 |

约束与关系：

- 每个重复发生项最多生成一个有效任务，建议 `source_occurrence_id` 唯一；
- 任务必须显式携带 `pet_id`，不能只依赖“当前宠物”上下文；
- `PetReminder` 是计划规则，`CareTask` 是可执行实例；
- 标记完成必须通过 `CareCompletion`，不能仅直接改写状态；
- 物种规则影响模板和安全提示，但不替用户自动决定医疗行为。

### 15.5 `CareCompletion` / `care_completions`

`CareCompletion` 是不可静默覆盖的完成证据。面向未来云端的纠错场景可以通过显式修订链保存多个版本；本地 D2 Schema v2 收敛为每个 `CareTask` 最多一条 Completion、每个非空 `linked_record_id` 最多被一条 Completion 引用，纠错、撤销和 `supersedes_completion_id` 不进入 v2。本地执行人使用保存在 metadata 的 `localActorId`，不冒充 User 或 Caregiver 主键。

| 字段 | 说明 |
| --- | --- |
| `id` | 完成记录主键 |
| `care_task_id` | 对应 `CareTask` |
| `pet_id` | 冗余保存并校验所属 `Pet` |
| `performed_by_caregiver_id` | 实际执行的 `Caregiver` |
| `performed_by_user_id` | 当时登录的独立 `User` |
| `performed_at` | 用户确认的实际完成时间 |
| `recorded_at` | 系统接收并落库时间 |
| `result_code` | `done`、`partial`、`not_done` |
| `quantity` / `unit` | 可选，食量、药量等结构化结果 |
| `note` | 可选备注 |
| `linked_pet_record_id` | 可选，关联或生成的 `PetRecord` |
| `idempotency_key` | 客户端幂等键 |
| `supersedes_completion_id` | 可选，纠错时指向旧版本 |
| `created_at` | 创建时间 |

高风险操作至少显示最近完成者与完成时间；在物种和任务类型配置的防重复窗口内再次提交时必须警告。用药等高风险任务不能被离线重复提交静默合并。

### 15.6 `ExpenseEntry` / `expense_entries`

| 字段 | 说明 |
| --- | --- |
| `id` | 支出主键 |
| `owner_user_id` | 数据所有者 `User` |
| `pet_id` | 可选，直接归属的 `Pet`；家庭共享支出可空 |
| `created_by_caregiver_id` | 可选，录入人 |
| `category_code` | 食品、医疗、用品、服务、保险、自定义等 |
| `amount_minor` | 最小货币单位整数，避免浮点误差 |
| `currency_code` | ISO 4217 货币代码 |
| `occurred_at` | 支出发生时间 |
| `merchant_name` | 可选商家名 |
| `note` | 可选说明 |
| `receipt_image_id` | 可选票据图片 |
| `created_at` / `updated_at` / `deleted_at` | 生命周期时间 |

多宠物共享支出通过 `expense_pet_links(expense_id, pet_id, allocation_minor)` 分摊；第一版可只支持单宠物或“家庭共用”，但结构预留扩展。

### 15.7 `InventoryItem` / `inventory_items`

| 字段 | 说明 |
| --- | --- |
| `id` | 库存主键 |
| `owner_user_id` | 数据所有者 `User` |
| `name` | 用品名称 |
| `category_code` | 食品、药品、耗材、清洁用品等 |
| `quantity` / `unit` | 当前数量与单位 |
| `opened_at` | 可选开封时间 |
| `expires_at` | 可选保质期 |
| `low_stock_threshold` | 可选补货阈值 |
| `linked_medication_course_id` | 可选关联 `MedicationCourse` |
| `note` | 备注 |
| `created_at` / `updated_at` / `deleted_at` | 生命周期时间 |

适用宠物通过 `inventory_pet_links(inventory_item_id, pet_id)` 建立多对多关系。系统可提示低库存或临期，但不得根据库存自动修改用药剂量或疗程。

### 15.8 `SafetyKnowledgeEntry` / `safety_knowledge_entries`

每条食物或环境安全结论必须针对一个明确物种；同一对象在不同物种下可有不同结论。

| 字段 | 说明 |
| --- | --- |
| `id` | 安全知识主键 |
| `subject_type` | `food`、`plant`、`material`、`environment` |
| `canonical_name` | 标准名称 |
| `aliases` | 检索别名 |
| `species_code` | 必填目标物种 |
| `custom_species_key` | `species_code=other` 时的稳定自定义物种键 |
| `life_stage_codes` | 适用生命阶段 |
| `verdict` | `safe`、`caution`、`unsafe`、`unknown` |
| `risk_level` | `low`、`medium`、`high`、`emergency` |
| `summary` / `risk_detail` | 结论摘要和风险说明 |
| `action_guidance` | 误食或暴露后的非诊断性行动建议 |
| `status` | `draft`、`review`、`published`、`archived` |
| `reviewed_by` / `reviewed_at` | 审核信息 |
| `last_verified_at` / `next_review_at` | 内容时效 |
| `created_at` / `updated_at` | 审计时间 |

来源通过 `safety_entry_source_links(entry_id, content_source_id, claim_scope)` 关联 `ContentSource`。`all` 只允许用于有可靠证据证明跨物种通用的非安全性基础信息；食物安全结论默认禁止使用 `all`。

### 15.9 `HealthEvent` / `health_events`

`HealthEvent` 独立于普通 `PetRecord`，用于追踪异常、病程和处理状态；它可关联多条观察记录，但不能被一条日记替代。

| 字段 | 说明 |
| --- | --- |
| `id` | 健康事件主键 |
| `owner_user_id` | 宠物主人 |
| `pet_id` | 所属 `Pet` |
| `created_by_caregiver_id` | 首次报告人 |
| `event_type` | 症状、受伤、异常行为、检查异常等 |
| `title` / `description` | 事件标题与客观描述 |
| `severity` | `mild`、`moderate`、`severe`、`emergency` |
| `observed_at` | 首次观察时间 |
| `status` | `open`、`monitoring`、`resolved`、`archived` |
| `resolved_at` | 可选解决时间 |
| `professional_advice_sought` | 是否已寻求专业意见 |
| `created_at` / `updated_at` / `deleted_at` | 生命周期时间 |

`health_event_record_links(health_event_id, pet_record_id, relation_type)` 关联体重、饮食、排泄、用药等 `PetRecord`；图片沿用现有 `image_assets` 关联表。删除普通日记不得级联删除健康事件。

### 15.10 `MedicationCourse` / `medication_courses`

| 字段 | 说明 |
| --- | --- |
| `id` | 疗程主键 |
| `owner_user_id` | 宠物主人 |
| `pet_id` | 用药宠物 |
| `health_event_id` | 可选关联 `HealthEvent` |
| `medicine_name` | 药品名称 |
| `dose_text` | 原样记录的剂量说明，不由系统推算 |
| `route_code` | 口服、外用、滴眼等 |
| `frequency_text` | 原样记录的频率 |
| `starts_at` / `ends_at` | 计划疗程范围 |
| `instruction_source` | 兽医、药品说明、用户自录等 |
| `prescriber_or_facility` | 可选开具者或机构 |
| `status` | `planned`、`active`、`paused`、`completed`、`stopped` |
| `stop_reason` | 暂停或终止原因 |
| `created_by_caregiver_id` | 录入人 |
| `created_at` / `updated_at` | 审计时间 |

疗程可生成多个 `CareTask`，每次服药由 `CareCompletion` 记录执行人和时间，并可关联 `PetRecord(record_type=medication)`。系统不得自行诊断、开药、计算剂量或延长疗程；任何变化都要求用户明确确认并保留来源。

### 15.11 `MedicalSummary` / `medical_summaries`

`MedicalSummary` 只整理用户选择的记录和资料，用于就医沟通；不是病历诊断结果，也不能替代兽医。

| 字段 | 说明 |
| --- | --- |
| `id` | 摘要主键 |
| `owner_user_id` | 宠物主人 |
| `pet_id` | 所属 `Pet` |
| `title` | 摘要标题 |
| `period_start` / `period_end` | 覆盖时间范围 |
| `summary_text` | 整理后的事实摘要 |
| `reported_diagnosis_text` | 可选，仅原样转录用户或机构提供的诊断 |
| `generation_method` | `manual`、`template_assisted`、`imported` |
| `created_by_caregiver_id` | 创建人 |
| `user_confirmed_at` | 用户确认内容的时间 |
| `disclaimer_version` | 展示的非诊断声明版本 |
| `created_at` / `updated_at` | 审计时间 |

通过以下关联表限定证据范围：

- `medical_summary_record_links(summary_id, pet_record_id)`；
- `medical_summary_health_event_links(summary_id, health_event_id)`；
- `medical_summary_course_links(summary_id, medication_course_id)`；
- `medical_summary_image_links(summary_id, image_asset_id)`。

摘要不得把推测写成确诊，不得自动生成治疗建议；导出前必须让用户预览并确认。

### 15.12 `ContentSource` / `content_sources`

| 字段 | 说明 |
| --- | --- |
| `id` | 来源主键 |
| `source_type` | 指南、论文、机构网页、书籍、法规、用户提供资料等 |
| `title` | 来源标题 |
| `author_or_rightsholder` | 作者或权利人 |
| `publisher` | 发布机构 |
| `canonical_url` | 可选规范链接 |
| `published_at` / `retrieved_at` | 发布和获取时间 |
| `version_or_edition` | 版本或版次 |
| `license_name` | 许可证或授权依据 |
| `commercial_use_allowed` | 是否允许商业使用 |
| `attribution_required` | 是否要求署名 |
| `modification_allowed` | 是否允许修改 |
| `rights_note` | 权利范围说明 |
| `last_verified_at` | 最近核验时间 |
| `archived_snapshot_ref` | 可选合规存档引用，不直接公开原文 |
| `created_at` / `updated_at` | 审计时间 |

`guide_content_source_links(guide_article_id, content_source_id, claim_scope)` 将 `GuideArticle` 与来源关联。所有公开攻略和安全结论至少关联一个有效来源；来源变更不会抹去旧版本的引用记录。

### 15.13 `ContentCorrection` / `content_corrections`

| 字段 | 说明 |
| --- | --- |
| `id` | 纠错主键 |
| `target_type` | `guide_article` 或 `safety_knowledge_entry` |
| `target_id` | 被纠错内容 ID |
| `reporter_user_id` | 可选报告人 `User` |
| `issue_type` | 事实、时效、物种适用性、风险、版权、其他 |
| `description` | 问题描述 |
| `evidence_source_id` | 可选支持证据 `ContentSource` |
| `status` | `submitted`、`triaged`、`reviewing`、`accepted`、`rejected`、`published` |
| `risk_level` | 纠错风险级别 |
| `reviewer_identity` / `reviewed_at` | 审核人和时间 |
| `resolution_note` | 处理结论 |
| `published_revision` | 修正后内容版本 |
| `created_at` / `updated_at` | 审计时间 |

高风险纠错进入优先审核，可先下线相关内容；被拒绝的纠错也保留内部审计记录，不公开报告人的敏感信息。

### 15.14 `FeedbackItem` / `feedback_items`

| 字段 | 说明 |
| --- | --- |
| `id` | 反馈主键 |
| `user_id` | 可选，登录用户 |
| `category_code` | 功能、故障、内容、安全、隐私、其他 |
| `subject` / `description` | 主题与描述 |
| `app_version` / `platform` | 用户授权收集的诊断上下文 |
| `diagnostic_consent` | 是否同意附带诊断信息 |
| `diagnostic_payload_ref` | 可选最小化诊断数据引用 |
| `contact_consent` | 是否同意联系 |
| `contact_channel` | 经同意后保存的联系渠道 |
| `status` | `submitted`、`triaged`、`in_progress`、`resolved`、`closed` |
| `assigned_to` | 内部处理人 |
| `resolution_note` | 处理说明 |
| `created_at` / `updated_at` / `resolved_at` | 生命周期时间 |

诊断信息默认不上传，必须单独说明内容并取得授权；反馈正文进入展示或日志前做敏感信息和密钥过滤。第二版可向用户展示处理状态。

### 15.15 与现有核心模型的关系

| 未来模型 | `User` | `Pet` | `PetRecord` | `PetReminder` | `GuideArticle` |
| --- | --- | --- | --- | --- | --- |
| `Caregiver` | 主人邀请，成员关联独立账号 | 通过权限表获得指定宠物范围 | 作为创建或完成执行人 | 可按权限操作 | 无直接关系 |
| `CaregiverPermission` | 记录授权人与被授权账号 | 每条权限只作用于指定宠物 | 控制查看或创建 | 控制查看、完成或管理 | 无直接关系 |
| `CareTask` | 由主人拥有 | 必须属于一只宠物 | 完成后可生成或关联 | 可由提醒发生项生成 | 无直接关系 |
| `CareCompletion` | 记录实际登录用户 | 冗余校验同一宠物 | 可关联完成证据 | 通过任务追溯提醒 | 无直接关系 |
| `ExpenseEntry` | 用户拥有 | 单宠物或家庭共享分摊 | 可从医疗记录引用，但不强绑定 | 无直接关系 | 无直接关系 |
| `InventoryItem` | 用户拥有 | 可供一只或多只宠物使用 | 可由消耗记录引用 | 可支持补货提醒 | 无直接关系 |
| `SafetyKnowledgeEntry` | 用户只读或提交纠错 | 通过物种规则作用于宠物 | 可作为暴露事件的知识引用 | 可触发用户主动创建后续任务，不自动诊断 | 可被攻略引用或独立展示 |
| `HealthEvent` | 用户拥有，照护者按权限访问 | 必须属于一只宠物 | 多对多关联证据记录 | 可创建复查提醒 | 只可引用通用知识，不将攻略当诊断 |
| `MedicationCourse` | 用户拥有，照护者按权限执行 | 必须属于一只宠物 | 每次用药可关联记录 | 可生成用药任务和提醒 | 不以攻略替代处方 |
| `MedicalSummary` | 用户创建并确认 | 必须属于一只宠物 | 选择性汇总 | 可包含提醒完成事实 | 不引用攻略生成诊断 |
| `ContentSource` | 后台编辑和审核身份可审计 | 通过物种适用性间接关联 | 无直接关系 | 无直接关系 | 多对多提供来源 |
| `ContentCorrection` | 用户可提交，审核人可追踪 | 通过目标内容物种间接关联 | 无直接关系 | 无直接关系 | 可针对攻略纠错 |
| `FeedbackItem` | 可关联提交用户 | 可在用户主动选择时带宠物上下文 | 仅在明确同意后引用诊断信息 | 无直接关系 | 内容类反馈可转为纠错流程 |

### 15.16 索引、约束与审计补充

至少考虑：

- `care_tasks(pet_id, status, scheduled_for)`；
- `care_tasks(assigned_caregiver_id, status, scheduled_for)`；
- `care_completions(care_task_id, performed_at DESC)`；
- `care_completions(pet_id, performed_at DESC)`；
- `caregiver_permissions(caregiver_id, pet_id, scope_code, valid_until)`；
- `health_events(pet_id, status, observed_at DESC)`；
- `medication_courses(pet_id, status, starts_at DESC)`；
- `expense_entries(owner_user_id, occurred_at DESC)`；
- `inventory_items(owner_user_id, expires_at)`；
- `safety_knowledge_entries(species_code, canonical_name, status)`；
- `content_corrections(target_type, target_id, status)`；
- `feedback_items(user_id, status, created_at DESC)`。

关键一致性规则：

- `CareCompletion.pet_id` 必须与 `CareTask.pet_id` 相同；
- `CareCompletion.performed_by_user_id` 必须与当时有效的 `Caregiver.linked_user_id` 相同；
- 完成任务前验证照护者对该宠物和操作类型仍有权限；
- 任务完成、完成证据写入、关联记录和下一任务生成应在一个事务或可补偿工作流内完成；
- 下一任务通过来源发生项和幂等键保证只生成一次；
- `HealthEvent`、`MedicationCourse`、`MedicalSummary` 的修改保留版本或审计事件；
- `SafetyKnowledgeEntry` 发布时至少有一个有效 `ContentSource`，并校验物种、风险和复核时间；
- `GuideArticle` 和安全知识下线后保留历史引用，不继续进入用户候选集；
- 联系方式、诊断信息和医疗图片采用最小权限、加密存储和访问审计；
- 删除账号、宠物或协作者关系时，按隐私保留策略解除访问，同时保留法定或用户授权范围内的必要审计。

### 15.17 未来模型验收要点

- 两名家庭成员分别登录，完成记录能准确显示不同执行人和完成时间；
- 临时照护者过期后无法读取或完成新任务，历史完成证据仍可追踪；
- 同一用药任务在防重复窗口内第二次提交会看到明确警告；
- 健康异常可独立创建，并可关联后续体重、饮食、用药、病历和图片；
- 猫的食物安全结论不会被默认展示为鸟类、水族或自定义物种结论；
- 就医摘要只包含用户选择和确认的事实，不输出自动诊断或处方；
- 攻略和安全知识可以追溯到来源、审核人、内容版本和最近核验时间；
- 反馈诊断信息未授权时不会收集或上传；
- 所有协作写操作均可回答“谁、何时、对哪只宠物、做了什么”。
