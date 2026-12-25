# AGENTS.md — hand-danmaku 协作约定

> 由仓库现状逆向生成（2026-11-28），供 AI 编码助手在本仓库工作时遵循。
> 规则来源：`README.md`、`docs/harmony/architecture.md`、`HANDOVER.md`、`CHANGELOG.md` 及现有代码。
> 若规则与代码冲突，以代码和架构文档为准，并同步修正本文件；不要静默绕过约定。

## 1. 项目主线与范围

- 唯一主线：把手持弹幕做成“能用”的产品。工程模板、AI 练手均为附属，不抢排期。
- monorepo：`harmony/` 是**唯一实际开发端**（HarmonyOS / ArkTS / ArkUI）；`web/`、`server/` 是预留空壳，未立项前不要在其下写实现代码。路线图见 `HANDOVER.md` §5。
- 文档按端归档：`docs/<端>/`（当前只有 `docs/harmony/architecture.md`）。新增端文档放对应子目录，不要散落在 `docs/` 根。
- 接手工作前按顺序读：`README.md` → `docs/harmony/architecture.md` → `CHANGELOG.md` → `HANDOVER.md`。

## 2. 目录结构与分层硬规则

工程根是 `harmony/`（DevEco Studio 打开此目录，构建命令均在此执行）。代码路径相对 `harmony/entry/src/main/ets/`：

```
pages/Index.ets          # 入口壳：只放 Navigation 宿主 + 首页内容挂载，禁止业务逻辑
core/                    # 基础设施：log / theme / ui / window，禁止 import features
  log/Logger.ets         # 统一日志封装，唯一允许 import hilog 的地方
  theme/AppTheme.ets     # 颜色/圆角 Token
  window/PlayWindowManager.ets # 播放期窗口状态（全屏/系统栏/常亮/亮度/方向）
  ui/                    # Chip / ColorSwatch / PrimaryButton / SettingRow
features/<name>/         # 业务层，feature 之间禁止互相 import
  model/                 # 纯数据类与常量（含预设色板等“数据性颜色”）
  data/                  # XxxRepository：存储读写
  components/            # feature 内复用组件
  pages/                 # 首页内容页 + NavDestination 目的地页
```

1. 依赖方向只能单向：入口壳 → features → core；core 永不反向依赖 features。需要跨 feature 复用的东西应下沉到 core。
2. 页面不直接碰 preferences / RelationalStore / window 等存储与系统 API：存储走 `features/<name>/data/XxxRepository`，窗口能力走 `core/window/PlayWindowManager`。换存储只改 data 层；窗口调用必须逐项独立处理并在退出时恢复。
3. 状态管理统一 V2：`@ComponentV2` + `@Local` + `@Param`（只读输入）+ `@Event`（回调）。禁止 V1（`@State`/`@Prop`/`@Link`）与 V2 混用；入口壳 `Index` 是 `@Entry` 模板例外。
4. 颜色一律走 `AppTheme.xxx`。新增颜色三步：`base/element/color.json` 登记 → `dark/element/color.json` 补值 → `AppTheme` 加 Token。页面/组件中写死 `'#XXXXXX'` 视为违规，唯一例外是 model 层的数据性颜色（预设色板、模板配色）。
5. 日志统一 `Logger.info/warn/error(LOG_TAG, msg)`，文件顶部定义 `const LOG_TAG`。禁止业务代码 import hilog 或自定义 DOMAIN。
6. `core/ui` 组件全部 `@ComponentV2`，参数带默认值且无外部强依赖；通用属性（如 margin）优先做成 `@Param`，不要依赖尾随闭包后的链式调用（v1.1 实测解析失败）。
7. 一个新东西是否进 `core/ui`：先问“是否至少两个 feature 会用？”否则先放 feature 自己的 `components/`。

## 3. 路由约定

- 路由名带 feature 命名空间：`<name>_<page>`，如 `danmaku_play`、`danmaku_library`。
- 目的地页在 `resources/base/profile/router_map.json` 注册，页面文件导出 `@Builder export function <name>Builder()`。
- 页面根节点必须是 `NavDestination`；路由栈从 `onReady` 的 `ctx.pathStack` 取；参数在 `onReady` 用 `ctx.pathInfo.param as XxxModel` 归一化后整体赋值。
- 跨页面回传对象用 `pop(result)` + `pushDestinationByName(..., onPop)`，不要引入全局状态。
- 首页内容页不是路由目的地，由入口壳直接挂载，用 `@Param` 注入宿主 `NavPathStack`。

## 4. 业务域约束（danmaku feature）

模型 `DanmakuSettings` 字段与合法取值：

| 字段 | 约束 |
|---|---|
| `text` | ≤30 字（`TextInput.maxLength(30)`） |
| `fontSizeVp` | 16–300（Slider 与 RDB 反序列化校验一致） |
| `fontWeightNum` | 300 细 / 400 常规 / 700 粗 |
| `fontStyleVal` | `normal` / `italic` / `condensed` / `monospace` |
| `speedVal` | 1–10 档 |
| `direction` | `left` / `right` / `static`；**不要恢复 up/down**，旧数据经白名单回退 `left` |
| `colorHex` / `rainbowOn` | 6 预设色板 + 彩虹开关，可叠加特效 |
| `effectVal` | `none` / `glow` / `outline` / `blink`，单选；取代已弃用的 `glow` key |
| `landscapeOn` | 展示模式（竖屏/横屏）决定播放页方向，与滚动方向无关 |
| `autoFitOn` | 横屏满屏：仅播放页且横屏时按容器高度放大字号（滚动 50% / 静止 60%），用户字号为下限；编辑预览不放大 |
| `mirrorOn` | 镜像显示：`scale(x: -1)` 左右翻转，适合隔玻璃观看 |

存储分工：

- 当前编辑草稿 → `DanmakuRepository`，preferences（`danmaku_prefs`），单键值语义，`load()` 逐字段回退默认值。
- 弹幕库记录 → `DanmakuLibraryRepository`，RelationalStore（`danmaku_library.db`，S1），`library` 表 `id/name/config(JSON)/favorite/updated_at`；按 `favorite DESC, updated_at DESC` 排序。
- 表结构升级必须递增 `DB_VERSION` 并在 `init()` 补增量 DDL；配置 JSON 反序列化必须逐字段白名单 + 范围校验，脏数据回退默认（防止 DB 换 preferences 时引入未校验数据）。
- 模板是只读常量（`DanmakuTemplates`），不入库；点击模板与库记录走同一条 `onPop` 通道。

横屏播放（v1.7）的关键实现约束：

- 进入播放页由 `PlayWindowManager.enter()` 统一应用：全屏布局 + 隐藏系统栏 + 常亮 + 亮度拉满 + 方向；`onShown` 用 `reapply()` 重申（须防与 `enter` 并发读亮度），`onHidden` / `aboutToDisappear` 用 `restore()` 逐项恢复。
- 固定横屏用 `window.Orientation.LANDSCAPE`；`AUTO_ROTATION_LANDSCAPE` 不受控制中心旋转锁定控制，举牌场景不要使用。退出恢复 `UNSPECIFIED`。
- 亮度：`getWindowProperties().brightness` 记录原值，`setWindowBrightness(1)` 拉满，退出写回原值（取不到则写 `-1` 跟随系统）；不要硬写死恢复值。

滚动渲染（`DanmakuView`）的关键实现约束：

- 用 `Text + translate + setInterval` 自绘滚动（Marquee 不支持 textShadow），不要改成 Marquee。
- 无缝循环靠多副本循环带：内层 `Row({ space })` 承载副本，副本节距 = 文字宽 + 间距 = 循环节宽；整条带单一 `translate` + 取模环绕。**副本不要单独 translate**，否则布局偏移与 translate 双重计入。
- `onAreaChange` 返回的 `Area` 单位就是 **vp**，直接使用，**禁止 `px2vp` 换算**（v1.5 曾因此缩小约 3 倍）。
- 每个循环副本的 `Text` 必须显式设置整句单行宽度并 `flexShrink(0)`：宽度由 `MeasureUtils.measureText` 测量（返回 **px**，需 `px2vp` 换算，与 `onAreaChange` 的 vp 相反），否则大字号下受父 `Row` 宽度与 `maxLines(1)` 约束会被裁成单字（300fp 曾导致「原神启动」只剩「原」字循环）。
- 静止模式文本宽于容器时按测量宽度等比缩小字号，保证全文可见；不得靠容器裁切。
- 屏幕常亮与方向设置拆成独立 `try`，任一失败不得阻断另一个；`onShown` 重申方向，规避 `onReady` 阶段竞态丢失。退出播放必须恢复常亮与方向。

## 5. 开发与发布流程

```bash
cd harmony
devecocli check arkts <改动的 .ets 文件>   # 提交前静态检查
devecocli build                            # 构建
devecocli run --skip-build                 # 运行到已连接设备/模拟器
```

- 本机 PATH 无 `devecocli`，但可用 DevEco Studio 自带工具链构建（已验证）：
  `cd harmony && DEVECO_SDK_HOME="/Applications/DevEco-Studio.app/Contents/sdk" /Applications/DevEco-Studio.app/Contents/tools/hvigor/bin/hvigorw --mode module -p module=entry -p product=default assembleHap --no-daemon`
- HarmonyOS 模拟器（如 Mate 90 Pro）可用 `Emulator -instance "Mate 90 Pro" -start/-screenshot/-click "x y"` 操作；hdc 文件通道在部分环境不可用，可用分段 base64 经 `hdc shell` 写入 HAP 后 `bm install -p`。
- 签名未配置，构建出现 `Will skip sign` WARN 属已知项，真机安装需在 DevEco Studio 手动配置 signingConfigs。
- 新增功能 5 步：建 `features/<name>/`（model → data → components → pages）→ V2 页面 + AppTheme/Logger/core-ui → 路由命名与 `router_map.json` 注册 → `devecocli check arkts` + `devecocli build` → `CHANGELOG.md` 追加条目。
- 发版 5 步：`CHANGELOG.md` 顶部追加 → `harmony/AppScope/app.json5` 同步 `versionName`/`versionCode` → `devecocli build` 验证 → `git commit` → `git push origin main --tags`（origin 配了四个 pushurl，一条命令同步四端）。
- 版本号两段式 `v1.x`（`x` 从 0 递增，上限 999，无修订号）；tag 与 `versionName` 一致。历史 tag `v1.0.0`/`v1.1.0` 和 `CHANGELOG` 中旧 `mobile/` 路径只作历史，不要照抄。
- 提交格式由 `.githooks/commit-msg` 自动校验；新 clone 后先执行 `git config core.hooksPath .githooks` 启用（hook 不随仓库分发）。违规提交会被拦截并给出修正示例。

## 6. 练手约定

“AI 生成一遍 + 手写一遍”的重复页面统一放 `harmony/entry/src/main/ets/features/practice_xxx/`，仍须遵守全部架构约定（core 组件、主题 Token、V2 状态）。废弃的练手 feature 整目录删除，不影响其他模块。

## 7. 已知例外与技术债（不要当作范例复制）

- `entryability/EntryAbility.ets`、`entrybackupability/EntryBackupAbility.ets` 仍是 DevEco 模板代码，直接使用 hilog；属可接受欠账，不要据此在业务代码中绕过 `Logger`。
- `DanmakuRepository` 的 3 处 `getSync` 有 lint 警告，已知未处理。
- `color.json` base/dark 同值（深色即设计稿），浅色模式未设计；新增颜色仍需双目录登记。
- `deviceTypes` 仅 `phone`，平板/折叠屏未适配；`bundleName` 仍为历史值 `com.example.harmonyai`（更名后未改，改动会影响应用身份，需显式确认）。
- 架构演进（HAR 拆分、浅色主题、网络层）只在触发条件满足时随主线版本顺带做，不单独排期，见 `docs/harmony/architecture.md` §架构演进备忘。
