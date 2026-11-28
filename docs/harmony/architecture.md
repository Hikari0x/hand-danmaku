# 架构约定

> 工程位于 monorepo 的 `harmony/` 目录（DevEco Studio 打开 `harmony/`，构建命令均在 `harmony/` 下执行）。本文路径除注明外均相对 `harmony/entry/src/main/ets/`。

## 分层与依赖方向

```
pages/Index.ets（入口壳）
      │ 挂载
      ▼
features/*（业务层：pages / components / model / data）
      │ 只允许向下依赖
      ▼
core/*（基础设施：log / theme / ui / window）
```

硬性规则：

1. **core 永不 import features**，feature 之间**永不互相 import**。需要跨 feature 复用的东西，说明它属于 core，下沉即可。
2. **入口壳不放业务**：`pages/Index.ets` 只保留 `Navigation` 宿主和首页内容挂载；页面内容一律来自 `features/`。
3. **页面不直接接触存储/系统 API**：数据读写走 `features/<name>/data/XxxRepository`，窗口类系统能力走 `core/window/PlayWindowManager`，UI 只认模型类。换存储（preferences → RDB → 云同步）只改 Repository。

## 各层约定

### core/theme — 主题 Token

- 颜色一律走 `AppTheme.xxx`（内部引用 `resources color.json`，base/dark 双目录）
- 新增颜色三步：`base/element/color.json` 登记 → `dark/element/color.json` 补深色值 → `AppTheme` 加 token
- 页面/组件里出现 `'#XXXXXX'` 即违规（预设色板等“数据性颜色”除外，放 model 层）

### core/ui — 通用组件

- 全部 `@ComponentV2` + `@Param`/`@Event`，参数带默认值，无外部强依赖
- 自定义组件通用属性（margin 等）优先做成 `@Param` 参数，不要依赖链式调用
- 新增通用组件先问一句：是否至少两个 feature 会用？不是就先放 feature 的 `components/`

### core/log — 日志

- 统一 `Logger.info/warn/error(TAG, msg)`，文件顶部定义 `const LOG_TAG`
- 禁止直接 import hilog、禁止每个文件自定义 DOMAIN

### core/window — 播放窗口能力

- `PlayWindowManager` 统一处理播放期窗口状态：沉浸式全屏、隐藏/恢复系统栏、屏幕常亮、亮度拉满与恢复、屏幕方向。
- 每项窗口调用独立 try/catch，任一失败不阻断其他项；进入时记录原始亮度，退出时逐项恢复，禁止把全屏/高亮状态泄漏到编辑页。
- 页面只调 `enter / reapply / restore`，不得直接 import `window` 或自行操作窗口属性。

### features/<name> — 业务模块

目录模板：

```
features/<name>/
├── model/          # 纯数据类 + 常量
├── data/           # XxxRepository：存储读写，init(context) 后 load/save
├── components/     # feature 内复用组件
└── pages/          # 页面（首页内容页 + NavDestination 目的地页）
```

### 路由

- 路由名带 feature 命名空间：`<name>_<page>`（如 `danmaku_play`）
- 目的地页注册进 `resources/base/profile/router_map.json`，页面文件导出 `@Builder export function <name>Builder()`
- 页面根节点必须是 `NavDestination`，路由栈从 `onReady` 的 `ctx.pathStack` 取
- 首页内容页不是路由目的地，由入口壳直接挂载，`@Param` 注入宿主 `NavPathStack`

### 状态管理

- 统一 **V2 一代**：`@ComponentV2` + `@Local`（组件内状态）+ `@Param`（外部输入，只读）+ `@Event`（回调）
- 禁止 V1（`@State`/`@Prop`/`@Link`）与 V2 混用；新页面一律 V2
- 跨页面传对象用路由参数（类实例），目的地页在 `onReady` 里 `ctx.pathInfo.param as XxxModel` 归一化后整体赋值

## 新增一个功能的步骤

1. 建 `features/<name>/`，按 model → data → components → pages 顺序补文件
2. 页面写 `@ComponentV2`；颜色/圆角用 `AppTheme`，日志用 `Logger`，选项/按钮/设置行直接用 `core/ui`
3. 路由名 `<name>_<page>`，登记 `router_map.json`，页面根节点 `NavDestination`
4. `cd harmony` 后跑 `devecocli check arkts <改动文件>` → `devecocli build`
5. 根目录 `CHANGELOG.md` 追加条目，提交并打 tag（两段式 `v1.x`）

## 架构演进备忘（附属主线，按触发条件自然发生，不单独排期）

> 项目主线是手持弹幕产品（见 HANDOVER.md 路线图）。以下仅为架构侧备忘，触发条件满足时随主线版本顺带做，不与产品版本争夺排期。

1. **多模块拆分**：`commons/ui`、`commons/utils`（HAR）承载 core；每个 feature 一个 HAR；`entry` 只做组装与路由注册。触发条件：core 里出现 3 个以上与具体业务无关的复杂组件，或团队多人并行开发冲突频繁。
2. **浅色主题**：当前 base/dark 同值（深色即设计稿），补浅色值只需改 `base/element/color.json`。
3. **网络层**：新增 `core/network/` 封装 http（统一拦截、错误码、超时），Repository 按需接入。
