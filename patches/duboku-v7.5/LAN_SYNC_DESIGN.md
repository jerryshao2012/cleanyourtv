# 独播库TV 局域网跨设备进度同步设计与实现原理 (LAN Playback Sync Architecture)

## 1. 概述与设计背景 (Overview)

在家庭多 TV 设备环境（如客卧的小米盒子 Android 5.1 与客厅的 Sony Bravia Android 10/FireTV）下，独播库TV 原生仅依赖各自本地数据库（Room SQLite），无法跨设备共享播放历史与播放断点。

为了在**不依赖外部云端自建服务器**的前提下实现静默、实时的跨屏接续播放，本方案基于 **UDP 局域网无中心对等广播协议 (Decentralized UDP Peer-to-Peer)**，并在 Smali 字节码层深度集成到 Android 播放器生命周期、Room 数据库响应式链路以及 Jetpack Compose 渲染树中。

---

## 2. 核心系统架构 (System Architecture)

云端快照的先读取、合并再上传流程及验收状态见 [R2 跨电视进度同步实施与验收](R2_SYNC_IMPLEMENTATION.md)。下图描述局域网通道。

```mermaid
flowchart TD
    subgraph Device_A ["Hisense 播放端"]
        A1[播放器保存观看记录] --> A2["broadcastProgress：广播 UDP 进度包"]
        A3["respondAllRecords：回传最近 20 条记录"]
    end

    subgraph Device_B ["Sony 接收端"]
        B1["进入详情页或历史页 / Activity 恢复"] --> B2["requestSyncDebounced：3 秒内抑制重复请求"]
        B2 --> B3[广播 REQUEST_SYNC]
        B4[UDP 接收监听：过滤自身消息并解析记录] --> B5{"冲突裁决：SyncVersion/ClockVersion 顺序（utcMillis → logicalCounter → deviceId）"}
        B5 -->|接受| B6["SQLite 更新 records 表"]
        B6 --> B7["bumpSyncVersion：请求 Room 刷新并递增状态流"]
        B7 --> B8["详情页重组：读取最新记录并更新继续播放按钮"]
        B7 --> B9["历史页重组 / Room 记录流更新"]
    end

    A2 -->|主动广播| B4
    B3 -->|局域网广播| A3
    A3 -->|单播回传| B4
```

两台设备的角色可以互换；App 启动时也会直接请求同步。接收端按记录分别启动写入线程，查询、删除与插入没有显式事务，因此图中的时间戳裁决不保证并发包按顺序写入。页面进入时的请求与界面刷新路径已注入 smali，实际效果仍需在目标电视验证。

### 2.1 家庭设置中的同步开关

家庭设置（`FamilySyncPanel`）分别提供“云端同步”和“局域网络同步”开关，两者独立，**新安装默认关闭（`false`）且在账号关联前保持禁用**；通过手机扫码关联 Google/GitHub 账号后，由 `FamilyIdentity.enableSyncDefaultsIfUnset()` 自动开启。开关写入本机安装的 app-private `SharedPreferences`，不会随家庭发现或云端进度快照发送给其他电视：

- 关闭云端同步只停止 Worker/R2 的读取、上传和家庭管理操作；局域网同步仍可工作。
- 关闭局域网络同步后，不启动 UDP 接收器，并阻止进度广播、同步请求、历史响应和家庭发现/凭据交换；本机播放器与 SQLite 观看记录仍正常使用，云端同步不受影响。
- 重新开启局域网络同步时恢复 UDP 接收器并发送 `FAMILY_DISCOVER`（已关联设备带 HMAC-SHA256 证明、不发送明文 `familySecret`）及 `REQUEST_SYNC`，从在线设备补齐记录。
- 当前 TV 面板仅保留“关联 Google / GitHub 账号（手机扫码）”按钮、两个同步开关与只读 `familyId`；账号未关联前两个开关置灰禁用，关联后可各自独立切换。

旧版加入码与重复 `familyId` 合并能力仅保留为 Worker 兼容/管理 API，不再在 TV `FamilySyncPanel` 中展示，详见 [R2 跨电视进度同步实施与验收 §11](R2_SYNC_IMPLEMENTATION.md)。日常多电视配对流程为手机扫码 + 核对电视屏幕上的 6 位确认码 + 手机端显式确认：

```mermaid
flowchart TD
    A[TV 家庭面板：关联 Google / GitHub 账号] --> B[创建短时认证会话并展示二维码与 6 位确认码]
    B --> C[手机扫码并完成 Google / GitHub 登录]
    C --> D[手机确认页核对 TV 型号、确认码与操作类型并点击确认]
    D --> E[TV 轮询并一次性认领 familyId / familySecret]
    E --> F[enableSyncDefaultsIfUnset 开启云端与局域网同步并拉取快照]
```


---

## 3. 关键机制与实现原理 (Key Principles)

### 3.1 UDP 对等通信协议
- **监听端口**：固定为 `9876`。
- **设置门控**：家庭设置中的“局域网络同步”关闭时，接收器停止，所有 UDP 发送与接收处理均被门控；本机保存和播放不受影响。
- **协议格式**：UTF-8 编码的 JSON 数据包。
  - **同步数据包**：包含 `from` (设备唯一ID)、`id`、`name` (剧名)、`episode` (集数，如 "第5集")、`progressInMillis`、`durationInMillis`、`modifiedAt`、`detailPageUrl` 等。
  - **对等请求包**：`{"action": "REQUEST_SYNC", "from": "..."}`。在 App 启动 (`onAppCreate`) 或切到前台 (`onActivityResume`) 时全网广播，对端收到后会响应回传本地最新 20 条观看记录 (`respondAllRecords`)。
  - **家庭发现安全边界**：
    - 已关联家庭（`familyLinked=true`）使用基于 `HmacSHA256` 的 `FAMILY_DISCOVER`/`FAMILY_OFFER` 双向证明（`DISCOVER`/`OFFER` 摘要绑定 `familyId`、`from`、`nonce`），**绝不在 UDP 上明文传输 `familySecret`**；未认证的 `FAMILY_DISCOVER` 直接拒绝。
    - 旧版未关联设备（`familyLinked=false` 且已开启 LAN 同步）保留基于合法 UUID `from`/`nonce` 的零配置 `FAMILY_OFFER` 收敛，采纳较小 `familyId` 后立即回发 HMAC 认证的 `FAMILY_DISCOVER` 完成对称 peer 登记；该旧版未关联路径仍以“家庭局域网可信”为边界。
  - **防死循环与设备标识**：每台设备由 `FamilyIdentity` 在首次启动时生成并持久化随机 UUID 作为 `deviceId`（同步写入 `sCurrentDeviceId`，不再由设备型号或硬件标识推导）。接收时若 `from` 与本机 `deviceId` 相同则直接丢弃，避免广播风暴。

### 3.2 播放进度覆盖与冲突裁决算法 (Priority Rules)
当接收端本地已有相同剧集的记录时，并非盲目覆盖，而是严格按照 `SyncVersion` / `ClockVersion`（`SyncVersion.compare`）的全序关系裁决：
1. **家庭校时 UTC 时间优先（`utcMillis`）**：比较 `remoteVersion.utcMillis` 与 `localVersion.utcMillis`，较大者胜出。
2. **逻辑计数器决胜（`logicalCounter`）**：当 `utcMillis` 相同时，比较单调递增值 `logicalCounter`，较大者胜出。
3. **设备 UUID 决胜（`deviceId`）**：当 `utcMillis` 与 `logicalCounter` 均相同时，按 `deviceId` 字典序确定唯一胜者；相等版本保持幂等不覆写。
4. 若旧报文未携带 `clockVersion`，回退构造 `SyncVersion(Math.max(0L, remoteModifiedAt), 0L, fromDevice)` 参与同一套比较逻辑（不再使用集数优先或 30 秒倒退覆盖规则）。

### 3.3 数据库层双重触发 (Room SQLite Integration)
- 独播库应用使用 Room 架构，其表名为 `records`。
- `LanSyncManager` 通过原生 `openOrCreateDatabase("record_database", ...)` 在显式事务内写入数据，先校验远端单集 `id` 长度/格式及跨剧主键冲突，再以 `CONFLICT_ABORT` 原位更新或插入（同剧同主键重复先清理同剧旧行，绝不误删其他剧目）。
- **解决 Room 缓存与 TriggerBasedInvalidationTracker 隔离**：
  - Room 2.7 的 `TriggerBasedInvalidationTracker`（`j0`）使用基于 SQLite `TEMP` 表（`room_table_modification_log`）和 `TEMP` 触发器机制追踪表变更。因为 SQLite `TEMP` 触发器严格隔离在 Room 自身的数据库连接内部，外部原生连接写入数据无法被 `TEMP` 触发器感知。
  - 通过持有 `RecordDatabase` 实例，在底层写入完成后立即关闭写连接释放锁，随后：
    1. 调用 `invalidationTracker.refreshVersionsSync()`（`x.g().b()`）；
    2. 直接触发 `ObservedTableVersions.b(Set)`（`x.g().b.i.b(Set(0))`，其中 `0` 为 `records` 表 ID），强制更新内部版本流 `StateFlow<[I>`，促使全应用所有通过 Room Flow 观察 `records` 表的 ViewModel（如 `HistoryScreenViewModel`）立即重新触发 DAO 查询并发射最新列表。

### 3.4 Jetpack Compose 实时重组与数据绑定
- **状态驱动**：在 `LanSyncManager` 中暴露 `sSyncVersionFlow` (`r2` 状态流）。写入数据后调用其混淆后方法 `j(Integer)` 递增版本号。
- **UI 订阅**：在 `MovieDetailsScreen` (`v.smali`) 顶层，通过 Compose 的 `collectAsStateWithLifecycle` 订阅该版本流并显式执行 `getValue()`。
- **混淆数据映射修复 (Critical Fix)**：
  - 在 R8 混淆后的数据类 `qa.p`（`MovieDetails`）中：
    - `qa.p.f` = **剧名 (Drama Name)**
    - `qa.p.b` = **详情页 URL (detailPageUrl)**
    - `qa.p.a` = **内部 ID**
  - 此前旧代码误将 `p.b` 当作剧名，导致 SQL 查询命中失败，修正字段读取后，重组能 100% 精确映射到刚同步进来的最新进度记录。

### 3.5 数据校验与脏 URL 过滤
- `respondAllRecords` 仅按 `modifiedAt DESC LIMIT 20` 读取本地最近观看记录，不做硬编码 `测试同步剧` 清理或 `example.com` 过滤。
- `example.com` 等占位/非合法 URL 过滤统一由 `ProgressSnapshot` 与 `CloudSnapshotMerger`（`isValidProgressFields` / `resolveHttpUrl`）在云端快照构造与合并及 LAN 接收校验路径中处理。

### 3.6 历史记录列表原地平滑刷新与闪烁抑制 (History List Smooth Updates)
- **消除 AnimatedContent 整行重绘与淡入淡出闪烁**：
  - 原版 `history/i.smali` (`i.f`) 使用 `AnimatedContent` 包裹整行 `LazyRow`，且以整个 `ArrayList` 作为 targetState 和 contentKey。在另一台电视播放导致进度每 5 秒广播一次时，原代码会销毁并重新淡入淡出创建整行 `LazyRow`，导致所有卡片与海报图片周期性闪烁重绘。
  - 通过将 `i.f` 修改为直接调用 `history/v`（`LazyRow`），配合每条记录稳定的 item key（`qa.t.a`），使剧集进度和集数在卡片内原地平滑更新文字，封面海报与组件完全不销毁、不闪烁。
- **防止 LaunchedEffect 周期性抢夺与重置焦点**：
  - 原版 `i.b` 中的 `LaunchedEffect(recordList)` 以列表对象为 key，每次数据刷新都重新执行 `focusRequester.requestFocus()`。将其 key 变更为 `Unit` 后，仅在进入历史页首次启动时申请焦点，后续跨设备同步刷新时不再打乱用户当前的遥控选择。
- **抑制 UI 重组引发的 REQUEST_SYNC 广播风暴**：
  - 将 `i.g` 和 `i.k` 中的 `requestSyncDebounced()` 限制为仅在 Compose 首次挂载（`Composer.S == true`）时调用，并移除冗余的 `sSyncVersionFlow` 订阅（统一由 Room Flow 驱动），避免收到进度触发重组后反复广播 `REQUEST_SYNC` 导致局域网 20 条记录连锁风暴。
- **封面保护与字段校验**：
  - 在更新本地已有剧集记录时，通过 `CloudSnapshotMerger.resolveHttpUrl` 保留非空的有效 `posterUrl`、`detailPageUrl` 和 `videoPageUrl`，防止远端空封面或非法 URL 覆盖已有海报并导致回退显示缺省 "D" Logo（`example.com` 过滤位于 `ProgressSnapshot`/`CloudSnapshotMerger`）。
  - 在数据库读写处增加 `synchronized (LanSyncManager.class)` 锁，消除双广播包（`255.255.255.255` 与子网广播）相差 1ms 的并发双写；对于同集的秒级微小进度更新，仅在显示的整数百分比变化时触发 UI 重组。

---

## 4. 关键注入点与 Smali 文件分布 (Smali Distribution)

下表列出补丁源码路径。目录 `smali_classes3` 中的 `LanSyncManager*.smali`（含内部类和 `LanSyncManagerPatch`）在组装 APK 时统一移入 `classes4.dex`，源码位置不变。

| 文件路径 | 修改目的与注入行为 |
| :--- | :--- |
| `smali_classes3/com/supertws/dubokutv/LanSyncManager.smali` | 局域网同步核心单例、UDP 收发、冲突算法、Room Tracker 反射通知、`checkSyncOnPlay` / `applyPendingHandoff` 播放页接续 |
| `smali_classes3/com/supertws/dubokutv/LanSyncManager$2.smali` | 接收队列异步入库任务（`IncomingTask` 匿名子类）：校验 `SyncVersion`、防主键冲突事务写入、Room 版本递增、完成去重与有效 UUID `PROGRESS_ACK` |
| `smali_classes3/com/supertws/dubokutv/LanSyncManagerPatch.smali` | 遗留辅助实现；当前 UDP 接收线程不调用此类，修改行为时以 `LanSyncManager.java` 及编译出的 `$*.smali` 为准 |
| `smali_classes3/com/supertws/dubokutv/presentation/screens/history/i.smali` | 历史记录页：绕过 `AnimatedContent` 整行重绘、固定 `LaunchedEffect` 焦点、切断 `REQUEST_SYNC` 重组风暴 |
| `smali_classes3/com/supertws/dubokutv/presentation/screens/history/v.smali` | 历史记录 `LazyRow`：解除对 `AnimatedContentScope` 的强依赖 |
| `smali_classes3/com/supertws/dubokutv/LanSyncManager$1.smali` | UDP Receiver 独立后台线程（监听 9876 端口并在异常退出后调度退避重启） |
| `smali_classes3/com/supertws/dubokutv/LanSyncManager$3.smali` | `respondAllRecords` 后台线程：回传本地最近 20 条记录并携带 `clockVersion` |
| `smali_classes3/com/supertws/dubokutv/LanSyncManager$4.smali` – `$8.smali`、`LanSyncManager$5$1.smali` | `requestSyncFromLan`、`publishPlaybackProgress`（含 ACK 超时任务 `$5$1`）、Toast、启动发现与网络恢复回调匿名内部类 |
| `smali_classes3/com/supertws/dubokutv/LanSyncManager$AnnounceRunnable.smali` / `$IncomingTask.smali` / `$IncomingRejectedHandler.smali` / `$ReceiverRestartRunnable.smali` | LAN 开关开启后的发现/同步任务、有界接收队列去重任务与淘汰处理器、接收线程退避重启任务 |
| `smali_classes3/com/supertws/dubokutv/HandoffProgress.smali` | 播放页进度暂存队列（去重与优选算法） |
| `smali_classes3/com/supertws/dubokutv/presentation/screens/moviedetail/v.smali` | 详情页 Compose 组件：订阅版本流、劫持 `resolveLatestRecord` 与按钮文字重组 |
| `smali_classes3/com/supertws/dubokutv/presentation/screens/videoPlayer/l0.smali` | 播放器恢复/按播放键入口：调用 `checkSyncOnPlay` 触发无缝接续（同集 Seek / 异集切集） |
| `smali_classes3/com/supertws/dubokutv/presentation/screens/videoPlayer/p0.smali` | 播放器准备媒体源后：调用 `applyPendingHandoff` 定位异集目标播放进度 |
| `smali_classes3/com/supertws/dubokutv/presentation/screens/videoPlayer/p1.smali` | 播放器退出/后台时触发局域网广播广播当前进度 |
| `smali_classes3/com/supertws/dubokutv/e.smali` | 拦截 `RecordDatabase` 构造并在 `LanSyncManager.sRoomDb` 暂存实例句柄 |
| `smali_classes3/com/supertws/dubokutv/DubokuTvApplication.smali` | Application 启动入口调用 `LanSyncManager.onAppCreate(Context)` |
| `smali_classes3/com/supertws/dubokutv/MainActivity.smali` | Activity 进入前台调用 `LanSyncManager.onActivityResume(Activity)` |
| `FamilySyncPanel.java` + `smali_classes6/com/supertws/dubokutv/FamilySyncPanel*.smali` | 个人菜单右侧内嵌家庭设置面板：Google/GitHub 手机扫码关联、云端/局域网同步开关（已取代并移除旧 `FamilySyncActivity`） |

---

## 5. 播放界面跨设备接续原理 (In-Player Handoff Mechanics)

当用户正在播放界面（已暂停状态或观看中）收到对端 TV 广播的新进度时：
1. **静默暂存而不干扰当前焦点**：`LanSyncManager` 接收到广播后，通过 `HandoffProgress` 缓冲该记录，不打断当前的画面、字幕和遥控焦点；
2. **按键恢复时智能裁决**：
   - 用户按遥控器 OK / 播放键时，`l0.smali` 调用 `LanSyncManager.checkSyncOnPlay`；
   - **同集续播**：若对端进度领先当前位置超过 5 秒，调用 `ExoPlayer.s(5, pos)` 快速 Seek 并提示 `"已同步到 XX秒"`；
   - **跨集切集**：若对端观看集数更新，查找当前剧目列表中的对应集数 ID，触发 `refreshCallback` 切集；在媒体源加载完成 (`p0.smali`) 后自动调用 `applyPendingHandoff` 定位至对端断点进度，完成无感知接续播放。

---

## 6. 跨设备验证表现 (Verification Results)

- **环境**：Sony Bravia 4K (Android 10) 与 海信 (Hisense TV, Android 11) / 小米盒子 (Android 5.1)。
- **测试结果**：
  1. **详情页实时响应**：停留在剧集详情页（"继续播放" 按钮处于视野中），远端设备播放更高级数或向前跳跃进度时，停顿屏幕在 1~2 秒内静默刷新为最新集数及百分比，无需退出重进。
  2. **播放中无缝接续 (In-Player Handoff)**：
     - 在播放界面暂停时收到另一台 TV 的新进度，按播放键即可直接从新进度继续播放；
     - 跨集时（如第 5 集暂停，另一台看到第 6 集），按播放键自动完成切集并在新集就绪后跳转至对应断点进度。
  3. 各 TV 上的历史“测试同步剧”已被全自动静默消除。

## 7. 家庭面板开关样式

家庭面板内“云端同步”和“局域网络同步”使用与设置面板相同的深色圆角整行控件：左侧显示设置名、右侧显示开关状态，焦点态为白底黑字；面板背景透明并与设置列保持相同左右留白。家庭页以 `AndroidView` 嵌入 Compose；其承载 modifier 必须加入 Compose 焦点搜索，原生 `ScrollView` 在挂载后把初始焦点交给首个开关，并优先搜索原生后代。Hisense 验收路径是让“家庭”菜单项取得焦点后确认焦点直接落到右侧首个开关（无需再按右键），再用上下键移动、进入操作页并用返回键回到家庭首页。

家庭首页仅显示“关联 Google / GitHub 账号（手机扫码）”操作按钮、“云端同步”和“局域网络同步”两个开关（未关联前置灰禁用，关联后自动开启并可独立切换）、只读当前 `familyId` 与状态提示；旧版加入码与家庭合并已从 TV 界面移除，仅作为兼容/管理 Worker API 保留。进入手机扫码页后会同时显示二维码与 6 位确认码，手机端需核对设备型号、确认码与操作类型并显式点击确认后才完成家庭关联。
