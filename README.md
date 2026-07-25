# 万宠日记（all_pets_journal）

“万宠日记”是一个使用 Flutter 构建的多物种宠物记录与饲养攻略原型。当前阶段以 Chrome Web 为主，同时保留 iOS、Android 与 macOS 工程。

## 当前技术栈

- Flutter 3.44.8 / Dart 3.12.2
- Material 3
- Riverpod
- go_router
- 本地模拟数据

## 运行

```bash
flutter pub get
flutter run -d chrome
```

质量检查：

```bash
dart format .
flutter analyze
flutter test
flutter build web
```

## 目录

- `docs/`：产品规划、信息架构、流程、数据模型、MVP 与物种规则
- `lib/app/`：应用入口、路由与主导航壳
- `lib/core/`：设计系统与通用组件
- `lib/models/`：普通 Dart 数据模型
- `lib/data/mock/`：六种演示宠物及本地数据状态
- `lib/features/`：按功能拆分的页面与交互
- `test/`：启动、导航、宠物切换、攻略过滤与窄屏测试

当前不包含真实登录、后端、云图片、推送、支付、AI、社区、聊天、商城或短视频功能。
