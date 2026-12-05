# 万宠日记（all_pets_journal）

“万宠日记”是一个使用 Flutter 构建的 Flutter 原生本地优先 App，面向多物种宠物档案、记录、提醒与照护事实管理。项目保留 Web 构建支持；在 `WEB-P0` 解除前，不对 Web 的生产级刷新后持久化做承诺。

## License / 使用许可

Copyright (c) 2026 刘启楠 (Leon Liu). All rights reserved.

未经作者事先书面同意，任何人不得使用、复制、修改、分发或基于本项目创建衍生作品。如需使用本项目，必须先获得作者同意。

You may not use, copy, modify, distribute, or create derivative works from this project without the author's prior written permission. If you want to use this project, you must obtain the author's permission first.

详见 [LICENSE](LICENSE)。

## 当前技术栈

- Flutter 3.44.8 / Dart 3.12.2
- Material 3、Riverpod、go_router
- Drift schema v4
- App 管理的宠物头像与记录照片媒体

当前本地能力包括已持久化的宠物、偏好、记录、提醒和照护事实。小万是不可用的本地草稿壳：当前没有 provider、上传或回复能力，不会生成演示回复。

## 运行

```bash
flutter pub get
flutter run -d chrome
```

质量检查：

```bash
dart analyze
flutter analyze
flutter test
flutter build web
```

## 目录

- `docs/`：产品规划、信息架构、流程、数据模型、MVP 与物种规则
- `lib/app/`：应用入口、路由与四标签主导航壳
- `lib/core/`：设计系统、持久化基础设施与通用组件
- `lib/models/`：领域数据模型
- `lib/data/mock/`：测试与示例种子数据，不代表用户正式数据
- `lib/features/`：按功能拆分的页面、状态与数据实现
- `test/`：启动、导航、持久化、交互、响应式与真实性回归测试
