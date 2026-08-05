# 云端后端总体架构

> 文档状态：规划草案
> 最近评审：2026-08-05
> 实施状态：尚未建设、尚未购买云服务、尚未部署

## 1. 结论

### 已决定

- 后端采用 **NestJS + TypeScript strict + PostgreSQL + Prisma ORM/Prisma Migrate 的模块化单体**，通过 `/api/v1` REST API 和 OpenAPI 同时服务 Flutter App、Flutter Web App、未来微信小程序与管理端。
- 后端建立为独立兄弟仓库 `all_pets_journal_backend`，不得放入 Flutter 仓库内部。
- 数据库优先使用中国大陆云厂商的托管 PostgreSQL；应用运行时、对象存储、日志与备份选择同一合规地域，减少跨境和链路不确定性。
- MVP 与正式生产版使用同一技术主干。MVP 不用一次性建设微服务、消息总线或多地域架构，通过模块边界、事务、幂等键和同步协议为扩展留口。
- PostgreSQL 是业务事实源；Flutter Drift 是离线工作副本和待同步操作队列，不是多人协作的共享后端。
- 宠物图片进入私有对象存储，数据库只保存元数据、对象键和授权关系。
- 微信登录换码只在服务端执行，微信 `AppSecret` 不进入任何客户端。

### 待决定

- 中国大陆运营主体、部署省市、云厂商与具体 PostgreSQL/对象存储规格；当前不锁定厂商或地域。
- 正式域名、ICP备案与 App/小程序备案主体。
- 生产数据保存期限、备份保留期与账号注销冷静期，须由产品、法律与运营共同确认。

### 暂不实施

- 微服务、Kafka、跨地域双活、GraphQL、远程推送、AI、社区、商城、在线兽医和家庭高级权限。
- 直接让客户端连接数据库或持有数据库管理员密钥。

## 2. 技术基线

| 层级 | 已决定方案 |
|---|---|
| 仓库 | 独立兄弟仓库 `all_pets_journal_backend` |
| 运行时 | NestJS + TypeScript strict |
| 架构 | 模块化单体；MVP 暂不采用微服务 |
| 数据库 | PostgreSQL 标准协议与 SQL 能力 |
| ORM/迁移 | Prisma ORM + Prisma Migrate；迁移 SQL 必须进入代码审查 |
| API | REST `/api/v1` + OpenAPI |
| 交付 | Docker 镜像、环境变量校验、健康检查 |
| 文件 | S3 兼容对象存储端口，具体厂商由适配器承接 |

选择 Prisma 的原因：对 PostgreSQL 关系模型支持成熟；生成类型安全客户端；Prisma Migrate 产生的 SQL 可审查；与 NestJS 的模块/Repository 边界清晰；测试夹具、迁移差异和类型变更便于后续 Codex 定向维护。业务层不得直接到处依赖 Prisma Client，应由基础设施层 Repository 封装。

## 3. 为什么选择这一主干

“万宠日记”包含家庭成员、宠物、提醒计划、任务实例、完成事实、健康记录与媒体之间的强关系。完成照护时还需要在一个原子事务中写入完成事实、更新任务、生成关联记录并安排下一任务。关系数据库、约束与事务比以客户端直连文档库为中心的模型更适合作为长期事实源。

自有 API 层同时解决四个问题：

1. Flutter、Web 与微信小程序共享相同业务语义，不共享 UI 或平台密钥。
2. 微信登录、权限、幂等、审计和数据删除在服务端统一执行。
3. 数据库、对象存储和云厂商可以替换，不让客户端绑定某个 BaaS SDK。
4. 现有 Drift 离线能力可以渐进迁移，不要求一次性改写全部页面。

## 4. 目标架构

```mermaid
flowchart LR
  F["Flutter iOS / Android"] --> A["REST API /api/v1"]
  W["Flutter Web App"] --> A
  M["微信小程序 独立前端"] --> A
  O["运营管理端 后续"] --> A
  A --> AU["身份与权限模块"]
  A --> PE["宠物与照护模块"]
  A --> SY["同步模块"]
  A --> ME["媒体模块"]
  PE --> PG["托管 PostgreSQL"]
  AU --> PG
  SY --> PG
  ME --> OS["私有对象存储"]
  PE --> WK["同代码库 Worker / Scheduler"]
  WK --> PG
  F <-->|"离线副本 + Outbox"| D["Drift"]
```

### 4.1 MVP 形态

- 一个 NestJS 部署单元，一个后台 Worker 部署单元，来自同一代码库。
- 一个托管 PostgreSQL 主实例；生产启用高可用、自动备份和恢复演练。
- 一个私有对象存储桶；客户端通过短时上传凭证或签名 URL 上传。
- 定时任务扫描将到期提醒并生成任务/通知计划；业务操作不依赖定时任务即时完成。
- OpenAPI 作为接口契约来源，客户端 DTO 由明确版本维护，不在本轮生成代码。

### 4.2 正式版演进

- 先纵向扩容和增加只读/监控能力；只有在真实容量或团队边界证明必要时才拆服务。
- 将通知、媒体处理等可重试工作放入队列；核心照护事务仍在 PostgreSQL 内完成。
- 家庭协作启用后，所有数据授权依据 `household_members`，不能只依赖 `owner_id`。

## 5. 候选方案比较

评分说明：高/中/低表示对本项目的适配度，不是供应商能力的绝对评价。费用为结构判断，具体金额在采购时重新核价。

| 维度 | Supabase 托管 | Firebase | CloudBase / 微信云开发 | NestJS + 托管 PostgreSQL |
|---|---|---|---|---|
| 1. 中国大陆网络可用性 | 中低：官方区域未列中国大陆，需专项实测 | 低：Firestore 区域未列中国大陆，链路风险高 | 高：中国大陆与微信生态优先 | 高：可选择中国大陆地域与自有域名 |
| 2. 微信小程序适配 | 中：走 REST/自建认证桥接 | 中低：需自定义认证桥接 | 高：原生 SDK 与微信身份打通 | 高：标准 HTTPS API，登录换码自控 |
| 3. Flutter App 适配 | 高：官方 Flutter 指南/SDK | 高：官方 Flutter 插件 | 中：Flutter 不是其原生优势入口 | 高：普通 HTTP 客户端，不绑定厂商 SDK |
| 4. 普通 Web API | 高：Data API/Functions | 高：SDK/Functions | 高：HTTP 服务/云托管 | 高：完整 REST/OpenAPI |
| 5. 微信登录服务端换码 | 中：需自建 Function/API | 中：需自定义 Token 服务 | 高：原生支持 | 高：独立 Auth 模块直连微信服务端 API |
| 6. 邮箱/手机/第三方扩展 | 高 | 高 | 高 | 高，但需要自行实现和运营短信/邮件 |
| 7. 关系型数据 | 高：完整 PostgreSQL | 中：Firestore 为文档库；SQL Connect 仍增加产品边界 | 中高：提供文档库与 MySQL，不是 PostgreSQL | 高：完整 PostgreSQL |
| 8. 数据事务 | 高：PostgreSQL | 中高：文档事务/批写有限制 | 中高：文档事务或 MySQL | 高：跨业务表事务可控 |
| 9. 行级权限/隔离 | 高：Postgres RLS | 中高：Security Rules | 中高：安全规则/服务端鉴权 | 高：服务端鉴权 + PostgreSQL RLS 防御纵深 |
| 10. 文件与图片 | 高：Storage + RLS | 高：Cloud Storage + Rules | 高：云存储 | 高：私有对象存储 + 签名 URL |
| 11. 实时更新 | 高：Realtime | 高：监听器 | 高：实时推送 | 中：按需增加 SSE/WebSocket，不是 MVP 必需 |
| 12. 离线同步 | 低：需自行设计 | 高：Firestore 客户端自带离线 | 中：客户端缓存仍需业务冲突设计 | 高：与既有 Drift 可定义明确 Outbox/冲突规则 |
| 13. 函数/定时任务 | 高：Edge Functions/数据库调度 | 高：Functions/Scheduler | 高：云函数/定时触发/云托管 | 高：Nest Worker + 云定时触发或队列 |
| 14. 隐私与删除 | 中高：能力齐全，跨境需评估 | 中：能力齐全，跨境与地域需评估 | 高：可在境内部署，仍需业务实现删除 | 高：数据位置、删除流程和审计可完全控制 |
| 15. 部署地区 | 海外 APAC 为主，无中国大陆官方区域 | 香港、台湾等，无中国大陆 Firestore 区域 | 中国大陆可选 | 中国大陆云地域可选 |
| 16. 备案/域名 | 海外托管不能消除面向大陆发布的备案判断 | 同左 | 与国内域名/小程序流程衔接较顺 | 需自行完成域名、ICP备案及 App/小程序备案 |
| 17. 锁定风险 | 中：Postgres 可迁移，Auth/Storage/API 有耦合 | 高：Firestore/Rules/SDK 耦合 | 高：云开发 SDK、身份和数据服务耦合 | 低中：框架/SQL 标准化，云基础设施可替换 |
| 18. 开发难度 | 低中 | 低中 | 小程序低，跨端统一中高 | 中高，但边界清晰且长期可控 |
| 19. 运维难度 | 低 | 低 | 低中 | 中；数据库采用托管服务可显著降低 |
| 20. 成本结构 | 免费层后按项目/计算/带宽/存储 | Spark 免费层 + Blaze 按量，读写计费需关注 | 套餐/资源点 + 超量按量 | API 计算、数据库、对象存储、流量分别计费，基线成本更明确但不为零 |
| 21. Codex 后续维护 | 中：平台配置与 SQL 并存 | 中：Rules、Functions、文档模型分散 | 中：平台约定多 | 高：TypeScript 模块、OpenAPI、SQL 迁移均可代码审查 |
| 22. MVP 到正式版 | 中高，但大陆与微信风险不消失 | 中，迁移关系模型成本较高 | 中高，适合微信但会影响多端中立性 | 高：同一主干渐进扩展 |

## 6. 推荐与不推荐结论

### MVP 推荐：NestJS + 托管 PostgreSQL

使用模块化单体，部署到中国大陆云厂商的容器/应用托管服务，数据库使用同地域托管 PostgreSQL，对象使用私有存储。这里的“自建”指自有业务代码和 API，不指自行维护裸机数据库。

当前不锁定具体云厂商或地域。Backend P0 先交付可移植 Docker 镜像、PostgreSQL 标准连接、S3 兼容存储接口、环境变量配置、健康检查、迁移和 OpenAPI；之后至少对两个中国大陆候选环境进行网络、PostgreSQL、对象存储、HTTPS/域名、成本及备案主体要求验证，再作采购决策。

### 正式生产推荐：沿用同一方案

生产版补齐高可用、私网访问、密钥管理、WAF/限流、监控告警、备份恢复演练和审核流程。除非容量或团队组织证明需要，不在生产前预拆微服务。

### 不作为主方案

- **Supabase 托管**：关系型能力、RLS 和 Flutter 体验优秀，可作为海外原型或备用技术参考；但官方区域列表未见中国大陆，微信登录仍需桥接，无法消除大陆链路与数据出境评估风险。
- **Firebase**：Flutter、实时和离线能力成熟；但 Firestore 是文档模型，复杂家庭/照护关系与事务会改变现有模型，而且官方 Firestore 区域未见中国大陆。不是本项目面向大陆首发的稳妥事实源。
- **CloudBase 直接作为唯一 BaaS**：微信小程序效率高，但把身份、数据规则和客户端接入绑定到平台，不利于 Flutter/普通 Web 的统一中立 API。可以评估用其云托管承载容器或作为微信侧基础设施，但不得形成第二套事实源。

## 7. 业务边界与事实源

| 数据 | MVP 事实源 | 客户端角色 |
|---|---|---|
| 用户身份、账号状态、家庭成员权限 | 服务端 | 只缓存会话与当前账号 |
| 宠物、记录、提醒、任务、完成事实 | 服务端（登录后） | Drift 离线副本 + Outbox |
| 未登录本地数据 | 当前设备 Drift | 用户确认后才上传 |
| 当前宠物、重量单位等偏好 | 服务端跨设备字段 + 本地即时副本 | 离线可改，按版本同步 |
| 图片原文件 | 私有对象存储 | 本地临时文件/缩略图缓存 |
| 物种白名单和法律审核 | 受控内容发布源 | 客户端只读版本缓存 |

## 8. 当前代码接入评估

- 已适合替换：`PetRepository`、`UserPreferenceRepository` 已是异步接口并由 Provider 注入，可增加同步实现。
- 需先重构：`RecordRepository`、`ReminderRepository`、`CareTaskRepository`、`CareCompletionRepository` 目前主要是同步内存接口，应统一为异步流、明确 DTO/领域模型边界和写入结果。
- 需拆分：当前照护状态控制器同时编排任务、完成记录和下一次任务。接云前应提取应用层 Use Case，并将“完成任务 + 关联记录 + 下一任务”作为一个幂等服务端事务。
- ID 风险：列表长度或单纯时间戳生成的演示 ID 不得进入云端；新对象使用全局唯一 UUID，旧本地 ID 通过迁移映射表关联。

## 9. 官方资料快照

以下资料于 2026-08-05 核对；价格、地区与平台能力在实施前必须重新检查。

- [Supabase Flutter 快速入门](https://supabase.com/docs/guides/getting-started/quickstarts/flutter)
- [Supabase 可用区域](https://supabase.com/docs/guides/platform/regions)
- [Supabase PostgreSQL 与备份](https://supabase.com/docs/guides/database/overview)
- [Supabase Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security)
- [Supabase Storage](https://supabase.com/docs/guides/storage)
- [Supabase 定价](https://supabase.com/pricing)
- [Firebase for Flutter](https://firebase.google.com/docs/flutter)
- [Firestore 离线数据](https://firebase.google.com/docs/firestore/manage-data/enable-offline)
- [Firestore 事务与批量写入](https://firebase.google.com/docs/firestore/manage-data/transactions)
- [Firestore 安全规则](https://firebase.google.com/docs/firestore/security/get-started)
- [Firestore 区域](https://firebase.google.com/docs/firestore/locations)
- [Firebase 定价](https://firebase.google.com/pricing)
- [CloudBase 功能与优势](https://cloud.tencent.com/document/product/876/40406)
- [CloudBase 应用场景](https://cloud.tencent.com/document/product/876/20232)
- [CloudBase 小程序 SDK](https://cloud.tencent.com/document/product/876/19385)
- [CloudBase 数据库概述](https://cloud.tencent.com/document/product/876/19369)
- [CloudBase 价格文档](https://cloud.tencent.com/document/product/876/75213)
- [腾讯云 PostgreSQL 计费概述](https://cloud.tencent.com/document/product/409/49577)
- [腾讯云 PostgreSQL 备份方案](https://cloud.tencent.com/document/product/409/94889)
- [NestJS Authentication](https://docs.nestjs.com/security/authentication)
- [NestJS Database](https://docs.nestjs.com/techniques/database)
- [NestJS OpenAPI](https://docs.nestjs.com/openapi/introduction)
- [NestJS Task Scheduling](https://docs.nestjs.com/techniques/task-scheduling)
- [PostgreSQL Row Security](https://www.postgresql.org/docs/current/ddl-rowsecurity.html)

## 10. 发布前检查点

- 在真实大陆移动网络、家庭宽带和微信开发者工具中完成 API 可用性测试。
- 确认运营主体、域名、备案、隐私政策、用户协议和数据处理角色。
- 通过威胁建模、权限矩阵、恢复演练与删除/导出验收后，才可描述为生产可用。
- 本文是架构建议，不构成法律、合规或采购承诺。
