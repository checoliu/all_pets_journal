# 万宠日记 App 决策记录

本文只记录 Flutter App 产品与工程边界；云后端决策由独立文档维护。

## AI-A1：以小万替代攻略主入口

- 状态：已决定，A1 实施中。
- 主导航固定为：首页、日历、小万、我的。
- Guide 从主导航、首页和普通用户路由移除，状态为 `REMOVED_FROM_PRIMARY_PRODUCT`；遗留静态代码与素材等待独立清理审查，不在 A1 强制删除。
- 用户可见助手名称为“小万”，定位是万宠日记里的宠物小助手；内部 `Ai*` 技术命名保留，不做低价值 mass rename。
- 小万使用原创、柔和的小型星芒图形，不使用动物头、机器人、OpenAI、ChatGPT 或第三方品牌标识。
- A1 提供产品说明、prompt 草稿填充、聊天视觉组件与 Dart service contract；真实 AI 服务为 `NOT_IMPLEMENTED`，发送和素材上传仍禁用，不生成演示回复。P1 只额外开放真实本地照片选择与当前 composer 草稿预览。
- Flutter 客户端未来只能调用万宠日记 Backend，不得直接携带 provider API key、provider secret 或硬编码生产 provider URL。
- 宠物上下文必须由用户明确选择 `petId` 和记录 ID；不得隐式读取、扫描或上传整个本地数据库。
- 当前不会上传宠物资料、记录、照片、视频或用户文字。未来启用前必须增加明确授权、最小化字段和可撤回边界。
- AI 创作不用于兽医诊断、自动处方或在线问诊；媒体选择、自动剪辑、字幕、旁白、音乐与导出按 A2–A8 独立评审。

## Pet identity 与本地照片持久化

- 具体宠物身份视觉必须优先真实照片；无照片时使用中性相机状态，不用物种插画或爪印假装用户宠物。
- 原创 `PetSpeciesIcon` 继续用于 taxonomy 与分类元数据，不能承担具体宠物头像。
- Human 已批准 `image_picker` 和 additive Schema v3。当前以 `MediaAsset` 表保存相对 `localStorageKey`，`Pet.avatarMediaId` 可空引用头像；旧 Pet 无照片仍完全合法。
- 原生端仅从系统相册选择，复制到 Application Support 下由 App 管理的 `pet_media/`；不保存系统临时 picker path，不借用 notes、speciesDetails 或 avatarColor 字段保存照片信息。
- 添加流程在 Pet 正式保存前只保留 transient bytes；更换采用“准备新资产 → 切换引用 → 确认无引用后清理旧资产”，失败路径使用补偿且不得删除已被引用文件。
- Pet 软删除保留头像历史；清除本地数据同时清理数据库和本地媒体目录，并对部分清理失败给出准确反馈。
- 当前不含拍照、裁剪、云端媒体、缩略图、AI 识别或 EXIF 清理；EXIF 去除属于后续隐私强化，不得提前宣称完成。

## PetProfileDraft 与 Human Confirm

- 照片识别结果只能形成 `PetProfileDraft` candidate，不能直接创建或更新 `Pet`。
- 物种、品种、毛色、年龄阶段和性别都允许 unknown，并显示克制的 confidence 标签；单张照片不得硬猜生日或医疗结论。
- 只有 `readyForReview` 且用户明确确认时 Draft 才可进入 confirmed；后续正式保存仍是独立 Pet 写入步骤。
- 当前只提供准确标注的 Preview shell，无真实识别、上传、模型调用或保存。

## Knowledge、Auth 与可替换模型边界

- Guide UI 保持移除；治理合格的旧知识主题可在未来成为 Knowledge Layer 候选。RAG 尚未实现。
- 未来身份模型使用 `User + AuthIdentity[]`；WeChat、QQ、Google、Apple、Douyin 等只作为规划，不代表已接入。
- 小万长期通过 WanChong Backend、AI Gateway 与 Model Router 使用可替换 provider；客户端不出现 DeepSeek 密钥、直连 URL 或 “Powered by” 绑定。
- 小模型蒸馏、训练数据集和评估集仅属于 future R&D。

## 小万本地照片附件

- `XiaowanAttachmentDraft` 是页面生命周期内的临时草稿，只保留经共用 picker 解码和大小校验后的照片字节及必要元数据。
- 选择照片不触发网络、AI、`PetVisionClient`、`MediaAsset` 或 `Pet.avatarMediaId`；移除、替换和取消均只影响当前小万草稿。
- 小万附件不升级 Schema，不借用 Pet 长期媒体持久化；重启或页面 State 销毁后不恢复。
- 图片理解仍为未来 Backend-only capability；当前发送按钮保持不可用，不伪造回复、识别或上传成功。
