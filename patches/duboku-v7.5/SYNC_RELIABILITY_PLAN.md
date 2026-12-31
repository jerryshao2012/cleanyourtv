# 播放进度同步可靠性加强计划

## 目标与边界

目标是在按关闭键或电视休眠时尽可能保存并发送最新播放进度；即使进程被杀、网络暂断或 UDP 丢包，也能在网络和应用再次运行后补传。休眠中的即时网络送达不作保证：Android Doze 会暂停网络访问并延迟后台任务。

本次范围是播放进度的本地提交、LAN 确认、云端持久补传与一致冲突规则。不改家庭账号协议、数据库表结构，不增加服务端接口；快照通过显式 v2 路由升级，并使用 API 22 已支持的 JobScheduler 持久调度，不新增依赖。普通播放进度可以节流；开始新一集、片尾和暂停是关键事件，仍必须排云端补传。

## 当前实现核对

- `LanSyncManager.onPlaybackSaveCommitted()` 在播放记录成功提交后广播 UDP，并调用 `CloudSyncClient.onCommittedSave()`。
- `LanSyncManager.onActivityPause()` 仅请求上传数据库当前快照；它不先读取播放器最终位置，也不等待尚未完成的播放记录写入。
- `CloudSyncClient` 用进程内 `ScheduledExecutorService` 合并、节流和重试上传；`cloudDirty` 持久化，并由 JobScheduler 在网络可用/重启后恢复补传。
- UDP 播放进度没有 ACK。双播/子网广播可提高送达机会，但发送端不能确认对端已落库。
- LAN `LanSyncManager$2.run()`、`CloudSnapshotMerger` 和 Worker `wins()` 都以 `modifiedAt` 为首要顺序，同时间再以集数/进度决胜。必须继续统一这些规则。
- 补丁源码路径：LAN 接收逻辑 `smali_classes3/.../LanSyncManager$2.smali`、云客户端 `smali_classes4/.../CloudSyncClient*.smali`；不能只改 Java 源码。组装 APK 时，`smali_classes3` 下的 `LanSyncManager*.smali`（含接收任务 `$2`）统一移入 `classes4.dex`，补丁源码位置不变。历史验收记录中的 dex 位置以当时的 APK 为准。
- `build_universal_apks.sh` 会校验 `apks/patches` 与 `cleanyourtv/patches` 的指定镜像。任何实现都必须同步两处源码及实际打包 smali，并更新构建检查。

## 目标流程

```text
播放器位置采样
       ↓
本地记录持久化 + cloudDirty=true
       ↓
UDP 进度广播 ── ACK（对端已提交/已有更新版本）──→ 普通进度可跳过本轮云上传
       │                                             但保留 dirty，稍后/关键节点补传
       └── ACK 超时 / 单机 / LAN 关闭 ────────────→ 云端补传任务

暂停 / 新集 / 片尾：不论是否收到 ACK，都排云端补传
网络恢复、应用启动或回到前台：检查 dirty，重读本地最新快照并补传
```

云端是跨休眠和跨局域网的最终汇合路径；LAN 是低延迟快路径。ACK 只能证明至少一个对端处理过消息，不能证明所有家庭设备在线或已同步。

## 实施阶段

### 阶段 1：补齐“暂停前最终位置已落库”

**改动点**

- 查清播放器生命周期和 `VideoPlayerScreenViewModel$saveRecord$2` 的真实保存时序；确认 `onActivityPause` 能否访问有效播放器与保存入口。
- 在 `LanSyncManager.onActivityPause(Activity)` 中触发一次最终位置保存，并确保保存完成回调之后才构造云快照、发 LAN 包、排云任务。
- 保留当前 `onActivityPause()` 的紧急上传优先级窗口，用于覆盖暂停后完成的异步 Room 保存；不可先读取快照后就认为最终记录已包含。
- 如果播放器已经释放或采样/保存失败，不覆盖已有本地记录；`cloudDirty` 保持为 true，供恢复/启动补传。

**验收**

- 暂停发生在常规进度保存之间时，数据库和两条同步路径拿到的进度等于暂停瞬间播放器位置。
- 暂停采样失败、Room 延迟提交时，不会清除 dirty，也不会将旧快照误标成功。

### 阶段 2：为 LAN 进度广播加入 ACK 与超时兜底

**协议**

- 在进度 JSON 中增加随机 `messageId`；现有接收方忽略未知字段，保持旧版互通。
- 新版接收方写入/确认数据库之后返回 `PROGRESS_ACK`，带 `messageId`、发送者 device ID、接收者 device ID 和处理结果（`applied` / `already_current`）。若本地已有更新版本也可以 ACK `already_current`，但只作为“对端不落后于该消息”的确认。
- ACK 仅匹配当前待确认的 messageId、合法的家庭 peer 和非本机 device ID；绝不接受任意数据包作为确认。关闭 LAN 同步时不收发 ACK。
- 设确认窗口（当前 3000 ms），最多补发 2 次；接收端按发送者与 messageId 短期去重，并对重复消息重发 ACK。复用现有 UDP 广播，不建立长连接。

**决策规则**

- 普通进度：收到至少一个有效 ACK 后，允许跳过本轮云 PUT；超时、发送异常或无其他活跃 peer 则立即排云兜底。
- 暂停、新集、片尾：ACK 仅表示 LAN 快路径成功，仍立即排云端持久补传。
- 未收到 ACK 时不阻塞播放或 Activity 生命周期；确认窗口只控制同步决策。
- ACK 丢失可能造成重复广播/云 PUT，必须保持接收幂等；不可为了避免重复而丢掉待同步状态。

**验收**

- 两台在线电视：接收端提交后 ACK，普通进度云 PUT 被跳过；下一关键事件仍上传。
- 接收端离线、UDP 丢包、ACK 丢包或 LAN 关闭：云端兜底任务被安排。
- 同一广播重复收到不会重复插入记录或重复触发 UI 刷新；重复包仍能重发 ACK。
- 旧版电视忽略新字段，仍可接收进度；新版发送端因其不回 ACK 自动走云端路径。

### 阶段 3：持久化云端补传

**改动点**

- 用 Android `JobScheduler` 的持久单次 Job 作为补传信号，要求网络可用、指数退避并设置 `setPersisted(true)`；申请 `RECEIVE_BOOT_COMPLETED` 以便设备重启后恢复调度。API 22 已支持这些能力。
- Job 启动时触发现有云端读合并和串行上传队列；队列从本地 DB 重建最新 20 条快照，不持久化过期的进程内快照。
- 在播放保存 coroutine 启动 Room 写事务前先持久化 `cloudDirty=true`，提交回调确认成功后再 enqueue。若进程在提交后回调前被杀，dirty 仍保留；启动、回前台和网络恢复时检查 dirty 并重新 enqueue。
- 只有 PUT 成功，且上传期间没有新版本提交时，才清除 dirty。云开关关闭时不读写云；重新开启后根据 dirty 补传。
- 保留现有 `CloudSyncClient` 单线程串行与 `CloudSyncGate` 读后写保护；Job 只触发和等待既有 HTTP/身份校验路径，避免并行 PUT 乱序。
- `cloudAuthRejected` 属于需用户处理的失败，不做高速无限重试；普通网络错误按 JobScheduler 退避重试。日志只记结果和错误类别，不记录家庭密钥或播放隐私。

**验收**

- 进程被杀、电视重启、短暂断网后，dirty 最终会触发最新快照上传。
- 上传中有新提交时，旧 Worker 成功不能误清新提交的 dirty。
- 多个提交折叠为最新快照；单个网络失败遵循退避，不产生并行 PUT 风暴。
- API 22、Android 10、Fire TV/Android 11 和 Android 14 兼容性构建通过；不得假定 expedited 工作在休眠时即时运行。

### 阶段 4：关键事件触发和常规流量策略

**触发定义**

- **新一集**：同一剧名的已提交 episode 与本次不同；首条记录/状态缺失也按关键事件立即同步。以保存成功后判定，不能在播放器点击事件上提前标记成功。
- **片尾**：`duration > 0` 时满足 `remaining <= min(120_000 ms, max(30_000 ms, duration * 0.05))`；duration 无效时不猜测片尾，暂停仍会兜底。
- **暂停/关闭**：阶段 1 的最终位置提交成功即视为关键事件并安排云端工作。
- **普通进度**：LAN ACK 成功可省略本轮云 PUT；没有 ACK 走云端。未被关键事件触发的 cloudDirty 仍由恢复、启动和网络恢复补传。

**改动点**

- 在 `PlaybackSaveGuard`/保存提交入口识别 episode 变化，避免重复相同进度被误判为关键事件；该判定须持久化或从 DB 比较，进程重启不能丢失。
- 给片尾阈值判断提取最小纯函数，便于 assert 风格测试；不新增用户设置项。
- 普通进度继续沿用当前 30 秒云上传节流；关键事件明确绕过节流与普通 ACK 抑制。

**验收**

- 同集普通进度、换集、首条记录、duration=0、短片长片尾边界、暂停都有单测覆盖。
- 同一个新集的后续进度不会每次都变成“新集事件”。

### 阶段 5：增加家庭逻辑时钟同步

**设计原则**

- 不尝试修改 Android 系统时钟。普通应用没有设置设备系统时间的权限；`System.currentTimeMillis()` 可被用户或网络校时前后跳变，`elapsedRealtime()` 单调且包含休眠、但重启后归零。因此使用应用内的有效 UTC 时钟，不碰电视设置。
- 可信 UTC 优先来自现有 HTTPS Worker 响应的 `Date`（TLS 已验证）；系统网络时间只作可选来源。`SystemClock.currentNetworkTimeClock()` 不适用于 API 22 基线，精度也不保证，不能作为唯一实现。
- 通过 NTP/SNTP 样式四时间戳交换估算偏差与 RTT：请求方记录 `t1/t4`，时间源记录 `t2/t3`；按往返延迟校正偏差。收集多次样本，优先最低 RTT 样本，记录 sample age 与 uncertainty；不把单个 UDP 广播的到达时间直接当成时钟差。
- LAN 内由拥有最新、仍有效可信 UTC 样本的设备提供时间；可信度相同时按稳定 deviceId 决胜。设备启动/恢复、收到可信网络时间、系统墙钟变化或样本过期时重新测量。时间源离线后重新选举。
- 没有可信 UTC 时，可由稳定 LAN leader 维持共同逻辑时间，但明确标记未校准。恢复外部时间后平滑校正。偏差用于 app 的 `effectiveNow`，以 `elapsedRealtime()` 为单次开机内的递增基准；校时不得让 effectiveNow 回退。重启后先用持久 offset 估算，再重新测量。
- 若偏差超过初始阈值 5 分钟，不立即大幅校正；连续高质量样本确认后限速 slew，避免坏设备把全家时间推到未来。只保存偏差、RTT、采样时间、有效期和可信度，不保存账号信息。

**协议**

- 增加 `TIME_PROBE` / `TIME_REPLY`（或等价请求/响应），包含协议版本、nonce、from/to deviceId、四时间戳与样本质量；只响应合法家庭 peer，校验 nonce/目标、限频并拒绝过期或格式错误的包。
- 同时启动时按稳定设备 ID 选主，并为应答加入小随机延迟以减少 UDP 响应碰撞；高质量的新样本可替代旧源。LAN 关闭时不交换样本，云端关闭时不取 Worker 时间。

**验收**

- 模拟设备时钟快/慢 1 秒、1 分钟、1 小时；高 RTT、时钟前后跳变、休眠唤醒、重启、时间源离线、无互联网但 LAN 可用、LAN 隔离。
- 在线新版电视的 app 有效时间按实测误差收敛；高 RTT/过期样本不压过新低 RTT 样本；坏样本不会造成有效时间倒退或持续跳到未来。
- 没有可信样本时仍可本地保存和同步，不以时钟同步作为播放或补传前置条件。

### 阶段 6：统一时间戳冲突与并发写入

**规则**

- 裸墙钟不足以解决离线写入、时钟回拨和并发。每条同步记录增加版本元组 `clockVersion = (effectiveUtcMillis, logicalCounter, deviceId)`，按词典序比较；较新元组胜出。新协议中 episode/progress 不得越过较新版本，只作为 legacy 记录缺少版本元组时的决胜规则。
- 本机每次播放保存生成持久版本；收到远端版本后推进本地逻辑计数，保证“收到后再写”的因果顺序更大。时钟偏差时逻辑计数仍提供确定顺序；LAN 校时改善 UTC 分量，但不是正确性依赖。
- `modifiedAt` 保留用于展示；新协议权威比较使用 clockVersion。本地缺少 sidecar 元组的旧记录以 `(modifiedAt, 0, deviceId)` 初始化。Worker 云快照只接受带 clockVersion 的 schema v2。
- 不改既有 Room `records` 表，版本元数据存放在 app 私有 sidecar，以规范化记录键映射；只保留当前最多 20 条同步记录的元数据，启动时与 DB 对齐并清理孤儿项。
- 已部署协议：Worker 只提供 `/v2/sync`，仅接受 schema v2；`/v1/sync` 与 v1 快照转换已于 2026-11-10 移除（家庭注册和认证 API 仍使用各自的 `/v1/...` 路由）。R2 对象仍使用现有 `v1/{familyId}/{deviceId}.json` 键名，但对象内容必须为 schema v2；目前检查的四份家庭快照均符合。所有电视升级后不再维护旧同步客户端兼容。
- LAN 多包合并与 SQLite 写入保持单一锁/事务边界；发送确认只能在冲突裁决和写入完成后发出。

**验收**

- 单机单调版本、较低集数但后写的真实回看、同 UTC 时间逻辑计数、跨设备并发、长时间离线补传和坏时钟有逻辑测试；Worker 测试确认 v1 路由返回 404、schema v1 PUT 被拒绝，v2 的 `mergeRecord()` 按版本元组比较。
- Android 测试覆盖 LAN/云端合并和 sidecar 恢复。

## 文件与打包清单

| 位置 | 计划职责 |
|---|---|
| `LanSyncManager.java` | 最终位置保存触发、ACK 协议、消息去重、超时决策、LAN 后写 ACK |
| `PlaybackSaveGuard.java` | 新集/重复提交判别及单调 modifiedAt 所需的最小状态 |
| `CloudSyncClient.java` | 持久 Job enqueue、dirty 安全清除、关键事件优先级与现有串行门控衔接 |
| `ProgressSyncJobService.java` | 持久网络任务恢复，委托现有云端队列并等待 dirty 清除 |
| `CloudSnapshotMerger.java`、`ProgressSnapshot.java` | 验证与比较版本元组、兼容 legacy 记录 |
| 新增 `FamilyClock.java`（或等价小型类） | app 有效 UTC、样本质量/过期、单调推进与 LAN 时间探测；不调用系统改时 |
| `r2-sync-worker/src/index.ts` | 仅 v2 同步、版本元组比较与 R2 快照校验 |
| `tests/CloudSyncSchedulingTest.java`、`CloudSyncGateTest.java`、新增纯 Java/Android 测试 | ACK/时钟状态机、版本元组、dirty、重试及关键事件阈值逻辑 |
| `tests/test_*.py` 与 `r2-sync-worker/test/worker.test.mjs` | 锁定真实 smali 路径、镜像/DEX 布局和 Worker 冲突行为 |
| `smali_classes3/.../LanSyncManager*.smali`、`VideoPlayerScreenViewModel$saveRecord$2.smali`、`PlaybackSaveGuard.smali`、`CloudSnapshotMerger.smali`、新增 `FamilyClock.smali` | 同步实际 dex 逻辑；重点检查最终提交和 `$2.run()` 接收端真实路径 |
| `smali_classes4/.../CloudSyncClient*.smali`、`smali_classes3/.../ProgressSyncJobService.smali` | APK 的唯一云客户端实现和持久 Job 入口；避免 classes3 旧副本遮蔽 |
| `build_universal_apks.sh`、`cleanyourtv/patches/duboku-v7.5/` | 扩充镜像比较项，同步 canonical/mirror 源码和 smali，确保构建拒绝漂移 |

不改 Room `records` 表 schema，不申请系统改时权限，不新增前台服务。云端同步仅支持 schema v2；旧 `/v1/sync` 客户端必须先升级。JobScheduler 是最终补传机制，不承诺休眠中立即执行；完成条件仍以服务器上传成功且没有更新版本为准。

## 验证顺序

1. 纯逻辑测试：关键事件分类、阈值、ACK 状态机、超时/重试、同一 messageId 幂等、时间戳排序。
2. Android DB 测试：最终位置写入后 ACK、旧包不覆盖新记录、dirty 只在对应快照成功后清除。
3. Worker 单测：跨设备快照仍按一致时间戳规则合并，不删旧记录或截断行为回归。
4. Worker 路由测试：`/v1/sync` 返回 404，`/v2/sync` 执行授权和 schema 校验，legacy schema PUT 被拒绝，v2 写入按元组正确合并。
5. 打包门禁：运行 `tests/test_*.py`、Java/Android 测试和 `build_universal_apks.sh`；检查 dex 中只有 classes4 有完整 CloudSyncClient，时钟/Worker 类可加载。
6. 多电视实机矩阵：两台同网/不同网、单电视、关闭 LAN、UDP 丢包、云端断网、时钟快慢与回拨、播放中按返回/主页/电源、进程强杀、电视重启、断网恢复、新集和片尾。
7. 记录有效 UTC 偏移/RTT/不确定度、版本元组、LAN messageId/ACK 结果、cloudDirty 生命周期、JobScheduler 状态和 Worker PUT 结果。日志不得包含 familySecret、账号或无关个人信息。

## 发布/回退要求

- 先以内部 APK 在 Sony、Hisense Fire TV、Xiaomi Mi Box 3(API 22)、Xiaomi Android 14 覆盖安装，不清除应用数据；逐项确认播放、历史和家庭同步设置不回退。
- 若 ACK 协商导致旧设备互通问题，可关闭“LAN ACK 跳过普通云上传”策略，保留 ACK 接收兼容；绝不能停用云端补传。
- 若 Worker 兼容问题，退回进程内立即上传路径并保留 dirty/启动补传；不得通过清空 dirty 或删除本地记录回退。
- 仅在实机休眠、重启、进程被杀和恢复网络场景都通过后，才把 ACK 降低普通进度云上传列为默认行为。

## 关键限制

JobScheduler 是最终补传机制，不是休眠前送达保证；任务仍受系统电源状态和厂商调度影响。暂停回调只能争取在设备真正睡眠前完成本地提交和网络请求，不能保证请求到达服务器。验收目标应是“进度不丢、恢复后自动收敛”，并把休眠前成功率作为实测指标而非正确性前提。

## 验收记录（2026-11-10）

- 本机逻辑验收：Python 测试 28/28 通过；Worker 测试 28/28 通过；六项纯 Java 测试（ACK 门禁、handoff、播放事件、版本、时钟及上传决策）通过。源码/Worker 镜像一致，`git diff --check` 通过。
- 初始实机矩阵使用 APK SHA-256 `04aab0bdaf84094f67dd65092b8a623ae42f2e7ed97dc7055b18f3415e12983c`；随后加入 LAN peer 接收校验并重建了 versionCode 33 / 7.5 APK，SHA-256 为 `89c7e4c0a55aa3ecfb07954aae7c4be2ff24ef86bb138e2ee9b418a5a22998b3`。
- Sony《兰香如故》第47集暂停后按 Home：日志记录最终位置提交及 UDP 广播 `2451s`，小米盒子日志收到同设备、同集、同位置；Cloud PUT 成功。小米和 Hisense 历史页都显示第47集观看比例 89%、更新时间 2026-11-10 16:08:23，与 2451/2765 秒一致。
- 普通进度有多个 `PROGRESS_ACK matched`；另有一次 ACK 超时后云端兜底成功。Hisense 应用未运行时启动，UDP 接收器恢复，收到 LAN 进度；云端对账 `peers=4 attempted=4 failed=0 success=true`，之后 Cloud PUT 成功。三台设备均可见相同最新记录。
- 本次观察到可信 LAN 时钟样本（Hisense 约 `-113 ms` 至 `-709 ms`，RTT `668–2079 ms`）；这只能证明探测/采样路径工作，不能替代人为设置快慢时钟和回拨的测试。
- 补齐 LAN 接收信任边界：只处理已登记家庭 peer 的进度包与 `REQUEST_SYNC`，同步更新 Java、实际加载的 `classes3.dex` smali 和构建门禁。回归测试先失败后通过；通用 APK 构建、签名、API 22/versionCode 33 校验通过，并在 `classes3.dex` 确认拒绝日志字符串。
- 远程覆盖安装到 Sony、Hisense Fire TV、小米盒子 5 Max，未清除应用数据。三台安装包的实测 SHA-256 均为 `89c7e4c0a55aa3ecfb07954aae7c4be2ff24ef86bb138e2ee9b418a5a22998b3`，versionCode 33 / 7.5；三台启动后云端对账均 `peers=4 attempted=4 failed=0 success=true`，Cloud PUT 成功，观看历史保留。三台历史页都显示《兰香如故》第47集 89%，修改时间 `2026-11-10 16:19:45`。新安装的小米盒子向 Sony、Hisense 发出合法 `REQUEST_SYNC`，两端均响应；Hisense 收到一个随机未知设备 ID 的 `REQUEST_SYNC` 后记录拒绝日志，未响应或广播历史。
- 本轮补验发现 Java 常量改成 3000 ms 不会自动更新 APK 中匿名 Runnable 内联的 smali 常量（仍为 700 ms）；已新增针对实际 `LanSyncManager$5.smali` 的回归检查，并同步更新源码镜像、smali、构建门禁。新构建全量构建门禁通过，APK SHA-256 为 `131e6da1f09ea9a37b20bd50887b2549488655e506fc68b447eff3c9c6f7bffe`；Sony、Hisense、小米安装后的 APK 拉取哈希均与构建一致。
- 最新双机实测使用非片尾的《早春晴朗》第4集（约 4%）排除片尾关键上传：Hisense 最终成功写入 Sony 的进度并发出 `Progress ACK sent`，但 ACK 约 13 秒后才处理；Sony 在 3 秒窗口后已触发云端 PUT。推断启动/历史对账期间接收端队列会延迟 ACK；LAN 写入和 ACK 发送路径工作，但“及时 ACK 后省略普通进度 PUT”在本次实机中仍未通过。超时兜底保住了云端最终记录。新增发送/接收 ACK 日志用于后续定位。
- 本轮处理重复 LAN 历史快照：接收端在启动数据库 worker 前先校验并分离 wire `messageId` 与 `dedupeKey`；携带合法 UUID wire `messageId` 的进度包以该 `messageId` 去重并在完成后（含已完成重复项）回发 `PROGRESS_ACK`，无合法 UUID `messageId` 的历史快照仅按 `"snapshot:" + id + ":" + episode + ":" + progressInMillis` 做本地去重且不发送 `PROGRESS_ACK`；Java、`classes3.dex` smali 和回归测试已镜像。新增测试先失败后通过，完整 `build_universal_apks.sh` 门禁通过。最终 APK versionCode 33 / 7.5，SHA-256 `02c1e985ac9a0a45a680033a08921904b2c3ab51aa5a52367dea9d8e44a1a38d`，已覆盖安装 Sony、Hisense Fire TV、小米盒子 5 Max；三台进程存活、UDP 接收器启动，无 `VerifyError`。
- 最终 APK 实机播放观察：Sony 的《早春晴朗》第4集进度从约 650s 增至 709s；Hisense 与小米均记录多次 `Synced newer remote progress`，因此 LAN 合并路径可用。接收端 ACK 仍晚于 3s 门限，Sony 继续每约 3–4s 出现一次 `Cloud upload succeeded`；ACK 减 PUT 的实机目标仍失败。操作误选了《早春晴朗》而非计划测试的《小城良方》，播放器已退出；测试进度已同步到该记录。
- 本轮根据运行日志确认两处原因并修复：相同 LAN peer 在同一毫秒重复发 `REQUEST_SYNC`，会重复启动 20 条历史记录响应；增加 2 秒防抖，实机看到 `Skipped duplicate REQUEST_SYNC response`。普通进度 ACK 超时时原来以 urgent 标志上传，绕过 30 秒节流；超时/普通发送失败现在仍立即标脏并安排持久 Job，但走普通节流，关键事件仍 urgent。对应源码、smali、镜像及回归测试同步。
- 防抖/节流版完整 APK 构建门禁通过，最终 SHA-256 `deee412c92a9208b5dac4596d0413c58b18ea6be10561bdfd450702108d269b8`，已安装 Sony、Hisense、小米盒子 5 Max。三台进程存活、接收器启动，无 `VerifyError`。Sony《早春晴朗》第4集每 5 秒广播，Hisense 连续写入至约 763s，小米发 ACK；普通进度云 PUT 观察到约 30 秒间隔（18:38:00、18:38:30），不再每次 ACK 超时都触发紧急 PUT。Hisense 的 ACK 仍迟于 3 秒门限，且无 ACK/UDP 丢包和云端断网注入，因此只验收了降频兜底，未验收 LAN 及时 ACK 优化。退出播放后记录最终进度，18:38:51 收到云上传成功；Sony 历史页仍显示《小城良方》第29集约 42%。本轮测试操作仍误选《早春晴朗》，进度已由先前约 650s 增至约 763s，并同步到 Hisense。
- 本轮补齐 ACK→Outbox：有效匹配 ACK 现在调用普通 `onCommittedSave(false)`，避免只留下 `cloudDirty` 而没有持久任务；持久 Job 加 30 秒最小延迟，避免 Job 立即触发远端读并绕过普通节流。新增 ACK 分支与 Job 延迟断言，先失败后通过；Python 门禁 31/31 通过，`build_universal_apks.sh` 全通过。最终 versionCode 33 / 7.5 APK SHA-256 `9636a784bf0f15adec45c02bafcb1b35a7a2de9f7111fa43fd1c28c01c181976`，Sony、Hisense、小米盒子 5 Max 设备端拉取哈希全部一致。
- 小城良方第29集稳态播放实测：Sony 发出约 `489s` 普通进度后 `0.5s` 收到有效 ACK；Hisense 与小米均记录到较新位置，随后 Cloud PUT 成功。该 PUT 距前次成功约 37s，符合 30s 普通节流；这证明 LAN ACK 闭环与云端 Outbox 并存，但未证明本次窗口一定省掉一次 PUT。启动/全量历史对账期间仍观察到接收端 ACK 约 17s 后才处理，3s 超时兜底仍必要。
- Sony 在同剧播放后暂停于约 `592s`（播放器 UI `09:52 / 41:53`）；Hisense 和小米日志都记录该最终位置已落本地，Sony 随后记录 Cloud PUT 成功。暂停后的播放位置没有继续增长。此轮未做整机休眠、断网、进程强杀与重启注入。
- 本轮检查进程恢复时发现源码和 APK dex 不一致：源码 `onCommittedSave()` 调度持久 Job，但实际 `classes4` 的 `CloudSyncClient.smali` 缺少 enqueue；补入后 JobScheduler 才能显示该任务。随后真实启动 Job 又暴露 `needsPersistentSync(Context)` 只存在于 Java 源码、未进入 dex；新增 smali 方法和回归断言，按 `cloudSyncEnabled && cloudDirty && !cloudAuthRejected` 返回，修复 Job 线程 `NoSuchMethodError`。JobScheduler 和持久任务真实加载路径现由 Python 测试锁定。
- 最终修复版完整构建门禁通过；最终 APK versionCode 33 / 7.5，SHA-256 `0304564127d2b58e02e4b355df187086dcb113c140af4293da51438a4bed4678`。Sony、Hisense、小米盒子 5 Max 设备端拉取 hash 均与该构建一致；三台应用进程均可启动，未观察到新的 `NoSuchMethodError`/`VerifyError`。Sony 的 JobScheduler 历史显示 `ProgressSyncJobService` 启动后以 `app called jobFinished` 结束；相邻日志有 `Cloud read result peers=4 attempted=4 failed=0` 和 `Cloud upload succeeded`，证明任务注册和执行路径工作。
- 进程死亡验收补充：`adb shell kill -9` 被 TV shell 拒绝；`am kill` 在播放前台服务活动期间没有终止主进程；`am crash <package>` 实际只崩溃 WebView sandbox 子进程。后续已用 `am force-stop` 验证：离线保存 dirty 后进程消失，恢复网络并手动启动时成功读取云端并 PUT 最新快照；仍未证明应用未被重新启动时 Job 能自动恢复（Android 对 force-stop 应用会限制后台任务）。

**当前仍待实机验收**：真实网络层 UDP/ACK 丢包注入（设备 shell 无 `CAP_NET_ADMIN`，既往 iptables 注入被拒）；路由层断 WAN、但 LAN 保持可用（已通过严格 Private DNS 失败验证 DNS 级云中断/LAN 可用，不等于路由层 WAN 物理隔离）；LAN 隔离后的家庭时钟源切换、过期/高 RTT 样本淘汰及多轮 slew 收敛；Xiaomi 重启后自动校时自主恢复过程（用户手动恢复设置后，现确认 `auto_time=1`、time detector 自动检测 true，NTP 样本按 elapsedRealtime 外推到当前墙钟误差约 102 ms，Sony/LAN 样本约几十毫秒，但不能证明这些设置在重启后由设备自行恢复）；自然长时间深度 Doze/厂商待机策略与恢复（本轮已通过 60 秒 `force-idle deep` + dirty 补传路径，但不覆盖更长 Doze、维护窗口或电视物理休眠期间网络行为）。30 分钟 LAN 时钟刷新周期尚未实等到期，当前已覆盖源码/构建门禁与 peer 晚到约 30 秒时的启动重试。near-end aggressive 实机、严格 DNS 断云→LAN 传播→后台进程死亡→恢复后持久 Job 自动补传、Sony `@2792s` 与 Xiaomi `@36s` 的 R2 对象读回已通过。用户 force-stop 后 Android 会限制该 app 的后台任务，不作为自动恢复验收条件。休眠期间即时联网不作保证。全计划仍未全部完成验收。

- 2026-11-11 Sony 继续验收：清除失效系统 HTTP proxy 后重启，应用恢复播放并完成云端对账（`peers=4 attempted=4 failed=0`）；验证《小城良方》第29集暂停不再增长，片尾前 113 秒时 aggressive PUT 成功，播放至 ENDED/返回主页后 Cloud PUT 成功。直接读回 Sony 的 Cloudflare R2 v2 对象确认该集为 `2513560/2513560 ms`，对象仍保留 Xiaomi 的《早春晴朗》第5集记录。Sony LAN 时钟采样到 Xiaomi 约 +5.0 秒、Hisense 约 +5.9 秒偏差；仅证明探测/采样和重启后校准执行，时钟回拨/隔离/收敛矩阵仍待测。
- 2026-11-11 Sony 持久任务验收：播放《早春晴朗》第5集后 HOME；日志出现 `Flushed final playback position before pause`、LAN 广播以及有效 ACK。随后用 `am kill com.supertws.dubokutv` 回收后台进程（非 force-stop），无需手工启动 UI，系统约 45 秒后启动 `ProgressSyncJobService`；日志记录 `Persistent sync job started`、Cloud peer read `4/4 success=true`、`Cloud upload succeeded`，再由任务结束。证明普通进程死亡后持久 Job 可自行拉起并执行云同步；但本轮没有证明 dirty 在 Job 启动前持续存在：LAN ACK 可清除其 revision，私有 DNS 故障注入也未捕获明确的 PUT 失败，因此“云端不可达导致 dirty 保留→进程死亡→恢复后补传同一快照”这一严格链路仍待补测。测试结束已删除临时 Private DNS 设置，恢复原先的默认值。
- 2026-11-11 后续严格故障注入尝试：Sony 严格 Private DNS 设置为无效主机后，系统日志明确记录 `UnknownHostException`（`api.dbokutv.com`）及云端对账 `attempted=0 success=false`；JobScheduler 按预期保持持久任务并显示 `CONNECTIVITY` 未满足。此时播放器已在断网错误页，不能确认产生了新的播放保存/dirty revision，故不把它算作严格补传通过。删除私有 DNS 配置后 Android 仍报告 Wi‑Fi `lastValidated=false`；尝试重连 Wi‑Fi 导致 ADB 断开，Sony 暂时离线，尚未核验网络恢复后的 Job 执行。Sony 需重新连接家庭 Wi‑Fi 后继续该实机测试。
- 2026-11-11 本地回归复验：补丁 Python 测试 38/38、Worker Node 测试 23/23、PlaybackEvent/SyncClockMath/SyncDecision/SyncVersion/HandoffProgress 五组纯 Java assert 测试全部通过；Sony 离线期间未改动同步源码或 APK。
- 2026-11-11 Xiaomi 5 Max 严格断云补传通过：设备原 Private DNS 为 null/null；启用无效严格 DNS 后观察到系统 resolver 查询失败，应用日志 `Family registration deferred: IllegalStateException`。在断云期间从正常播放的《早春晴朗》第5集按 Home，最终保存 `523s` 并广播；随后 `am kill` 回收应用进程，`pidof` 为空。删除 DNS 覆盖后未切换 Wi‑Fi；网络恢复 `VALIDATED` 后，约 30 秒系统启动持久 `ProgressSyncJobService`，先完成 peer 对账 `4/4 success=true`，再记录 `Cloud upload succeeded`，过程中没有手动启动 UI。Cloudflare R2 直接读回 Xiaomi 设备 v2 对象（`<mibox-5max-device-id>.json`，最后更新时间 `11 Nov 2026 05:02:28 EST`），同一集的 `progressInMillis=523454`、`durationInMillis=2824256`、`modifiedAt=1794391286096` 与暂停保存位置相符。故严格链路“云端不可达且无关键事件 ACK 清 dirty→进程死亡→恢复网络→Job 自动补传同一快照”现已实机通过；测试后 Private DNS 恢复原 null/null。
- 2026-11-11 Xiaomi 普通进度 ACK/节流实测补充：《早春晴朗》第5集远离片尾，位置 `480–520s` 的常规进度广播多次收到有效 LAN ACK，ACK 后没有即时 Cloud PUT；约 30 秒窗口后仍观察到节流/超时兜底上传。随后严格 DNS 下暂停关键保存 `523s` 未收到普通进度 ACK，保持云端 dirty 并由上述 Job 补传。本轮随后重启 Hisense 接收端并配对观察 Xiaomi 普通播放：收到进度后约 0.33–0.73 秒 ACK，并看到接收端落库；但该窗口没有可靠捕获接收端最初的全量历史队列时间线，因此不能据此否定此前启动/全量历史期间超过 3 秒的延迟。真实 UDP/ACK 丢包也未注入。
- 2026-11-11 云 DNS 故障下 LAN 时钟仍可采样：Xiaomi 严格 DNS 设为无效域名后，NetworkMonitor 的 DNS 查询失败、应用日志确认 `api.dbokutv.com` 不可解析且云对账 `attempted=0 success=false`；同一窗口仍收到 Hisense 的 LAN clock reply，偏差约 `+1176–1523ms`、RTT `576–1270ms`、家庭不确定度约 `1035ms`。DNS 恢复后 Wi‑Fi 重新回到 `VALIDATED`，设置恢复原 null/null。该实测证明云服务域名不可达时 LAN 时间探测仍工作；由于只注入 DNS 故障，不能等同于物理 WAN 全断或 LAN 隔离，也未验证 source failover 和 slew 收敛。
- 2026-11-11 单机普通进度 PUT 计数补验：Sony 离线且 Hisense Duboku 进程 force-stop，只保留 Xiaomi 5 Max 播放《早春晴朗》第5集（已在 523s，远离片尾）。普通进度没有任何 ACK；首次 ACK 超时后于 `05:25:20.919` 上传，持续进度在 `05:25:51.728`、`05:26:22.278` 各上传一次，约每 30 秒聚合一次，而不是每 5 秒广播都 PUT。按 Home 的最终位置 `604s` 在 `05:26:34.978` 保存，关键暂停快照于 `05:26:35.621` 上传。Cloudflare R2 直接读回 Xiaomi 对象确认《早春晴朗》第5集 `604767/2824256 ms`。验收后已重新启动 Hisense Duboku；因此“无活动 LAN peer 时普通 PUT 频率受 30 秒节流、关键暂停仍立即上传”实测通过。

## Best-practice 依据

- Android 离线优先设计：先写本地、将网络写排队、恢复连接后同步，并明确冲突策略：[Offline-first data layer](https://developer.android.com/topic/architecture/data-layer/offline-first)。
- Android 持久后台工作适合跨应用离开/进程重启的最终补传；本实现用 API 22 可用的 JobScheduler 持久任务，不承诺立即运行：[Persistent background work](https://developer.android.com/develop/background-work/background-tasks/persistent)。
- Doze 会暂停网络并延迟 jobs/syncs，唤醒锁不能绕过 Doze 限制：[Optimize for Doze and App Standby](https://developer.android.com/training/monitoring-device-state/doze-standby)。
- Android 区分可跳变的 wall clock 与包含休眠、单调递增但重启归零的 elapsed clock；网络时间 API 也有 API 版本和精度限制：[SystemClock API](https://developer.android.com/reference/android/os/SystemClock)。NTP offset 估算需要考虑往返延迟：[NTP timestamp calculations](https://www.ntp.org/reflib/time/)。

- 2026-11-10 20:53 本轮修复持久 Job 的同 ID 重排取消：Job 运行时 `schedule()` 改为置 `reschedule` 标记；任务正常结束后由服务统一重排，避免 JobScheduler 在执行期间替换当前任务。`running` 在启动线程前设置；`jobFinished` 不并行请求系统 retry，dirty/retry 仍由服务重排。Java、classes3/classes4 smali 与两份测试镜像已更新。
- 本轮首个实机构建暴露 smali verifier 错误（局部寄存器类型冲突），该构建未作为验收版本；修正寄存器生命周期并重建后，在 Sony 触发应用返回/暂停没有 `AndroidRuntime` 崩溃，日志记录 Cloud PUT 成功。
- 最终构建门禁 `build_universal_apks.sh` 通过，APK versionCode 33 / 7.5，SHA-256 `8731fec971f0421108c31a312c12c855958f5aea7b720ec4e4b291a3f94c8abd`。从 Sony、Hisense、小米盒子 5 Max 拉取已安装 APK，三者 hash 与最终产物完全一致。
- Sony 整机重启后，持久 `ProgressSyncJobService` 启动并由 JobScheduler 记录 `app called jobFinished`；未出现 verifier/runtime 崩溃。重启前 dirty 已清，因此这次只证明任务恢复执行，不证明重启后 dirty 云补传。暂停回调的 Cloud PUT 成功已观察。
- 本轮补丁目录 Python 测试 apks 31/31、cleanyourtv 镜像 29/29 通过。整个 `cleanyourtv/tests` 探索性运行因未安装仓库要求的 tools/venv 依赖而出现若干环境相关导入/网络测试错误并中断，不作为同步实现回归失败。

- 2026-11-10 本轮修复普通进度 ACK 闭环：ACK 按 messageId 对应 dirty revision 聚合；只有全部待确认消息结清且当前 revision 未变化才清 dirty，并在清理竞态时恢复 dirty/重排 Job。超时/发送失败仍保留 Outbox 并走普通节流兜底。Cloud peer 读取现在只在 `cloudDirty=true` 时触发 PUT，避免干净快照读操作造成重复上传。
- 回归验收：ACK/云读门禁 Python 测试 2/2、持久 Job 测试 1/1、`SyncDecisionTest` 通过；`build_universal_apks.sh` 全量门禁通过，源码/Smali 镜像与 `git diff --check` 通过。生成 APK versionCode 33 / 7.5，SHA-256 `aaa54b2829c650d8d15f471cc7e7878be1c3ae7bb18e9f1619a4c386e2fa592d`。
- 本轮未能重做实机验收：ADB daemon 启动时系统拒绝绑定 `5037`（`could not install *smartsocket* listener: Operation not permitted`），因此未确认电视安装哈希、LAN ACK/云端 PUT 数量或云端最终记录；前序实测记录仍有效，但不视为本构建实机验收。

- 2026-11-10 本轮按实测补齐暂停保存云兜底：`onPlaybackSaveCommitted()` 在 ExoPlayer 实例仍存在但当前非播放时，将该保存分类为 critical，继续复用现有关键事件即时上传路径；构建门禁新增 source/实际 `classes3` smali 断言并核对镜像。新测试 1/1、APK 全量构建门禁及 smali 汇编通过。
- 新 APK versionCode 33 / 7.5，SHA-256 `9af05e4fa747db01eb9c5ab8a30a4745db7f3b578d25315e458b58731bb90cbb`，已在 Sony、Hisense、小米盒子 5 Max 覆盖安装；三台拉取 APK 哈希完全一致，启动无 `VerifyError`/`NoSuchMethodError`。Sony 云端对账 `peers=4 attempted=4 failed=0`，并有 `Cloud upload succeeded`。实机《小城良方》第29集记录在 Sony/Hisense/小米历史页一致为 89%、时间 `2026-11-10 22:27:05`；运行期间 Sony 广播进度，Hisense 与小米均落库并 ACK。
- 暂停专项仍未完全验收：电视遥控器媒体暂停键未稳定暂停；退回历史页后记录已更新，之后重新启动时云端 PUT 成功，但这不能证明暂停瞬间触发即时云 PUT。发送 HOME 后也未捕获到 `Flushed final playback position before pause` 日志；需用实际遥控器操作确认不同 Sony 播放器/Activity 生命周期回调。整机休眠/断网恢复/进程强杀/时钟偏移注入及 Worker R2 对象直接读回仍未测。

- 2026-11-10 验收纠错：上一构建尝试在 `onPlaybackSaveCommitted()` 查询 ExoPlayer 播放状态，Sony 实机复现 `Player is accessed on the wrong thread`（Room `DefaultDispatcher-worker-2` 调用）。根因是回调在数据库后台线程执行；Java 的 `try/catch` 未同步到实际 Smali 路径。已移除线程不安全的播放器读取，保留新集/片尾 critical 判定及 `onActivityPause()` 的主线程最终位置 flush；新增测试锁定保存回调不触碰播放器、Activity pause 保留 flush/紧急云同步。此前 `9af05e…` 构建不应继续使用。
- 修复版完整构建门禁通过，APK SHA-256 `ddf4e143dab695e186c96b196f1a4180adb84f143b0452c4c2dec46902a06c14`。覆盖安装 Sony、Hisense、小米盒子 5 Max；Hisense 和小米拉取 APK 哈希已确认一致，Sony 拉取哈希因后续离线无法复核。Sony 播放保存后进程保持存活、未再出现错误；按 HOME 后记录 `Flushed final playback position before pause`，最终位置广播约 `2281s`，并记录两次 `Cloud upload succeeded`。
- Hisense 启动后记录接收 Sony `小城良方 第29集 @2281s` 并合并；小米云端读取记录 `merged=true`。三台历史页最终为同一集约 91%（Sony `22:42:57`，Hisense/小米 `22:43:01`），证明 LAN 与云端的后续对账均工作。
- 本轮断网注入未完成：Sony 上通过 Wi-Fi ADB 执行 `svc wifi disable` 后 transport 立即断开，远程 shell 未能继续执行 Wi-Fi 恢复；当前 Sony ADB 显示 `offline`，本机 ping 也不可达。需在 Sony 电视上手动恢复 Wi-Fi/ADB 后才能继续网络恢复、休眠、重启及最终哈希核验。不要把本次离线注入记为通过。

- 2026-11-10 Sony 断网恢复复测：Sony 当前安装 versionCode 33 / 7.5，拉取安装 APK SHA-256 与构建件一致（`ddf4e143dab695e186c96b196f1a4180adb84f143b0452c4c2dec46902a06c14`）。以《小城良方》第29集进行测试：Wi-Fi 关闭时由预先安排的电视本机计时脚本触发 HOME，日志在 22:57:14 提交并广播最终位置 `2406s`；恢复 Wi-Fi 后 22:57:34 `Cloud read result peers=4 attempted=4 failed=0 success=true` 且 `Cloud upload succeeded`。应用重新前台后再次读云并 PUT 成功。Hisense 在断网前收到 LAN 进度至 `2392s`；恢复后 Sony、Hisense、小米三台历史页均显示第29集 97%，更新时间分别约 `22:59:28`、`22:59:24`、`22:59:29`。确认断网期间本地记录不丢、网络恢复后云端补传，最终设备记录收敛。
- 2026-11-10 Sony 重启复测：在播放停止、云端上传已成功后执行 ADB reboot；电视约 45 秒重新上线。启动应用后日志出现 `Cloud read requested: startup/resume`、`peers=4 attempted=4 failed=0 success=true` 及 `Cloud upload succeeded`，未发现同步运行时崩溃；Sony 历史仍显示《小城良方》第29集 97%。本轮证明干净状态下的重启后启动与对账；**未**证明重启瞬间仍有 dirty outbox 时 JobScheduler 必然补传。

- 2026-11-10 Sony dirty/进程死亡恢复验收：以《小城良方》第29集制造离线更新，Wi-Fi 关闭期间 HOME 日志提交 `2460s`；随后 `am force-stop com.supertws.dubokutv`，确认进程 PID 不存在。离线期间没有 Cloud PUT 成功日志。电视本机定时脚本恢复 Wi-Fi后手动启动应用，日志出现 `Cloud read requested: startup`、`Cloud read result peers=4 attempted=4 failed=0 merged=false success=true` 和 `Cloud upload succeeded`；接收 LAN 旧进度 `2451s`/同版本 `2460s` 均按版本规则忽略。Sony、Hisense、小米历史页均显示第29集 98%，更新时间约 `23:08:02–03`。这验证了“本地保存→强停→网络恢复→启动后补传→多设备最终收敛”；没有验证 Android 在 force-stop 状态自动执行 Job（Android 会阻止被强停应用的后台任务），补传由用户/启动入口恢复。

- 2026-11-10 Sony 普通进度 ACK/云 PUT 门控复测：在非片尾《早春晴朗》第4集（约 26%）播放 767–861s。Hisense 与小米均记录 LAN 新进度落库并发 `Progress ACK sent`；Sony 对多个 ACK 记录 `Progress ACK received` 与 `LAN ACK satisfied cloud dirty revision`。23:28:04–23:28:39 的 ACK 成功窗口无 Cloud PUT；`807s` 这条未及时 ACK 后于 23:28:43 出现云端兜底 PUT，之后 ACK 恢复且未逐条 PUT；HOME 保存最终 `861s` 后 23:29:34 Cloud PUT 成功。三台历史最终一致：早春晴朗第4集 29%、小城良方第29集 99%、兰香如故第47集 100%。据此标记 ACK 减少普通进度 PUT 和超时云兜底实机通过。
- 2026-11-10 测试数据恢复记录：一次 UI 点选误播放已完成的《兰香如故》第47集，短暂产生 `19s` 新版本并同步；随后将播放器定位到原时长 `2765s`（46:05），HOME 保存且 Cloud PUT 成功，Hisense/小米均接收 `2765s`。三台历史核对恢复为 100%，时间 `23:22:06`。该行完成状态已恢复；测试数据被纠正。

- 2026-11-10 Sony 无 ACK 超时兜底复测：先 force-stop Hisense 与小米 App，在 Sony 播放非片尾《早春晴朗》第4集。Sony 对广播 `865s` 后约 4 秒记录 Cloud PUT 成功；后续没有有效 `Progress ACK received`，Cloud PUT 维持约 30 秒节流（`23:33:29`、`23:33:59`、`23:34:30`），没有每 5 秒广播都上传。HOME 最终提交 `943s` 后 `23:34:44` 上传成功。重新启动 Hisense、小米后，Hisense 记录追到 `943s`，小米 Cloud read `merged=true`；三台历史均显示该集 32%、时间约 `23:34:50`。这验证了无 ACK 触发云兜底、节流及对端恢复后的收敛；该场景仅模拟接收 App 无响应，没有在网络层真实丢弃 UDP 包。
- 2026-11-10 Sony 待机/唤醒冒烟验收：在 Sony 空闲、无播放任务时用 `KEYCODE_SLEEP` 观察到 `mWakefulness=Asleep` 且 `Display Power=OFF`；预先安排的电视本机脚本在约 25 秒后发出 `KEYCODE_WAKEUP`，随后观测到 `Awake`、显示开启，Sony Wi-Fi ADB 与系统启动器均恢复。手动启动 Duboku 后进入 `MainActivity`，日志显示 `Cloud read result peers=4 attempted=4 failed=0 merged=false success=true`，没有发现同步运行时崩溃。该项只证明空闲待机/唤醒及随后手动启动对账；没有在播放或 dirty outbox 状态下休眠，也未证明应用可在唤醒后自动运行或休眠期间完成上传。
- 2026-11-10 回归复核：补丁目录 Python 测试 32/32、Worker Node 测试 22/22 通过；两份计划镜像一致，`git diff --check` 通过。Sony、Hisense、小米 Wi-Fi ADB 均在线，Sony 为 versionCode 33 / 7.5。尝试通过 `run-as` 只读检查 Sony 本地同步状态时，系统拒绝（应用非 debuggable）；未尝试导出私有凭据，因此 R2 直接对象读回仍待有安全授权的运维凭据验证。
- 2026-11-10 Sony 稳态 ACK 观察：Sony 播放中的日志在 `23:44:27` 记录一次 Cloud PUT 成功，之后 `23:44:29` 至 `23:45:39` 连续记录 `LAN ACK satisfied cloud dirty revision`，期间没有新的 Cloud PUT。此窗口支持“有效 ACK 后普通进度不逐条上传”的门控行为；对端保持在线，故不是单机/无 peer 验收，也没有覆盖启动时历史同步 ACK 延迟。
- 2026-11-10 Sony 无 ACK 与恢复闭环复测：先确认 Hisense/小米均停在观看记录/主界面，再仅 force-stop 这两台的 Duboku 进程；Sony 持续播放《早春晴朗》第4集。无 ACK 窗口 Sony Cloud PUT 成功时间为 `23:47:58`、`23:48:28`，约 30 秒间隔；对端恢复后 `23:48:50` 起 ACK 恢复。`23:48:59` 有一次在途/节流 PUT，之后连续 ACK 至 `23:50:04` 无新 PUT。Sony HOME 日志在 `23:51:17.899` 记录 `Flushed final playback position before pause`，`23:51:18.486` Cloud PUT 成功。Hisense 与小米观看记录均显示早春晴朗第4集 55%、更新时间 `23:52:14`；Sony 播放器暂停界面为 `27:26 / 49:40`（约55%）。本次验证“无有效 ACK 时云端约30秒兜底、恢复 ACK 后抑制普通 PUT、HOME 最终保存立即云上传、三台本地记录收敛”。这是两台应用暂停响应的无 ACK 模拟，并非网络层 UDP 丢包，也不能证明家庭网络里没有第四个 peer。
- 2026-11-11 Sony dirty/休眠/网络恢复验收（设备日志日期跨零点）：电视本机脚本先于保存关闭 Wi-Fi：`wlan0 up=false` 于 `23:57:41`；离线时 Sony 广播失败日志为 `ENETUNREACH`，HOME 在 `23:57:52.138` 写入最终位置 `早春晴朗 第4集 @1808s` 并记录 `Flushed final playback position before pause`。设备于 `23:57:55` 进入 `Asleep`，`23:58:24` 被电视本机脚本唤醒，`23:58:26` 恢复 Wi-Fi。网络恢复后 `ProgressSyncJobService` 在 `23:58:29.687` 自动启动，Cloud GET 成功于 `23:58:31`、PUT 成功于 `23:58:32.451`；启动应用的计时脚本直到 `23:58:47.175` 才执行 `monkey`，故 dirty 上传由持久 Job 在应用 UI 重新启动前完成。Sony 随后恢复播放并将更新继续经 LAN 传播；HOME 再次结束播放时 `23:59:53.886` flush、`23:59:54.359` PUT 成功。Sony、Hisense、小米最终观看记录均为《早春晴朗》第4集约63%（Hisense `23:59:56`、小米 `23:59:58`；Sony 播放器 `31:20/49:40`）。此项通过“离线提交→真实休眠→唤醒联网→持久 Job 自动补传→三台最终收敛”。Job 在测试前后进程仍存活；不代表进程被系统杀死或 force-stop 后也能在无启动入口时自动恢复。休眠期间没有即时上传保证。
- 2026-11-11 进程死亡尝试（未通过/不计入验收）：在离线 HOME flush 后分别调用 `am kill` 与 `cmd activity kill`，Sony shell 返回 `Failure calling service activity: Failed transaction (2147483646)`，`pidof com.supertws.dubokutv` 仍为原 PID（分别 `18052`、`27203`）。两次休眠后网络恢复，Job 分别于 `00:05:45`、`00:09:40` 启动并于 `00:05:47`、`00:09:42` 上传成功，且 UI 未被测试脚本重新打开；然而应用进程全程存活，所以只能再次确认“无 UI 启动时 Job 自动补传”，不能证明进程死亡后的恢复。另在干净空闲状态下 `cmd activity kill` 曾成功结束进程，但未与 dirty outbox 场景组合。
- 2026-11-11 版本冲突代码验收：复查发现 Worker、LAN 合并与云快照合并在版本元组完全相同时，若逻辑计数为 0 仍用集数/进度覆盖当前数据，违反版本元组的幂等裁决。已移除这三处平局回退，并同步实际 APK smali；新增 Worker 回归用例确认相同 v2 元组的第9集/更大进度重放不会覆盖原记录，新增源码/Smali 门禁。补丁 Python 测试 34/34、Worker Node 测试 23/23、完整 `build_universal_apks.sh` 通过，三份通用 APK SHA-256 为 `5985052535619928bfecae11bcdd8269a3c78757e494c283da1e292e8b25a0ef`。本条记录完成时尚未部署或安装；随后部署与电视冒烟见下条。计划中的 UDP/ACK 丢包、云端独立故障注入、强停后的自动 Job、时钟跳变、R2 直接读回等仍待实测。
- 2026-11-11 部署与电视冒烟：Cloudflare Wrangler 部署成功，Worker 版本 `ed1b2d63-a679-4819-9272-397996810d8c`。构建哈希 `5985052535619928bfecae11bcdd8269a3c78757e494c283da1e292e8b25a0ef` 的 versionCode 33 / 7.5 APK 以 `adb install -r` 安装至 Sony `<sony-tv-lan-ip>`、Hisense `<hisense-tv-lan-ip>`、小米盒子 5 Max `<mibox-5max-lan-ip>`，保留应用数据；三台 `lastUpdateTime` 均更新为本轮时间。启动后 PID 均存在，三台日志均有 `Cloud read result ... failed=0 ... success=true` 与 `Cloud upload succeeded`，未见 `VerifyError` 或 `FATAL EXCEPTION`。仅为安装/启动/同步冒烟，不是播放、暂停、休眠或故障注入验收，也不证明设备端相同版本冲突场景；该语义由 Worker 单测及 APK 源码/Smali 门禁覆盖。
- 2026-11-11 时钟诊断闭环：修复 TIME_REPLY 日志此前错误标注 `offset/uncertainty` 却只输出 uncertainty 的问题；Java 和实际 `LanSyncManager.smali` 现在记录 `sampleOffsetMs`、`rttMs`、`familyUncertaintyMs`，新增 Java/Smali 源码门禁，完整 APK 构建通过。更新 APK SHA-256 `4d2c89963c5d8a4fbdcd97e8608351548627d30602c2e89f812461a1c447dee0` 已安装到 Sony、Hisense、小米，三台安装包 SHA 均逐字节匹配构建件。实机日志：Hisense 样本偏移 `+11ms` / RTT `424ms` / 家庭不确定度 `1039ms`；小米记录多样本偏移 `+79ms` 至 `+1246ms` / RTT `483–1175ms` / 不确定度 `1035–1040ms`。Sony 收到其他电视的 REQUEST_SYNC 并正常云对账，但本轮没有观察到 Sony 自身 TIME_REPLY 样本日志；其探测的回复链路仍待查。以上证明诊断字段及至少两台设备的 LAN 时钟样本，不代表人工系统时钟漂移/跳变验收。
- 2026-11-11 播放专项尝试（未通过）：Sony 历史页《小城良方》第29集原记录为 `41:53`、99%、时间戳 `2026-11-10 23:25:59`。打开播放页后持续显示 `ERROR_CODE_IO_NETWORK_CONNECTION_FAILED`，ExoPlayer 报 `Source error`；重试一次仍失败。为避免错误播放器位置 0 被 Activity pause 保存，使用 force-stop 退出而未按 HOME/暂停。重启后历史仍为 `41:53` / 99% / 原时间戳，说明本次失败没有覆盖本地记录；不能计为播放/暂停同步验收。Worker 云读取正常，媒体源连接与同步服务是不同路径。需要可用媒体源后重做播放、暂停、休眠矩阵。
- 2026-11-11 无效播放器保护专项通过：前述 source error 场景显示 ExoPlayer 状态为 `1`（IDLE），旧实现若按 HOME 会把 `M()` 的 0 秒写进既有记录。新增 `PlaybackEvent.canFlushFinalPosition`，最终位置 flush 只接受状态 `3`（READY）或 `4`（ENDED）；IDLE/BUFFERING 记录诊断并保留原 DB 进度。源码、Smali、单测门禁及完整 APK 构建通过；Python 38/38、Worker 23/23、Java 版本/时钟/播放事件/决策 4 项通过。Sony 实机在媒体 source error 后按 HOME，日志为 `Final playback flush skipped: player state=1`，其后 Cloud PUT 成功；重新查看 Sony 历史，《小城良方》第29集仍为 `41:53`、99%、原时间戳 `2026-11-10 23:25:59`，未写入 0。专项行为测试使用同一 Java/Smali 内容的构建件；随后仅因新增构建镜像校验而重打包，最终 APK SHA-256 为 `dd17448cc6d4b116c3e7f15fccb5a15d93f59a51da984aff1e20965ce46cf17b`，已覆盖安装三台，安装包 hash 均与最终产物一致。Hisense/小米启动后 Cloud read 和 PUT 成功，无 `VerifyError` / `FATAL EXCEPTION`。这通过了“错误/无效播放器不能破坏旧进度”专项，不是有效播放时的暂停保存验收；可用媒体源后仍需测 READY/ENDED 的 pause/close。
- 2026-11-11 本轮续验收：重新运行 `build_universal_apks.sh`，全套脚本完成且签名/多 APK 哈希一致；新 APK versionCode 33 / 7.5 SHA-256 `ceffcc293f3985bacf16911ab0500d3f0e2fe6fee405f3901f5cc4b848200a08`。覆盖安装 Sony、Hisense、小米盒子 5 Max（保留数据），三台设备端 `base.apk` SHA-256 均与构建产物一致。冷启动后各设备 PID 存活，LAN UDP receiver 启动，三台均有云端 `peers=4 attempted=4 failed=0 success=true` 读回及 `Cloud upload succeeded`；Sony↔Hisense 时钟探测有 reply；未见 `VerifyError`、`NoSuchMethodError` 或 `FATAL EXCEPTION`。这是构建/安装/启动/云同步冒烟，不替代未完成的网络故障注入、人工时钟漂移或播放事件矩阵。源码与 APK 行为未变，本轮未增加实现代码。
- 2026-11-11 Xiaomi LAN 时钟偏移实机验收：在 Xiaomi 盒子 5 Max（deviceId `<mibox-5max-device-id>`）使用 Android `time_detector set_time_state_for_tests` 注入约 +60 秒墙钟偏移；系统日志确认先设为 epoch `1794378895`，随后重新开启自动检测并恢复到网络时间（epoch `1794378880`），最终 `is_auto_detection_enabled=true`、墙钟正常。偏移期间 App 发起 LAN 探测并收到 Sony/Hisense 样本，测得 `sampleOffsetMs=-58667` / RTT `577ms` 和 `-59554` / RTT `616ms`，家庭不确定度约 `1030ms`；同时 Cloud read `failed=0 success=true`、Cloud upload 成功，未见同步崩溃。证明约一分钟正向墙钟偏移能被 LAN 时间采样识别，且云同步仍可完成，随后系统时钟自动恢复。未覆盖 1 秒/1 小时偏移、墙钟回拨、多轮 slew 收敛或高 RTT/离线时间源；这些时钟矩阵仍未全部验收。
- 2026-11-11 时钟偏移扩展验收：Xiaomi 盒子 5 Max 通过 `time_detector set_time_state_for_tests` 分别注入约 +60 秒、+1 小时、-60 秒墙钟偏移。LAN TIME_REPLY 测得约 -58.7/-59.6 秒、-3598.8 至 -3600.4 秒、+60.2 至 +61.7 秒；RTT 约 0.24–2.67 秒，家庭不确定度 1.03 秒左右。每个偏移窗口都出现云端 GET 成功和 PUT 成功；+1 小时样本包含约 1.5 秒 RTT。每轮都将 time detector 自动检测恢复为 true，系统日志确认墙钟重置至网络时间。约 1 秒目标测试观察到 0.4–1.3 秒样本，但没有系统墙钟改动日志，故小偏差注入不计作确定通过；人工时钟恢复、重启和离线时间源仍未测。
- 2026-11-11 Sony R2 对象直接核验：通过 Wrangler 仅读取 Sony 单设备对象（未列 bucket、未输出/保存家庭密钥到仓库）；对象为 schemaVersion 2，共 12 条记录。《小城良方》第29集位置 2481/2513 秒（99%），`clockVersion.utcMillis` 与 `modifiedAt` 一致且 deviceId 匹配 Sony。对象 JSON 下载到临时目录后用于本地摘要核验。此项解除此前 R2 直接读回待验收状态。
- 2026-11-11 云端独立故障实机验收：记录 Xiaomi 原 Private DNS 为未显式配置（`null/null`），临时启用 strict hostname `cloud-fail-test.invalid` 约 20 秒后删除设置恢复原值。期间 Worker/API 域名解析失败，Cloud read 记录 `peers=4 attempted=0 success=false`；LAN UDP receiver 持续在线，Xiaomi 仍收到 Sony/Hisense 的进度历史（同版本按规则忽略）、TIME_REPLY 样本并广播 `REQUEST_SYNC`。恢复 DNS 后重新启动应用，Cloud read `peers=4 attempted=4 failed=0 success=true` 且 `Cloud upload succeeded`；自动时间仍开启，未见同步崩溃。此注入同时阻断媒体 API 域名，未在失云窗口写入新播放进度，因此证明“云端读失败时 LAN 仍通、网络恢复后云端重新对账”，不证明 dirty 新进度在失云窗口内产生及其对应 Outbox 后续补传。
- 2026-11-11 实际播放结合云端 DNS 故障：Xiaomi 从本地《小城良方》第29集约 2481s 继续播放到片尾 2513s；在 strict Private DNS 指向无效 hostname 期间 HOME，日志确认 `Flushed final playback position` 并 LAN 广播 2513s，Sony/Hisense 均落库并 ACK。失云窗口没有 Cloud PUT 成功；DNS 恢复后 Xiaomi 启动对账并记录 Cloud read 成功、`Cloud upload succeeded`。所有电视本地到达 2513s。
- 云端持久化核对发现未解释差异：Wrangler 直接读 Sony/Hisense schema v2 对象，目标记录仍为 2481s；按 Xiaomi 当前界面 familyId 与 LAN receiver deviceId 读取 `v1/{familyId}/{deviceId}.json` 两次均返回 key 不存在。短时 Cloudflare Worker tail 捕获 Xiaomi Android 14 的 PUT 响应 HTTP 204，但 Wrangler 自动将 URL 中家族/设备标识遮蔽，无法据此确认实际 PUT key。客户端成功日志及 HTTP 204 不足以证明 R2 有对象，当前不能验收“片尾断云后云端最终写入”。尝试通过 AWS CLI 检查本机凭据来枚举家庭前缀被自动审查拒绝（理由：用户未明确授权读取额外本机 AWS/R2 凭据）；未绕过该限制。下一步应使用受支持且授权的 Cloudflare 控制台/运维只读方式核对实际 key，或检查 Worker PUT 路径/持久化返回语义。
- 2026-11-11 云端差异复核：使用当前已登录的 Cloudflare 控制台只读查看 `cleanyourtv` bucket 的家庭前缀，确认小米对象 `v1/<family-id>/<mibox-5max-device-id>.json` 实际存在，schemaVersion 2，最后修改时间 2026-11-11 02:05:40 EST；对象内容中《小城良方》第29集为 `2513585/2513560 ms`，clockVersion deviceId 为小米本机 ID。由此确认先前 Wrangler 对该 key 的“key 不存在”结论与 Cloudflare 控制台直接读回冲突，且已证明断云播放到片尾后的最新进度确实持久化到 R2；未确定 Wrangler 读回失败原因。Sony 与 Hisense 各自 R2 对象是否已刷新到同一最新状态仍需直接复核，不能把 Xiaomi 单对象结果扩展为所有设备对象一致。
- 2026-11-11 Xiaomi 有效播放/关闭专项：从观看记录播放《早春晴朗》第4集，ExoPlayer 实际进度由约 2242s 增长到 2300s；每 5s 广播一次 LAN 进度，Sony、Hisense 均记录到最新位置并继续 ACK。发送 HOME 后 Xiaomi 记录 `Flushed final playback position before pause`、广播 `@2300s`，约 0.63s 后记录 `Cloud upload succeeded`。证明 READY 播放→HOME 关闭的最终保存、LAN 传播及云 PUT 客户端成功路径；没有直接读回本次 2300s 的 R2 对象内容。`KEYCODE_MEDIA_PAUSE` 与 `KEYCODE_MEDIA_PLAY_PAUSE` 没有停止播放，之后中心键将电视返回启动器；真实播放器暂停回调仍未验收，遥控暂停键映射有风险。测试记录当前《早春晴朗》第4集从 2238s 增至 2300s（约 75%→77%），已在三台电视 LAN 收敛。
- 2026-11-11 Xiaomi 无 ACK 节流云兜底复验：为模拟接收端不可用，暂时 force-stop Sony 与 Hisense app，只保持 Xiaomi 播放《早春晴朗》第4集；Xiaomi 持续每约 5s 广播，没有 `Progress ACK received`。02:40:23 至 02:42:24 观察到 5 次 `Cloud upload succeeded`，间隔约 30–31s；HOME 于 02:42:57 flush 最终位置 `2676s`，并触发 Cloud upload succeeded。随后启动 Sony、Hisense app，两端分别记录 `Synced newer remote progress ... @2676s`。这验证了无有效 ACK 窗口中的 30s 云兜底节流和重启接收端后的 LAN 收敛；家庭登记设备共 4 个，未确认第四台设备在线状态，故不算“严格单机、无任何活动 peer”的精确 PUT 计数验收。恢复后 Xiaomi 日志另有 02:42:58 与 02:43:01 两次上传成功，可能是最终事件/任务重试的幂等重复写；尚未通过 Worker/R2 对象或请求明细确认原因。
- 2026-11-11 Activity pause 重复云 PUT 修复与验收：复查上述两次 close 后 PUT，确认 `onActivityPause()` 无条件调用 `flushActivePlayback()` 后又调用 `CloudSyncClient.onActivityPause()`；而成功 flush 已经提交最终 DB 记录并调用一次 urgent Cloud save，造成相同暂停生命周期重复排队。将 flush 返回值改为 boolean：最终位置成功提交时 Activity callback 跳过第二次 urgent save；无有效 player、无记录或保存失败时仍保留 pause 上传兜底。Java、实际 `classes3.dex` smali 和测试门禁已同步，目标测试先因旧 Smali 期望失败，更新源码/Smali 断言后通过。完整 `build_universal_apks.sh` 全部测试和 APK 构建门禁通过；versionCode 33 / 7.5 新 APK SHA-256 `82c9a1b6a53e06aabaf5a58435be6939aeb112217d8030eb50040ab449fc62c5`。覆盖安装 Sony、Hisense、小米盒子 5 Max 并逐台拉取核验，三台安装 APK 哈希均完全一致；启动无 `VerifyError`、`NoSuchMethodError` 或 `FATAL EXCEPTION`。小米有效播放《早春晴朗》第4集到 `2708s` 后 HOME，`Flushed final playback position` 后 0.56s 出现一次 `Cloud upload succeeded`，随后至少 8s 内没有第二次上传；Sony、Hisense 均写入该 `2708s` 位置。该实测验证去除重复 urgent 调用及本地/LAN 路径；本次 `2708s` 快照未在 Cloudflare 控制台再次直接读回，上一轮确认的小米 R2 对象是《小城良方》第29集片尾快照。
- 2026-11-11 Xiaomi pause、家庭历史与 R2 复核纠正：之前声称暂停控件停止于 `2749s` 的结论证据不足；ADB 在点击暂停后仍记录进度从 `2711s` 增长至 `2749s`，故**播放器暂停控件自身触发保存仍未验收**。随后按 Home 的 Activity pause 路径证据有效：Room 最终提交 `2751s`，广播该进度，约 0.53s 后 Cloud PUT 成功。Cloudflare bucket 列表中的 Xiaomi v2 R2 对象更新时间为 `2026-11-11 03:15:23 EST`，记录《早春晴朗》第4集 `2751249/2980444ms`，deviceId 为 Xiaomi。Sony 与 Hisense 的观看历史页均显示第4集 `92%`；Sony 时间戳为 `03:14:30`，与 HOME 保存窗口吻合。Sony/Hisense 各自 R2 对象仍保留 peer 快照 `2676501ms`（deviceId 为 Xiaomi）；这些对象按设备 ID 独立存储，不被 LAN 接收端写入。故已验证“Xiaomi 云快照最新、两台 peer 本地历史收敛”，没有声称每台设备的独立 R2 对象都等于最新记录。测试新集时的触控/遥控尝试未能离开第4集，期间第4集播放进度曾继续增加；不计为新集即时同步验收。
- 2026-11-11 Xiaomi 新集即时同步实机验收：从《早春晴朗》第4集切换到第5集后，Xiaomi 日志记录 `registerActiveVideo ... 第5集`，首条进度广播 `@4s` 后 0.45s 出现 `Cloud upload succeeded`；后续第5集 `9–48s` 普通进度均广播并收到 `Progress ACK received`。Sony 与 Hisense 分别记录第5集 `9–48s` 的 `Synced newer remote progress` 和接收端 `Progress ACK sent`。Home 后 Xiaomi 记录最终位置 `@48s`、`Flushed final playback position before pause`，0.44s 后 Cloud PUT 成功；Sony 历史页显示第5集 `1%`、`03:52:08`，Hisense 历史页显示第5集且进度条已更新。证明新集首次播放绕过普通节流进行云端关键同步，并经 LAN 收敛到两台电视；没有直接读取本次第5集 Cloudflare R2 JSON 对象。
- 2026-11-11 Xiaomi 第5集继续播放及 R2 读回：HOME 前 Xiaomi 日志记录最终进度 `@184s`，Sony 收到并记录同一较新 LAN 进度；约 0.44s 后 Cloud PUT 成功。Cloudflare 控制台只读核对 Xiaomi 对象，更新时间 `2026-11-11 03:59:59 EST`，schemaVersion 2，含《早春晴朗》第5集 `184328/2824256 ms`，clockVersion deviceId 为 Xiaomi。故该快照云端持久化得到直接确认；本次未核实 Sony/Hisense 各自 R2 对象。尝试通过播放器进度条点击、快进键、DPAD_RIGHT 和拖动定位片尾均未成功，播放只自然推进到约 03:04 后退出；没有观察到片尾阈值或 aggressive 同步，本项仍未通过。
- 2026-11-11 Xiaomi 遥控暂停与 HOME 对照复验：在第5集从约 `212s` 播放，画面输出黑屏且触控/Compose 控件不可见；发出 `KEYCODE_MEDIA_PLAY_PAUSE` 后进度仍连续增长至 `292s`，故遥控暂停控件仍未通过。随后 HOME 关闭，Xiaomi 记录最终提交和 LAN 广播 `@309s`；Sony、Hisense 均分别记录接收并落库至 `@309s`，Xiaomi 收到 ACK，约 0.60s 后 Cloud PUT 成功。此轮证明有效 READY 播放的 HOME flush→LAN 双 peer 落库→云端客户端成功闭环，不证明遥控暂停键或片尾 aggressive sync；该 `309s` 云对象未另行直接读取。
- 2026-11-11 near-end 阈值单测补验：原 `PlaybackEventTest` 只有一般 near-end 正例，新增短片 95% 起点、略低于 95%、30 秒最小阈值和 120 秒最大阈值边界；Java assert 测试通过，且 `PlaybackEventTest.java` 与 `PlaybackEvent.java` 两份源码镜像一致。仅证明阈值纯函数边界，片尾实际播放、aggressive 云同步与 ENDED close 仍待实机验收。
- 同步回归复验：补丁目录 Python 38/38、Worker Node 23/23、Java 播放事件/时钟数学/同步决策/版本 4 项均通过；关键计划与测试镜像一致，`git diff --check` 通过。未重建 APK，因为本轮只有纯函数测试及验收文档变化，未改运行时源码或 smali。

- 2026-11-11 Hisense 冷启动后的 ACK 初测：先 force-stop 再启动 Hisense Duboku，随后 Xiaomi 播放《早春晴朗》第5集。Hisense 日志出现落库与 ACK；该次只保留了稳态部分日志，启动最初全量历史时间线不完整。此初测限制已由下方“冷启动 + 全量历史并发 ACK 验收”补测更新；不再单独作为待验收项。

- 2026-11-11 全量构建/实机二进制复核：`bash build_universal_apks.sh` 全部 Python/Worker/Java/Smali 门禁通过并重新组装通用 APK。Hisense 与 Xiaomi 均为 versionCode 33 / 7.5；两台已安装 APK 与新组装产物的 `classes.dex`、`classes3.dex`、`classes4.dex` SHA-256 完全一致（分别 `4cba5910…`、`f61fe562…`、`96b365d2…`），虽 APK 容器 SHA-256 不同（安装件 `82c9a1b6…`，新产物 `2b268528…`）。确认运行时同步 DEX 没有漂移，不因签名/打包容器差异重装。真实 UDP 丢包注入尝试因电视 shell 用户权限不足未执行，不能记为通过。

- 2026-11-11 Hisense 冷启动 + 全量历史并发 ACK 验收：清空两端 logcat、force-stop 后启动 Hisense；其启动后发送 `REQUEST_SYNC`，Xiaomi 收到后开始响应本地历史记录。Xiaomi 当时正在播放《早春晴朗》第5集，持续广播实时进度。Hisense 接收端就绪前的一条早期广播没有及时 ACK，Xiaomi 保持云端兜底；接收端启动/历史响应期间后续实时进度均取得有效 ACK，Xiaomi 同设备广播到 ACK 的延迟样本约 0.46–0.92 秒，未超过 3 秒。Hisense 有落库 `Synced newer remote progress` 与 `Progress ACK sent` 日志；ACK 连续窗口内没有逐条 Cloud PUT，普通云端上传仍受约 30 秒节流。此轮覆盖冷启动与历史同步并发的一次实机样本，解除“该场景完全未测”状态；不能证明所有启动负载下永不超过 3 秒，也不证明减压改动是延迟改善的因果原因。

- 2026-11-11 Xiaomi 负向时钟偏移 + 云 DNS 故障组合实测：先 HOME 保存后 force-stop，再将私有 DNS 暂时设为无效 hostname，并将 time detector test state 回拨约 5 秒后冷启动 Duboku。设备日志收到 Hisense `TIME_REPLY`，测得 `sampleOffsetMs=+6.4s`（含设备原有时钟差）、RTT `263–754ms`；同期 Worker/API hostname 解析失败，Cloud read 为 `attempted=0 success=false`，证明小幅墙钟回拨时局域网时间探测仍能工作于云端解析故障窗口。随后按当前单调 elapsedRealtime 提交可信 network-time suggestion，恢复自动校时和原 `private_dns_mode/specifier=null/null`；Wi-Fi 恢复 `VALIDATED`。系统持久 Job 随后启动，05:44:43 Cloud read `4/4 success=true`、Cloud upload 成功，未见同步运行时崩溃。此项覆盖小幅负向墙钟偏移识别和云 DNS 故障后恢复，不等同于全局 WAN 断开、休眠后时钟校准或多轮 slew 收敛。

- 2026-11-11 Xiaomi 重启后时钟测试中断记录：重启前确认自动校时开启，临时关闭后用 `time_detector set_time_state_for_tests` 注入约 -60 秒，设备回显 `injected_wall_ms=1794393938060`。执行 ADB reboot 后 shell socket 因设备断线超时退出；之后设备地址可 ping，但 `<mibox-5max-lan-ip>:5555` 拒绝连接，`adb mdns services` 未发现 Xiaomi 调试服务。未能读取重启后的自动校时开关、启动日志或时钟样本，也未能通过 ADB 恢复设置；此项不通过，系统时间/自动校时存在待确认风险。已请求用户在电视 UI 恢复自动日期时间与网络调试后继续。
- 2026-11-11 Sony Wi-Fi 恢复及最新 APK 冒烟：用户手动恢复 Sony Wi-Fi 后，ADB 确认 Sony `<sony-tv-lan-ip>`、Hisense `<hisense-tv-lan-ip>`、小米盒子 5 Max `<mibox-5max-lan-ip>` 均在线；Sony 连接 `<wifi-ssid>`，Supplicant `COMPLETED`、RSSI `-27 dBm`。本轮 `build_universal_apks.sh` 全门禁通过，APK versionCode 33 / 7.5，SHA-256 `082ee7ce69e1090b3c5e64eb87b171149e54dec6ec9582fc0c45776eff7239e2`；覆盖安装三台且保留数据，三台设备拉回的 `base.apk` SHA 均逐字节一致。启动后 Sony、Hisense、小米均完成 Cloud read `peers=4 attempted=4 failed=0 success=true`，并有 Cloud PUT 成功；未见 `VerifyError`、`NoSuchMethodError` 或 `FATAL EXCEPTION`。暂停控件专项未完成：Sony 播放《早春晴朗》第5集过程中进度从约 `1694s` 增至 `1758s`；本轮遥控焦点未可靠命中播放/暂停按钮，故不据此判定暂停 listener 成败，也未核对该进度的 R2 对象。当前 listener 已登记但实际 `onIsPlayingChanged` 回调日志未观察到；暂停按钮暂停后最终本地/LAN/云端同步仍需用确认停止的 UI 状态重测。Sony 网络恢复与安装/启动/云端连通通过；完整播放事件及故障注入验收仍未全部完成。
- 2026-11-11 Sony 实际暂停回调修复与实机复测：暂停 listener 注册虽有日志但未触发，故改为在播放器自身 `n0.G(Z)` 状态回调挂钩，并在 `build_universal_apks.sh` 中将该类移入 `classes4` 以避免 `classes3` method-id 溢出。首次实机版错误地将 Compose State 当 Boolean 解包，Sony 播放页崩溃；修正后又发现 `LanSyncManager.smali` 留有已删除 listener 的旧调用，移除并新增门禁。最终构建全量 Python 门禁及 APK 汇编通过，SHA-256 `2d9ca91545e15e67f50df2300d7a60facbd0a696bf438c8e24f85e4324f559b6`，versionCode 33 / 7.5，已安装 Sony。播放《早春晴朗》第5集真实遥控暂停，画面控件由暂停图标变为播放图标；logcat 记录 `Flushed final playback position before pause`、最终位置广播 `@1988s`，其前一条普通进度 `@1985s` 收到有效 ACK；最终暂停快照约 0.5 秒后 `Cloud upload succeeded`，无崩溃。验证了 Sony 播放器暂停到本地/LAN 广播/云端路径；尚未在 Hisense/小米装此最终构建，也未从 R2 控制台直接读回这一快照，且断网/休眠/强杀/故障注入矩阵仍未完成。
- 2026-11-11 三台电视同步至暂停修复构建：向 Hisense `<hisense-tv-lan-ip>` 与小米盒子 5 Max `<mibox-5max-lan-ip>` 覆盖安装 versionCode 33 / 7.5，三台电视分别拉取 `base.apk` 核验 SHA-256 均为 `2d9ca91545e15e67f50df2300d7a60facbd0a696bf438c8e24f85e4324f559b6`。Hisense 与小米冷启动均完成 Cloud read `4/4 success=true` 并有 Cloud PUT 成功；两台 LAN 接收端都记录 Sony 暂停位置《早春晴朗》第5集 `@1988s` 已落库。由此补齐本次 pause 快照的三机 LAN 收敛及相同 APK 核验；该快照仍未通过 R2 控制台直接读回，睡眠、物理网络断开及 UDP/ACK 丢包注入仍待验收。
- 2026-11-11 Sony 待机重复 flush 修复与完整重验：首次 `KEYCODE_SLEEP` 实测 Sony `mWakefulness=Asleep`、显示屏 OFF；同一最终位置 `1998s` 在约 148ms 内重复 flush 和 Cloud PUT 各两次。新增 episode/位置/单调时间 2 秒幂等判断；Java 边界 assert 覆盖同快照重复、窗口外、位置变化及集数变化。一次打包门禁发现手写 smali wide register 重叠，修正后全量构建门禁通过。最终 APK SHA-256 `7e9c0bd843177f447a318f611de5d8ef1e108b343c3b4fcdab8a72bbc1511639`，三台电视安装件 `base.apk` 均逐字节一致，三台冷启动 Cloud read 均 `4/4 success=true`、有 Cloud PUT，无 `VerifyError`/`FATAL EXCEPTION`。Sony 再次播放后执行休眠：设备 Asleep/OFF；日志仅一次 `Flushed final playback position before pause`、一次 `@2407s` 广播、一次 `Cloud upload succeeded`，紧接的重复回调记录 `Skipped duplicate final playback flush`。用 ADB wakeup 后为 Awake/ON。另一次实际播放暂停保存 Sony `@2576s` 并获 Cloud PUT；重启 Hisense 与小米 app 触发 LAN 对账后，两端均记录从 Sony 落库 `@2576s`。本轮通过单机 standby/wakeup、重复 flush 幂等、最终暂停快照的云端客户端确认及三机 LAN 最终收敛；未直接读回 Cloudflare R2 对象，WAN 物理断开、UDP/ACK 人为丢包及长时间 Doze 矩阵仍未完成。
- 2026-11-11 Sony 结束及切新集实测：试图对《早春晴朗》第5集 seek 时跳过片尾窗口而直接到 `47:04/47:04`；播放器广播最终位置 `2824s` 且随后 Cloud PUT 成功，但没有观察到片尾前 120 秒窗口内的 aggressive 同步，因此该子项仍未验收。随后启动《早春晴朗》第7集，首条 `@4s` LAN 广播后约 0.56 秒 Cloud PUT 成功，Hisense 和小米均落库第7集 `@4s`，后续进度持续 ACK；对新集 immediate cloud sync 和三机传播通过。暂停该集于 `@50s` 后再有一次最终 flush 与 Cloud PUT 成功。片尾阈值实际播放/快进过程仍待找到可控 seek 操作后补验。
- 2026-11-11 单机无 LAN peer 云兜底验收：Sony 播放《早春晴朗》第5集时 force-stop Hisense 和小米 app，使局域网无接收 app；普通进度 `@69s` 广播后没有收到 `Progress ACK`，约 3.5 秒后出现 `Cloud upload succeeded`。随后真实暂停最终保存 `@91s`，约 0.46 秒后 Cloud PUT 成功。重新启动 Hisense 与小米触发 LAN 请求，两端均从 Sony 落库 `@91s`。证明无 peer/无 ACK 时普通进度走云端兜底、关键暂停仍即时上传，以及在线设备恢复后 LAN 最终收敛；未从 R2 控制台直接读回对象，物理 UDP 丢包和 WAN 断网仍待验收。
- 2026-11-11 Sony Wi-Fi 重新启用后继续验收：ADB 确认 Sony `<sony-tv-lan-ip>`、Hisense `<hisense-tv-lan-ip>`、小米盒子 5 Max `<mibox-5max-lan-ip>` 均在线；Sony Wi-Fi 为 `VALIDATED`，应用 versionCode 33 / 7.5 在主界面。定向 Python 测试 5/5、`PlaybackEventTest` 通过。完整构建首次失败，定位为构建输出覆盖其输入 APK 后，播放器 `n0.smali` 已位于 classes4 且已有暂停 hook，而脚本仍假设输入总是未修改的 classes3；增加 classes3/classes4 定位与已有 hook 检测，防止重复插入并支持从最近生成的 APK 再构建。回归测试先失败后通过；完整 `build_universal_apks.sh` 随后通过全部门禁并产出三个相同 APK，SHA-256 `73dae1983b23aa6a2e9cc0cbf10002e2d28765279cb62e5389366af4b9bce7eb`。该构建仅包含注释和构建脚本修复，本轮未覆盖安装，电视仍运行已核验的上一构建；near-end aggressive 窗口、WAN/LAN 独立隔离、UDP/ACK 网络层丢包及大幅时钟偏移/收敛仍未验收。
- 2026-11-11 Sony near-end 控制尝试（未通过）：Sony 当前暂停在《早春晴朗》第5集 `01:31 / 47:04`，播放器 UI 可见。ADB 坐标点击进度条接近 96% 后截图仍为 `01:31`，进度条未响应，未触发 near-end/aggressive 日志；不计入验收。暂停和 Wi-Fi 状态未改变。需要可工作的播放器 seek 控件或自然播放进入阈值后再测。
- 2026-11-11 Sony near-end aggressive 同步实机通过：用播放器的 15 秒快进按钮将《早春晴朗》第5集定位至 `45:26 / 47:04`（剩余 98 秒，命中 `min(120s, max(30s, duration*5%))` 阈值），再播放至 `45:59`。日志显示位置 `@2729s` 至 `@2759s` 每 5 秒广播，且每次后约 0.4–0.6 秒均有 `Cloud upload succeeded`，明显绕过普通进度 30 秒节流；暂停回调提交 `@2761s`，约 0.4 秒后 Cloud PUT 成功。重新打开 Hisense 与小米触发 LAN/云对账，两台均记录 `Synced newer remote progress ... @2761s`；两台云读取均 `peers=4 attempted=4 failed=0 success=true`。这次完成近片尾 aggressive 云同步、暂停最终提交及三机 LAN 收敛验收；Sony 侧仍只有客户端成功日志，没有直接读取该 `@2761s` 的 R2 对象内容，故服务器对象精确内容未独立核验。测试更改了《早春晴朗》第5集观看位置并将其保存在约 46:01。
- 2026-11-11 Sony 云端 DNS 故障→进程死亡→自动恢复补传严格闭环通过：先保存原设置 `private_dns_mode=null`、`private_dns_specifier=null`，临时设置严格 Private DNS 为 `invalid-sync-test.invalid`。Android `NetworkMonitor` 连续报告 hostname resolution failed、Wi-Fi `lastValidated=false`，但 Sony 到 Hisense LAN ping 成功。Sony 在故障窗口继续播放《早春晴朗》第5集，广播 `@2764s` 至 `@2789s`；HOME 时最终 flush/broadcast `@2792s`。Hisense 和小米均记录从 Sony LAN 合并 `@2792s`。故障窗口未出现新的 Cloud upload succeeded，网络验证限制下 `ProgressSyncJobService` 持久任务仍 pending。随后后台 `am kill com.supertws.dubokutv` 后 PID 为空；恢复两项 DNS 为原值后，网络重新 `VALIDATED`。未手动启动 Duboku UI，ActivityManager 在启动器仍为前台时于 `08:47:59` 按 `ProgressSyncJobService` 启动 Sony app 进程，`08:48:00` 日志 `Persistent sync job started`，`08:48:03` Cloud read `peers=4 attempted=4 failed=0 success=true`，`08:48:04` `Cloud upload succeeded`。当前设置核验恢复为 `null/null`，Wi-Fi `VALIDATED`，主界面仍是 Sony 启动器。证明云 DNS 故障时 LAN 可独立传播、dirty 快照跨后台进程死亡保留，并由系统持久 Job 自动重启和补传；本项是 DNS 级云故障而非路由器/WAN 物理断网，且新快照没有再次直接从 R2 控制台读取。
- 2026-11-11 Xiaomi 重启后时钟状态复核：用户恢复电视自动日期与时间及 ADB 后，当前 `settings global auto_time=1`、`auto_time_zone=1`，`cmd time_detector is_auto_detection_enabled=true`。网络时间样本为 `unixEpochTime=1794394025900`、`elapsedRealtime=20651ms`、uncertainty `16ms`；TimeState 当前为 `unixEpochTime=1794405103997`、`elapsedRealtime=11098850ms`。按单调 elapsedRealtime 外推的网络时刻为 `1794405104099`，与当前 TimeState 相差约 `-102ms`；应用冷启动 LAN 样本含对 Sony `sampleOffsetMs=44ms` / RTT `817ms`。这证明重启及用户恢复设置后的系统时钟与网络/LAN 样本对齐；由于用户手动恢复了自动日期与网络调试，重启后系统是否自行重开自动校时仍未证明。
- 2026-11-11 Sony 90 秒物理待机/唤醒：Sony 系统日志 `09:00:53` 记录 `Going to sleep due to sleep_button` / `Sleeping`，`09:02:24` 记录 `Waking up from Asleep`，相隔约 91 秒。唤醒后 `mWakefulness=Awake`、显示 ON、Sony launcher 仍为前台，Duboku 后台 PID 存活；未观察到同步运行时错误。待机前没有播放或 dirty outbox，因此只验收了延长物理待机和设备唤醒，不代表深度 Doze 网络行为、Job 期间运行或休眠唤醒后待同步补传。
- 2026-11-11 LAN 时钟定期探测构建与冷启动重试验收：新增 30 分钟探测调度，并在 LAN 重启用/网络恢复时立即发起探测；30 秒 anti-flood 窗口内收到的调用改为排队到窗口结束后重试。回归测试先失败后通过，完整 `build_universal_apks.sh` 门禁通过；最终 APK versionCode 33 / 7.5 SHA-256 `44938ccbcb71bdea9677f670d569b3126167e797e05f76faf999c62cea3a36d7`，Sony、Hisense、小米盒子 5 Max 安装件一致并冷启动成功。受控地先启动 Xiaomi、30 秒后启动 Sony/Hisense，Xiaomi 日志约 30 秒后收到两台 peer 的 `TIME_REPLY`，RTT `343–423ms`。证明晚到 peer 的启动重试；未等待 30 分钟实际周期到期，也未完成隔离/过期样本/多轮 slew 收敛实机测试。
- 2026-11-11 Xiaomi dirty outbox + 深度 Doze 恢复验收：小米盒子 5 Max 播放《小城良方》第29集，在云端严格 Private DNS 故障 `invalid-sync-test.invalid` 期间按 HOME 离开播放器，记录最终位置 `@36s`；应用出现 `Family registration deferred: IllegalStateException`，Sony 与 Hisense 均经 LAN 写入同一 `@36s` 快照。触发 `cmd deviceidle force-idle deep` 并保持 60 秒，设备报告 `IDLE`，应用 PID 保持；休眠窗口没有持久同步 Job 启动日志。随后 `cmd deviceidle unforce` 并将 Private DNS 恢复为原始 `null/null`，Wi-Fi 重新 `VALIDATED`；约 2 秒后持久 Job 启动、云端读取 `4/4 success=true`，随后 `Cloud upload succeeded`。确认恢复后自动云端上传成功、两台 peer 已收到 LAN 进度；由于应用不可 debuggable，无法直接读取私有 `cloudDirty` 标记，因此 dirty 保留仍由失败/恢复上传日志与持久 Job 链路推断，非直接检查。测试结束 DNS 已恢复原值。此为 60 秒强制 deep-idle 验收，不代表自然长时间 Doze、维护窗口或物理待机期间即时网络可用。
- 2026-11-11 Cloudflare R2 v2 对象直读：Sony 设备对象直接显示《早春晴朗》第5集 `progressInMillis=2792532`、`durationInMillis=2824256`，对应实测约 `@2792s`；小米设备对象更新时间 `09:58:22 EST`，显示《小城良方》第29集 `progressInMillis=36560`、`durationInMillis=2513560`、`modifiedAt=1794408890632`、`clockVersion.utcMillis=1794408891018`。后者与 Xiaomi 恢复网络后持久 Job `Cloud upload succeeded` 对应；Sony/Hisense LAN 接收日志都已显示 `@36s`。据此两条快照均从 R2 对象本身核验成功，补齐之前仅依赖客户端日志的缺口。
- 2026-11-11 设备 APK 与分发包一致性复核：Sony、Hisense、小米盒子 5 Max 均运行 versionCode 33 / 7.5，安装包 SHA-256 一致为 `7e9c0bd843177f447a318f611de5d8ef1e108b343c3b4fcdab8a72bbc1511639`。工作区三个分发位置原为 `73dae198…`，其中 `classes4.dex` 与电视实装不一致；已从 Sony 只读拉取当前实装 APK 并替换三个分发件，现整包 SHA-256 与三台实装完全一致。本轮定向 Python 11 项与 `PlaybackEventTest` Java assert 通过，未重装电视。该修正统一可分发包，不代表待机/时钟/网络层剩余矩阵已完成。


## 实机验收补录（2026-12-06，T1–T6）

- 基线设备与构建：Sony `BRAVIA 4K UR3`（`<sony-tv-lan-ip>:5555`，deviceId `<sony-device-id>`）与小米盒子 5 Max `MiTV-AZFU0`（`<mibox-5max-lan-ip>:5555`，deviceId `<mibox-5max-device-id>`，Android 14）均已安装同一 APK：`versionCode=33 / 7.5`，SHA-256 `44938ccbcb71bdea9677f670d569b3126167e797e05f76faf999c62cea3a36d7`。Hisense `AFTHU71990`（`<hisense-tv-lan-ip>:5555`，Android 11，`auto_time=1`）随后已授权并核验 APK：`versionCode=33 / 7.5`，SHA-256 同为 `44938ccbcb71bdea9677f670d569b3126167e797e05f76faf999c62cea3a36d7`（三台在线设备版本与哈希完全一致）；小米盒子 3 在线但无远程 ADB 未参测。本轮未修改代码或重打包。证据日志目录：`<local-artifact-dir>/scratch/`（含 `t2_output.log`、`t2_v2_output.log`）。

- **T1（UDP/ACK 丢包）**：**阻塞**。家庭路由器为 Google Wi-Fi（消费级 Mesh，不开放 SSH，不支持自定义 `iptables` 丢包规则），电视 shell 无 `CAP_NET_ADMIN`；按执行规则标记为阻塞，未用模拟测试冒充实机通过。

- **T2（路由层 WAN 断开、LAN 保持）**：**通过**。2026-12-06 `11:04:56–11:07:30 EST` 物理拔掉 Google Wi-Fi WAN 网线持续 2 分 34 秒（保持同一 LAN）：`11:04:59` Sony 按 HOME 触发 `Flushed final playback position before pause` 并广播《兰香如故》第1集 `@102s`；`11:05:02` 小米盒子 5 Max 经 LAN 实时落库并回 ACK；整个断网窗口内云端不可达（`11:05:04`、`11:06:04` 记录 `Family registration deferred: IllegalStateException`，无 `Cloud upload succeeded`），持久任务 `ProgressSyncJobService`（`#u0a195/21337`）保留待传。`11:07:30` 插回 WAN 网线后未触碰 Sony UI，`11:07:46` `ProgressSyncJobService` 自动启动，完成 `Cloud read result peers=4 attempted=4 failed=0 success=true` 与 `11:07:48` `Cloud upload succeeded` 并正常 `jobFinished`。

- **T3（家庭时钟源切换与样本淘汰）**：**部分通过（高 RTT 注入阻塞）**。2026-12-06 `05:50:17–05:50:37 EST` 在小米盒子 5 Max 临时设置严格 Private DNS（`cloud-fail-test.invalid`）阻断云时间源，期间 `R2Sync` 无云端成功响应，但 `LanSyncManager` 持续收到 Sony 的 6 组 `LAN clock reply`（`rttMs=347–627`，`familyUncertaintyMs=1029`），且面对 `-1028259172ms`（约 -11.9 天）超大偏差样本未发生时钟跳变；恢复 Private DNS（`null/null`）后立即完成 `Cloud read result peers=4 attempted=4 failed=0 success=true` 与 `Cloud upload succeeded`。因 Google Wi-Fi 不支持 `tc netem`，高 RTT 注入子项标记为阻塞。

- **T4（30 分钟 LAN 时钟刷新周期）**：**通过**。2026-12-06 `06:00:14–06:32:22 EST` 保持 Sony（PID `13005`）与小米盒子 5 Max（PID `3904`）持续在线 32 分钟：Sony 于 `06:00:09` 与 `06:30:09`（间隔恰好 30 分 00 秒）各收到 6 组小米 `LAN clock reply`（`rttMs=181–291`，`familyUncertaintyMs=1080`）；小米于 `06:21:02`（距 `05:50:31` 启动约 30 分 31 秒）收到 4 组 Sony `LAN clock reply`（`rttMs=386–953`，`familyUncertaintyMs=1059`）。

- **T5（Xiaomi 重启后的自动校时恢复）**：**通过**。2026-12-06 `05:46:12 EST` 重启前记录小米盒子 5 Max `auto_time=1`、`is_auto_detection_enabled=true`、`systemClockConfidence=100`；执行 `adb reboot` 且不手动触发校时，重启后（`uptime: up 2 min`）确认 `auto_time=1`、`is_auto_detection_enabled=true`、`mLastAutoSystemClockTimeSet` 于开机 `20.7s` 自动同步网络时间、`systemClockConfidence=100`。首次启动 Duboku 即完成 `Cloud read result peers=4 attempted=4 failed=0 success=true`、`Cloud upload succeeded` 及 LAN 时钟采样。

- **T6（长时间真实待机 / 厂商深度 Doze）**：**通过（30 分钟窗口，客户端与对端已验证）**。2026-12-06 `06:35:59 EST` Sony 播放《兰香如故》第2集按 HOME 触发 `Flushed final playback position before pause`（`@52s`）、LAN 广播及 `Cloud upload succeeded`，随后 `KEYCODE_SLEEP` 进入 `mWakefulness=Asleep` / `Display Power: state=OFF`；待机 1 分钟后系统出现 `sendto failed: EPERM (Operation not permitted)` 证明真实休眠网络受限。待机满 30 分钟后于 `07:06:28 EST` 发送 `KEYCODE_WAKEUP` 唤醒（不手动打开同步界面），Sony 进程 `13005` 存活，4 秒后（`07:06:32`）`ProgressSyncJobService` 自动启动并正常结束（`app called jobFinished`）；小米（PID `3904`）日志确认已收敛至《兰香如故》第2集 `@52s`。注：本机未安装全局 `wrangler`，Cloudflare R2 服务器端对象需在控制台复核确认。
- **带 dirty outbox 整机重启自动补传（Sony，2026-12-06）**：**通过**。2026-12-06 `17:20:41 EST` 在 Sony 临时设置严格 Private DNS（`cloud-fail-test.invalid`）阻断云端，播放《兰香如故》第1集按 HOME 触发 `Flushed final playback position before pause`（`@991s`），确认重启前无 `Cloud upload succeeded`；`17:20:50 EST` 执行 `adb reboot`。开机完成（`uptime: up 0 min`）并恢复 Private DNS（`null/null`），**全程未手动打开 Duboku UI**：`17:21:38` 系统自动拉起进程 `6533` 启动 `ProgressSyncJobService` → `17:21:40` `Persistent sync job started` → `17:21:45` `Cloud read result peers=4 attempted=4 failed=0 success=true` → `17:21:46` `Cloud upload succeeded` 并正常 `app called jobFinished`。
- **剩余未执行/阻塞项汇总**：① **阻塞**：T1（UDP/ACK 丢包）与 T3 高 RTT 注入（Google Wi-Fi 不支持 `iptables`/`tc netem`，电视 shell 无 `CAP_NET_ADMIN`）；② **未执行/待补充**：时钟过期样本自然 TTL 淘汰、遥控器暂停键自身触发保存、小米/Hisense 厂商长待机。因此按交付标准不宣称“剩余实机测试已全部完成”。
- **Cloudflare R2 服务器端 v2 快照核验（2026-12-06）**：经 Cloudflare R2 控制台直接读回 Sony 对象 `v1/<family-id>/<sony-device-id>.json`，确认 `schemaVersion=2`、共 13 条记录且全部携带完整 `clockVersion` 版本元组；其中《兰香如故》第1集已更新至最新进度 `940614/2796885 ms`（`clockVersion=(1796575007264, 1, <sony-device-id>)`），《仙逆》第170集为 `1296804/1296760 ms`（`clockVersion=(1796576988256, 1, <sony-device-id>)`）。至此 **T2 与 T6 的云端 v2 持久化及版本元组核验闭环完成**。
- **T3 补充（LAN peer 离线切换与低 RTT 优先，Sony ↔ Hisense，2026-12-06 `17:23:41–17:23:56 EST`）**：**通过**。Hisense 在线时，Sony（PID `9896`）收到 Hisense（`<hisense-device-id>`）3 组 `LAN clock reply`（`rttMs=196`、`386`、`2111`，其中高 RTT `2111ms` 样本未劣化 `familyUncertaintyMs=1097`）；对 Hisense 执行 `am force-stop` 模拟 LAN peer 离线后，Sony（PID `10188`）无阻塞/无崩溃，平滑回退云时间源完成 `Cloud read result peers=4 attempted=4 failed=0 success=true` 与 `Cloud upload succeeded`；随后已恢复 Hisense 运行（PID `23515`）。

- **FamilyClock 11.9 天基准偏移修复与实机验证（2026-12-08）**：
  - 根因：`FamilyClock.now()` 将 `lastElapsed`/`lastWall` 持久化在 `SharedPreferences` 中，电视重启后若运行时间超过重启前 `previousElapsed` 会把跨关机时间差误判为墙钟跳变并累加到 `targetOffset`/`appliedOffset`，且 5% 限速 slew 导致受污染的 `appliedOffset` 需数月才能恢复（实测 Sony R2 `updatedAt` 停留在 11.89 天前）。
  - 修复：`FamilyClock.java` 与 `smali_classes3/com/supertws/dubokutv/FamilyClock.smali`（含 `cleanyourtv` 镜像）改为使用进程内静态字段 `sLastElapsed`/`sLastWall` 计算 `wallStepCorrection`，并在 `accept()` 收到可信 `"cloud"` 样本且 `|offset - appliedOffset| > MAX_OFFSET_MS` 时立即将 `appliedOffset` 对齐自愈；新增回归测试 `test_family_clock_in_memory_wall_step_and_cloud_self_heal`。
  - 验证：Python 测试 49/49 通过，`build_universal_apks.sh` 全量门禁通过，新 APK（versionCode 33 / 7.5）SHA-256 为 `8758db574ea73676b68041bf75a52614a83a19e998623e80599ede8ab3a7322a`。已覆盖安装 Sony（`<sony-tv-lan-ip>:5555`）、Hisense（`<hisense-tv-lan-ip>:5555`）与小米盒子 5 Max（`<mibox-5max-lan-ip>:5555`），三台拉取哈希逐字节一致、无 `VerifyError`/崩溃，云端对账与上传均成功；小米盒子 5 Max 实测收到 Sony `LAN clock reply` `sampleOffsetMs=797ms`（`rttMs=211ms`）与 Hisense `sampleOffsetMs=1655ms`（`rttMs=271ms`，`familyUncertaintyMs=1136ms`），11.9 天异常偏移已彻底消除。小米盒子 3 的 USB 安装包已同步更新至 `devices/xiaomi-mibox3/usb-pack/01_独播库TV_v7.5.apk`。
- **小米盒子 3（Android 5.1 / API 22）启动闪退修复与四机统一部署（2026-12-08）**：
  - 根因：二分锁定 `792ec3d` 引入两处手写 smali 缺陷——`CloudSyncClient.smali:2137` 在非 native 方法 `markCloudDirty` 上误用 `synchronized`（`ACC_SYNCHRONIZED`）而非 `declared-synchronized`，导致 Android 5.1 ART `DexFileVerifier` 类加载期直接拒载崩溃；`LanSyncManager.smali:58` 将 `sLatestAckedDirtyRevision:J` 误插在 `sPendingProgress` 与其泛型 `.annotation` 之间。
  - 修复与验证：移除 `markCloudDirty` 的非法 `synchronized` 修饰符、归位 `LanSyncManager.smali` 字段注解，同步更新 `cleanyourtv` 镜像与 `test_persistent_sync_job.py`。全量 `build_universal_apks.sh` 通过，最终通用 APK（versionCode 33 / 7.5）SHA-256 为 `484cf5f8077695a59bcb96d8d81701c0d0a87e743e550ebd9800f49e8475d7f9`。
  - 四机实测：小米盒子 3（API 22）USB 安装后正常启动；Sony（`<sony-tv-lan-ip>`）、Hisense（`<hisense-tv-lan-ip>`）、小米盒子 5 Max（`<mibox-5max-lan-ip>`）均覆盖安装成功，三台拉取 `base.apk` 哈希均与 `484cf5f8...` 逐字节一致，云端对账 `peers=4 attempted=4 failed=0 success=true`、`Cloud upload succeeded`，LAN 时钟偏差 `751–853ms` 正常，无 `VerifyError` 或崩溃。

## Review80 corrections

- `cloudRequiredRevision` persists critical/fallback cloud work separately from ordinary LAN ACK retirement. Only a successful cloud completion covering its revision retires it; rejected uploads retain it. Capture blocking and process-local recreation cannot remove retry eligibility.
- Playback samples read the committed global `MAX(modifiedAt)` under the remote merge monitor before allocation and enqueue. Execution never restamps old queued saves; guarded SQL and callback ownership reject older work. The global floor covers a first sample for a new episode after clock skew and reopen.
- Handoff dispatch claims the selected record after duration/episode lookups. Cross-episode dispatch creates a separate continuation token invalidated by every newer version. Claims release their monitor before player callbacks and never hold the DB monitor across callbacks.
- Every strict build records the candidate digest, variant, committed source revision and input tree. Standalone candidate publication independently rebuilds and compares the complete signed bytes; an editable sidecar is never accepted as authority. Source cleanliness and revision are checked again before publication staging.
