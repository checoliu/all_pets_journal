# 统一 REST API v1 契约

> 文档状态：规划草案
> 基础路径：`/api/v1`
> 实施状态：尚未提供任何线上接口

## 1. 已决定的协议规则

- HTTPS + JSON，字符集 UTF-8；小程序正式环境只连接已登记的合法 HTTPS 域名。
- 登录后接口使用 `Authorization: Bearer <access-token>`。本文中的占位符不是密钥示例。
- 所有服务端时间使用 RFC 3339 UTC，例如 `2026-08-05T08:30:00Z`；计划规则另带 IANA `timezone`。
- 创建、更新、删除和业务命令携带 `Idempotency-Key` 请求头，并在请求体带同值 `operationId`。
- 可变资源返回 `version`。更新/删除携带 `expectedVersion`；版本不一致返回 `409 VERSION_CONFLICT`。
- 列表使用不透明游标 `cursor` 与 `limit`，不使用页码表达同步顺序。默认与最大限制由服务端配置并写入 OpenAPI。
- 客户端不得提交 `ownerId` 来扩大权限；家庭范围由 Token、路径资源和成员关系共同确定。

## 2. 响应与错误

### 2.1 成功包络

```json
{
  "data": {},
  "meta": {
    "requestId": "opaque-request-id",
    "nextCursor": null,
    "serverTime": "2026-08-05T08:30:00Z"
  }
}
```

单资源和命令响应的 `data` 是对象；列表为数组。`nextCursor` 只在分页接口出现。

### 2.2 错误包络

```json
{
  "error": {
    "code": "VERSION_CONFLICT",
    "message": "数据已在其他设备更新，请刷新后重试",
    "requestId": "opaque-request-id",
    "retryable": false,
    "details": {
      "entityType": "pet",
      "entityId": "uuid",
      "currentVersion": 4
    }
  }
}
```

错误 `message` 可安全展示但不包含数据库、Token、身份标识或健康正文。客户端只依据稳定 `code` 分支处理。

| HTTP | 代码示例 | 客户端行为 |
|---|---|---|
| 400 | `VALIDATION_FAILED`, `INVALID_TIME` | 修正输入，不自动重试 |
| 401 | `TOKEN_EXPIRED`, `SESSION_REVOKED` | 尝试一次刷新；失败后回登录/本地模式 |
| 403 | `HOUSEHOLD_ACCESS_DENIED`, `ACCOUNT_DISABLED` | 不重试，显示权限说明 |
| 404 | `PET_NOT_FOUND` | 本地标记缺失并触发增量同步 |
| 409 | `VERSION_CONFLICT`, `ALREADY_COMPLETED`, `IDEMPOTENCY_KEY_REUSED` | 进入冲突或重复操作流程 |
| 410 | `RESOURCE_DELETED` | 应用墓碑，不恢复旧编辑 |
| 413/415 | `FILE_TOO_LARGE`, `UNSUPPORTED_MEDIA_TYPE` | 重新选择文件 |
| 429 | `RATE_LIMITED` | 按 `Retry-After` 退避 |
| 500/503 | `INTERNAL_ERROR`, `SERVICE_UNAVAILABLE` | 保留 Outbox，指数退避 |

## 3. 通用权限、幂等、分页和版本标记

接口表使用以下缩写：

- **公开**：无需业务 Token，但仍限流。
- **用户**：有效用户会话。
- **家庭读/写**：有效 `household_members` 且角色具备读/写权限。
- **在线**：不允许离线队列代替即时完成，例如绑定身份和注销。
- **幂等 C/U/D**：创建/更新/删除必须提供 operationId；相同键和相同载荷重放返回原结果。
- **分页 C**：游标分页，排序键最后包含稳定 `id`。
- **V**：响应带 `version`；更新/删除要求 `expectedVersion`。

这些通用规则是下列每一个接口契约的一部分；表内只记录接口特有差异。

## 4. 认证与账号

| Method | Path | 请求体 | 响应 `data` | 权限 | 幂等/版本/时间 |
|---|---|---|---|---|---|
| POST | `/auth/wechat/login` | `code`, `deviceInstallationId`, `localModeSummary?` | `user`, `accessToken`, `accessTokenExpiresAt`, `refreshSession`, `localMigrationRequired` | 公开、限流 | code 单次消费；以服务端会话事务去重；时间 UTC |
| POST | `/auth/token/refresh` | `refreshToken`（移动/小程序）或安全 Cookie（Web） | 新 access token、轮换后的 refresh session | 有效 refresh session | 刷新令牌轮换；旧令牌重用触发会话撤销 |
| POST | `/auth/logout` | `deviceId`, `allDevices=false` | `revokedSessionCount` | 用户、在线 | 幂等 C；重复登出成功返回当前状态 |
| POST | `/auth/identities` | `provider`, provider 的一次性授权凭证, `operationId` | 已脱敏身份列表 | 用户、在线 | 幂等 C；服务端校验 provider 凭证 |
| DELETE | `/auth/identities/{identityId}` | `expectedVersion`, `operationId` | 剩余身份列表 | 用户、在线 | 幂等 D/V；不得解绑最后一种可登录身份 |
| POST | `/account/deletion-requests` | `scope=account`, `confirmation`, `operationId` | 删除请求及状态 | 用户、在线 | 幂等 C；创建 `deletion_requests` |
| DELETE | `/account/deletion-requests/{id}` | `expectedVersion`, `operationId` | 已取消请求 | 用户、在线 | 幂等 D/V；只允许在可取消状态执行 |

微信客户端只上传 `wx.login()` 得到的短期 code。服务端持有并调用微信换码凭据，客户端不能看到微信 `AppSecret` 或 `session_key`。

## 5. 宠物与用户偏好

| Method | Path | 请求体/查询 | 响应 `data` | 权限 | 幂等/分页/版本 |
|---|---|---|---|---|---|
| GET | `/pets` | `householdId?`, `cursor?`, `limit?`, `includeDeleted=false` | `Pet[]` | 家庭读 | 分页 C；每项 V |
| POST | `/pets` | 宠物资料、`householdId`, `operationId` | 新 `Pet` | 家庭写 | 幂等 C/V；客户端 UUID 可作为 `id` |
| GET | `/pets/{petId}` | 无 | `Pet` | 家庭读 | V；已删返回 410 |
| PATCH | `/pets/{petId}` | 变更字段、`expectedVersion`, `operationId` | 更新后的 `Pet` | 家庭写 | 幂等 U/V |
| DELETE | `/pets/{petId}` | `expectedVersion`, `operationId` | 删除墓碑 | 家庭写 | 幂等 D/V；只软删除 |
| GET | `/users/me/preferences` | 无 | `UserPreferences` | 用户 | V |
| PATCH | `/users/me/preferences` | `currentPetId?`, 重量单位等字段、`expectedVersion`, `operationId` | 更新后的偏好 | 用户 | 幂等 U/V；当前宠物需可访问 |

“切换当前宠物”是更新偏好，不改变其他家庭成员的当前宠物，也不把 petId 隐式写入 Token。

## 6. 记录

| Method | Path | 请求体/查询 | 响应 `data` | 权限 | 幂等/分页/版本/时间 |
|---|---|---|---|---|---|
| GET | `/pets/{petId}/records` | `from?`, `to?`, `types?`, `cursor?`, `limit?` | `PetRecord[]` | 家庭读 | 分页 C，按 `occurredAt desc,id desc`；时间 RFC 3339 |
| POST | `/pets/{petId}/records` | `id?`, `recordType`, `customTypeName?`, `title`, `content?`, `occurredAt`, 数值/单位, `mediaAssetIds?`, `operationId` | 新 `PetRecord` | 家庭写 | 幂等 C/V；允许离线 UUID；未来时间按类型校验 |
| GET | `/records/{recordId}` | 无 | `PetRecord` | 家庭读 | V |
| PATCH | `/records/{recordId}` | 可编辑字段、`expectedVersion`, `operationId` | 更新后的记录 | 家庭写 | 幂等 U/V |
| DELETE | `/records/{recordId}` | `expectedVersion`, `operationId` | 删除墓碑 | 家庭写 | 幂等 D/V |

记录正文、健康备注和图片签名 URL 不进入错误详情或访问日志。自定义类型保存为 `recordType=custom` + `customTypeName`。

## 7. 今日照护

| Method | Path | 请求体/查询 | 响应 `data` | 权限 | 幂等/分页/版本/时间 |
|---|---|---|---|---|---|
| GET | `/care/tasks/today` | `date`, `timezone`, `petId?`, `scope=current|all`, `cursor?`, `limit?` | `CareTask[]` 与计数 | 家庭读 | 分页 C；服务端返回计算窗口和 UTC 时间 |
| POST | `/care/tasks/{taskId}/complete` | `completedAt`, `note?`, `overrideReason?`, `expectedVersion`, `operationId` | `task`, `completion`, `linkedRecord?`, `nextTask?`, `duplicateWarning?` | 家庭写 | 幂等 C/U/V；单事务；普通完成唯一 |
| POST | `/care/tasks/{taskId}/skip` | `reason`, `expectedVersion`, `operationId` | `task`, `nextTask?` | 家庭写 | 幂等 U/V；不生成完成或伪记录 |
| GET | `/care/completions` | `petId?`, `from?`, `to?`, `cursor?`, `limit?` | 完成/跳过历史投影 | 家庭读 | 分页 C，按事件时间倒序 |

如果检测到喂食、用药、驱虫等产品级重复风险，服务端返回 `409 DUPLICATE_ACTION_WARNING`，包含上次完成时间、执行人显示信息和一次性 `overrideToken`。强制继续必须带 `overrideReason` 与该 Token；这些阈值不能描述为兽医标准。

## 8. 提醒

| Method | Path | 请求体/查询 | 响应 `data` | 权限 | 幂等/分页/版本/时间 |
|---|---|---|---|---|---|
| GET | `/reminders` | `petId?`, `enabled?`, `cursor?`, `limit?` | `Reminder[]` | 家庭读 | 分页 C；置顶、重要、计划时间排序 |
| POST | `/reminders` | `id?`, `petId`, `type`, `title`, `startAt`, `timezone`, `repeatRule`, 优先级字段, `operationId` | 新提醒与下一计划摘要 | 家庭写 | 幂等 C/V；允许离线建提醒，云通知待确认 |
| PATCH | `/reminders/{reminderId}` | 变更字段、`expectedVersion`, `operationId` | 更新提醒与调度摘要 | 家庭写 | 幂等 U/V；事务更新未来任务/通知 |
| DELETE | `/reminders/{reminderId}` | `expectedVersion`, `operationId` | 删除墓碑与取消数量 | 家庭写 | 幂等 D/V；不删除历史任务/完成 |

## 9. 同步与设备

### 9.1 上传本地操作

`POST /sync/operations:push`

```json
{
  "deviceId": "uuid",
  "operations": [
    {
      "operationId": "uuid",
      "entityType": "pet_record",
      "entityId": "uuid",
      "action": "create",
      "baseVersion": null,
      "clientOccurredAt": "2026-08-05T08:30:00Z",
      "payload": {}
    }
  ]
}
```

响应逐项返回 `applied`、`duplicate`、`conflict` 或 `rejected`，以及 `serverVersion`、安全的错误码和冲突快照摘要。整个批次不保证全成全败；一个需要原子性的业务命令必须作为单个操作在服务端事务中执行。权限：用户/家庭写。每个 operationId 独立幂等。

### 9.2 拉取变更

`GET /sync/changes?cursor={opaque}&limit={n}&householdId={uuid}`

响应包含按服务端 `changeSequence` 排序的实体快照或墓碑，以及新的不透明游标。只有客户端在 Drift 事务中成功应用整批数据后才能提交本地游标。权限：家庭读。分页：必须使用游标；时间 UTC；每项带版本。

### 9.3 设备

| Method | Path | 请求体 | 响应 | 权限与规则 |
|---|---|---|---|---|
| POST | `/devices` | `installationId`, `platform`, `appVersion`, `locale`, `timezone`, `pushToken?`, `operationId` | `Device` | 用户、在线、幂等 C/V；原始安装标识和 Token 受保护 |
| PATCH | `/devices/{deviceId}` | 可变字段、`expectedVersion`, `operationId` | 更新 `Device` | 本设备用户、幂等 U/V |
| DELETE | `/devices/{deviceId}` | `expectedVersion`, `operationId` | 撤销状态 | 本人或账号安全操作、幂等 D/V |

## 10. 媒体文件

| Method | Path | 请求体 | 响应 | 权限与规则 |
|---|---|---|---|---|
| POST | `/media/uploads` | `petId`, `recordId?`, `mimeType`, `byteSize`, `sha256`, `operationId` | `mediaAsset`, 短时上传 URL/表单、到期时间 | 家庭写、幂等 C；仅允许白名单类型/大小 |
| POST | `/media/{mediaId}/complete` | `sha256`, `byteSize`, `operationId`, `expectedVersion` | 已验证媒体元数据 | 家庭写、幂等 U/V；服务端检查对象、MIME 和校验和 |
| GET | `/media/{mediaId}/access` | 无 | 短时读取 URL 与到期时间 | 家庭读；不缓存到公共日志 |
| DELETE | `/media/{mediaId}` | `expectedVersion`, `operationId` | 删除墓碑 | 家庭写、幂等 D/V；对象异步安全清理 |

客户端不能自己拼接公开对象 URL，也不能把未完成上传的媒体 ID 绑定到正式记录。

## 11. 版本兼容

- URL 主版本为 `/api/v1`；兼容新增可选字段不升主版本，删除/改义/改变必填性才进入 v2。
- 响应可增加未知字段；客户端必须忽略未知字段，不能因新增字段崩溃。
- 枚举未知值映射为 `unknown` 并保留原始代码用于诊断，不自动套用猫狗规则。
- `repeatRule.schemaVersion`、媒体元数据和同步 operation payload 各自带子版本。
- 服务端在弃用字段前公布期限；当前尚未确定生产兼容窗口。

## 12. OpenAPI 与测试要求

### Backend P0 后实施

- OpenAPI 文档与 DTO 校验来自同一代码定义。
- 契约测试覆盖：未登录、跨家庭访问、版本冲突、幂等重放、墓碑、分页稳定性、UTC/时区边界。
- Flutter 与小程序各维护消费端契约测试；不得直接共享服务端数据库模型或 ORM 类型。
- 请求样例只使用虚构数据，不把 Token、微信 code、宠物健康正文或签名 URL写进快照。

## 13. 待决定

- API 正式域名与同源 Web Cookie 架构。
- 单批同步操作数、最大记录正文、文件大小、速率限制和游标保留窗口。
- Access Token/Refresh Token 有效期和多设备上限。
- 家庭邀请、所有权转移与管理员接口留到家庭协作阶段定义。
