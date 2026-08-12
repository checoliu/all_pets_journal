# 万宠日记 Flutter App 项目规则

## 1. 适用范围

本文件只适用于 `/Users/liuqinan/Documents/all_pets_journal` 及其子目录。

- 不得修改任何兄弟仓库，包括 Backend、Website 和 Mini Program 工程。
- 更深层目录如存在 `AGENTS.md` 或 `AGENTS.override.md`，其规则只在对应子树内补充或覆盖本文件。
- UI 与交互打磨任务必须使用 `.agents/skills/app-ui-polish/SKILL.md`，并遵守 `docs/APP_ONTOLOGY.md`。

## 2. 事实来源与执行顺序

先确认用户要求，再按以下顺序执行领域模型、状态、权限、持久化或 UI 状态相关任务：

1. Requirements
2. Ontology
3. Skill
4. Plan
5. Minimal Implementation
6. Tests
7. Analyze
8. Build
9. Runtime Validation
10. Git Audit
11. Human Review

事实来源优先级为：当前用户要求、本文件、`docs/APP_ONTOLOGY.md`、相关产品文档、当前源码与测试。Ontology 与源码明显冲突时停止修改并报告，不得自行选择更方便的解释。

## 3. Git 安全

- 修改前检查当前目录、分支、HEAD、工作区、暂存区、最近提交和 remote。
- 只做完成当前任务所需的最小改动；不得夹带重构或清理无关文件。
- 未经明确授权，不得提交、推送、配置 remote、合并、rebase、reset、amend 或重写历史。
- 不得擅自 restore、checkout 或覆盖用户已有修改。
- 删除、清库、重置、迁移等破坏性操作必须先获得人工确认。
- 完成前检查 `git diff --check`、变更文件范围和敏感信息；Human Review 前保持任务约定的提交状态。

## 4. 依赖与架构

- 未经人工批准，不得新增、删除或升级 production 或 development dependency。
- 优先复用现有 Material 3、Riverpod、go_router、Drift 和项目设计系统。
- 不得为局部 UI 问题重写 Router、Riverpod 架构或整个 Design System。
- 不得通过假 Backend、假 API 或无真实消费者的状态让界面看起来完整。

## 5. 数据库与持久化

未经独立任务明确批准：

- 不得修改 Drift Schema 或 `schemaVersion`；
- 不得新增、修改或执行 migration；
- 不得 reset、删除或替换数据库；
- 不得用数据库改动顺手解决 UI 问题；
- 不得把内存、静态演示或派生数据描述成跨重启永久保存。

所有数据能力必须先按 `docs/APP_ONTOLOGY.md` 标记其 persistence state 和 product capability state。

## 6. 安全与隐私

不得在源码、文档、测试、日志、截图或提交中写入或传播：

- API Key、Secret、password、token、private key；
- 真实 endpoint credential；
- 用户真实联系方式、健康资料或其他敏感数据；
- 与任务无关的本机私有配置。

日志不得输出宠物名称、备注、健康正文或数据库内容。发现疑似敏感信息时停止传播，只报告文件和风险类型。

## 7. Product Truth

用户可见能力必须与真实实现一致。不得出现：

- 假登录、假上传、假提交或假成功；
- 把 Demo、静态内容或内存会话写成正式功能；
- 把规划中的能力展示为已经可用；
- 用“已同步”“云端已保存”“永久保存”等文案描述未实现能力；
- 看起来可点击但没有行为的 dead interaction；
- 未经用户输入创造看起来真实的日期、提醒时间或健康事实。

成功提示只能代表对应真实操作已经完成。演示边界必须用短、自然且不制造焦虑的文案准确说明。

## 8. 原创与合规

- UI、信息架构、文案、插画、图标和交互必须原创或具有明确合法授权。
- 不得复制或高度模仿竞品名称、配色、布局、卡片、动效、素材、具体文案或数据排列。
- 不得把演示鸟类、爬宠或自定义物种数据表述为法律或专业饲养结论。
- 健康与医疗内容不得冒充兽医诊断、处方或确定性建议。
- 引入第三方资源前必须按 `docs/ORIGINALITY_AND_COMPLIANCE.md` 登记并获得批准。

## 9. 验证与交付

- 修改后运行任务要求的最小充分测试、分析、构建和运行时验证。
- 不得以静态检查代替要求的真实运行，也不得以构建成功冒充交互验收。
- 明确区分已验证、仅静态检查和尚未验证的内容。
- 不得删除测试、降低规则或吞掉异常来制造通过。
- 最终报告必须列出修改文件、验证结果、未验证事项和剩余风险；涉及 UI 时保留 Human Review。
