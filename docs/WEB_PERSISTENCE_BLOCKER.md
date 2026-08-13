# WEB-P0：sharedIndexedDb transaction commit durability

## 1. 状态

| 字段 | 结论 |
| --- | --- |
| ID | `WEB-P0` |
| Title | `sharedIndexedDb transaction commit durability` |
| Status | `KNOWN_UPSTREAM_BLOCKER` |
| Severity | `RELEASE_BLOCKER_FOR_WEB_PERSISTENCE` |
| Affected | Flutter Web、Drift WASM、`sharedIndexedDb` |
| Investigated at | 2026-08-13 |
| Drift upstream revision | `de3a9a2e171d0af96e7954cf30a5c7a7b380db11`（当时的 `develop`） |

该结论只描述已验证的 Web 路径。原生持久化路径未被证明受此 Web 专属缺陷影响。
调查日期与 revision 用于固定证据边界，不表示 Drift 后续版本或上游分支将永久保持相同状态。

## 2. 版本证据

| 组件 | 已验证版本 | 结果 |
| --- | --- | --- |
| Drift | 2.34.2 | FAIL |
| Drift | 2.34.3 | FAIL |
| Drift upstream `develop` | `de3a9a2e171d0af96e7954cf30a5c7a7b380db11` | 未发现等价修复 |
| drift_flutter | 0.3.1 | 试验环境版本 |
| sqlite3 | 3.5.0 | 试验环境版本 |

Drift 2.34.3 的受控升级试验在 Debug 和 Release Web 中均复现。试验结束后依赖已恢复正式基线：resolved Drift 2.34.2；没有保留 Worker、WASM 或依赖替换。

## 3. 已确认的根因

`sharedIndexedDb` 使用的 IndexedDB VFS 以 `writeAutomatically = false` 打开，由 Drift `_WasmDelegate` 负责手动 flush：

1. 事务内写入正常进入 SQLite。
2. outer transaction `COMMIT` 执行期间，delegate 仍处于 transaction state。
3. `_runWithArgs()` 因 `isInTransaction == true` 不执行 IndexedDB VFS flush。
4. `COMMIT` 返回后 transaction state 才退出。
5. transaction state exit 本身没有再次触发 flush。
6. 若页面或进程在下一次事务外持久化写入前重载，已提交的 SQLite 状态没有写入 IndexedDB。

因此这是 transaction commit 后的持久化 flush 缺口，不是 Router、Bootstrap、Schema、Repository、随机数据库名、启动清理或不同 origin 导致的问题。

## 4. 最小复现契约

1. 使用固定且刷新前后一致的 origin。
2. 初始化干净数据库，并确认实际存储实现为 `sharedIndexedDb`。
3. 在同一 outer transaction 中：
   - 插入 `pet-1` 到 `pet-6`；
   - 写入 `currentPetId` 和 bootstrap metadata。
4. 正常提交事务。
5. 不进行任何额外持久化写入。
6. 确认当前 JavaScript session 可读取 6 行及当前宠物。
7. 普通 page reload。
8. 在相同 origin 下重新打开同名数据库。
9. 观察宠物行和当前宠物数据缺失。

当前项目实测结果：刷新前 6 个档案，刷新后 0 个；刷新前当前宠物存在，刷新后为空。Debug 与 Release 均失败。

### Positive control

事务提交后再执行一次 transaction-outside persistent write，随后 reload，6 行和 `currentPetId` 可以恢复。

Positive control 仅用于证明 manual flush gap，不是产品 workaround，也不得进入业务实现。

## 5. 禁止的 workaround

以下方案不得用于让 Web 验收表面通过：

- dummy write；
- fake preference write；
- delay；
- 移除 transaction；
- 拆分需要原子性的 transaction；
- 强制关闭并重新打开数据库；
- App 层 VFS flush hack；
- 仅为掩盖该缺陷切换 OPFS；
- 依赖隐藏的用户动作触发 flush。

这些方案会破坏原子性、业务语义、测试可信度，或依赖 App 不拥有的 Drift 内部 VFS 实例。

## 6. 发布与后续开发政策

WEB-P0 不再阻止：

- D2 本地持久化实现；
- 原生 SQLite 持久化开发与验证；
- UI 工作；
- 非 Web 业务开发。

WEB-P0 继续阻止以下结论：

- “Web persistence production-ready”；
- “Web reload durability verified”；
- “Web local persistence fully reliable”。

正式发布 Web persistence 前必须满足以下其一：

1. 升级到包含已验证修复的官方 Drift 版本；
2. 采用得到 upstream 认可的等价修复。

随后必须在真实浏览器重新执行 transaction → immediate reload → persistence 的集成回归。普通 Dart VM、内存数据库测试或仅 `flutter build web` 不能证明跨 page reload durability。

## 7. D2 验收边界

D2 可以开始，并应实现 `PetRecord`、`Reminder`、`CareTask`、`CareCompletion` 的正确持久化语义。

D2 必须通过：

- Native / SQLite persistence；
- Dart、Repository 与 transaction 测试；
- Web compile/build。

D2 暂不宣称通过：

- Web `sharedIndexedDb` immediate-reload durability：`BLOCKED_BY_WEB_P0`。

不得以本文件第 5 节列出的 workaround 让该项测试变绿。

## 8. 未发布的 upstream issue 草案

> 本节仅准备 issue 内容。当前没有发布 GitHub Issue。

### Title

`Wasm sharedIndexedDb does not flush after outer transaction commit before page reload`

### Expected

After an outer transaction commits successfully, rows and metadata visible in the current session should remain available when the same database is reopened after a page reload.

### Actual

The committed rows are visible in the current JavaScript session, but an immediate reload without another persistent write reopens an empty database state.

### Versions

- drift 2.34.2: reproduced
- drift 2.34.3: reproduced
- drift_flutter 0.3.1
- sqlite3 3.5.0
- storage implementation: `sharedIndexedDb`
- upstream `develop` inspected at `de3a9a2e171d0af96e7954cf30a5c7a7b380db11`; no equivalent fix found at that revision

### Minimal repro

1. Open a stable database name on a fixed origin using `sharedIndexedDb`.
2. In one outer transaction, insert `pet-1` through `pet-6` and write current-item/bootstrap metadata.
3. Commit and verify all rows are readable in the current session.
4. Do not perform another persistent write.
5. Reload the page and reopen the same database.
6. Observe that the rows and metadata are missing.

### Source analysis

The shared IndexedDB VFS is opened with automatic writes disabled. `_WasmDelegate` owns manual flush and skips it while `isInTransaction` is true. The outer `COMMIT` statement runs before transaction state is released, and releasing transaction state does not trigger another flush.

### Positive control

Performing a transaction-outside persistent write after commit causes the subsequent reload to retain the transaction data, which indicates that the later write triggers the missing flush.

### No business workaround

The application should not add dummy writes, delays, transaction splitting, forced close/reopen, or direct VFS access. A fix should preserve transaction semantics and make the outer commit durable before the operation is reported complete.
