# 更新日志

本项目版本号两段式 `v1.x`（`x` 从 0 递增，上限 999，无修订号），git tag 与 `harmony/AppScope/app.json5` 的 `versionName` 同步。每个版本一节，新版本在上。
历史 tag `v1.0.0` / `v1.1.0` 即下文 `1.0` / `1.1`；自 `1.2` 起 tag 使用两段式（如 `v1.2`）。

## [未发布] - 2026-12-25

### 修复

- **大字号弹幕只显示首字、后续内容丢失**：`DanmakuView` 循环副本的 `Text` 未显式设置宽度，受父容器 `Row` 宽度与 `maxLines(1)` 约束，300fp 时整句被裁成约一个字宽；`onAreaChange` 据此算出的循环节宽也只有一个字，导致仅首字反复滚动。改为用 `MeasureUtils.measureText` 测量整句单行宽度（返回 px，经 `px2vp` 换算并附安全余量），显式设置到每个副本并 `flexShrink(0)`；静止模式无法靠滚动展示全文，文本宽于容器时按测量宽度等比缩小字号，保证全文可见
- 验证：`hvigorw assembleHap` 构建通过；Mate 90 Pro 模拟器实测 300fp「原神启动」在编辑预览与全屏播放页均按完整 4 字宽度（4253px ≈ 1196vp）形成循环带，静止模式自动缩字后全文可见

## [1.7] - 2026-11-28（已在模拟器验证 / 已打 tag v1.7）

横屏播放体验增强：对标市场同类应用，把「横屏」从单纯转方向升级为真正可用的沉浸式展示。

### 新增

- **沉浸全屏播放**：进入播放页时设置全屏布局、隐藏状态栏与导航栏，退出时逐项恢复；屏幕常亮、亮度拉满，并记录进入前亮度用于恢复，避免高亮/全屏状态泄漏到编辑页。窗口能力统一封装在 `core/window/PlayWindowManager`，页面不再直接操作 `window` API
- **横屏满屏**：`autoFitOn` 开启且播放页为横屏时，按容器高度自动放大字号（滚动 50% / 静止 60%，用户设定字号作为下限，只放大不缩小）；编辑预览不受影响
- **镜像显示**：`mirrorOn` 通过 `scale(x: -1)` 左右翻转文字，适合隔着玻璃或车窗外观看
- 两个新开关在编辑页「横屏增强」行，配置经 preferences 与 RDB 配置 JSON 白名单双向持久化

### 修复

- 退出播放只恢复常亮与方向，导致全屏/隐藏系统栏/亮度提升残留到编辑页的问题
- 横屏后字号不随屏幕自适应、远距离可读性差的问题

### 验证结果

- `hvigorw assembleHap` 构建通过（DevEco Studio 自带工具链，`DEVECO_SDK_HOME` 指向 IDE 内 SDK）
- HarmonyOS 7.0.0 模拟器（Mate 90 Pro / 1280×2832）实测：系统日志确认 `reqOrientation:2`、视口切为 `2832×1280`；截图确认状态栏/导航栏隐藏、亮度拉满、文字镜像与满屏放大均生效
- 已知限制：模拟器为强制横屏，退出播放后的亮度/系统栏恢复仍建议在真机上复核；签名未配置（构建 WARN `Will skip sign`）

### 版本同步

- `harmony/AppScope/app.json5`：versionName `1.6` → `1.7`，versionCode `1006000` → `1007000`
- 真机复核建议（tag 已打）：退出播放后亮度/系统栏恢复在模拟器强制横屏下无法完整验证，真机上再点一次「显示弹幕 → 轻触返回」确认

## [1.6] - 2026-11-23

v1.5 缺陷修复：滚动循环带测量与定位修复、横屏设置健壮性、字号上限提升。

### 修复

- **无缝循环滚动失效**（v1.5 回归，两处叠加缺陷）：
  1. `onAreaChange` 返回的 `Area` 单位本就是 **vp**，代码误做 `px2vp` 换算，测量值缩小约 3 倍（文档 FAQ 确认 Area 单位为 vp）；
  2. 副本位置 = Row 布局偏移 + `translate` 偏移，被双重计入，副本实际间距 ≠ 循环节宽，环绕时文字跳变、出现空窗。
  重构为：内层 `Row({ space: 副本间距 })` 承载全部副本（副本节距恰为循环节宽），整条带单一 `translate` 平移 + 取模环绕，副本依次接替，滚动真正首尾相接；测量直接使用 Area 的 vp 值
- **横屏设置可能被静默吞掉**：屏幕常亮与方向设置原同处一个 `try`，常亮接口失败会连带跳过方向设置。拆分为独立调用互不阻断；方向设置失败日志升级为 error；页面 `onShown` 时重申窗口方向，避免 `onReady` 阶段竞态丢失

### 变更

- 字号上限 96 → **300**：拉满可让短文本铺满屏幕；弹幕库反序列化校验范围同步放宽（旧数据不受影响）

### 验证结果

- `devecocli check arkts`（4 个改动文件）+ `cd harmony && devecocli build` 构建通过

### 版本同步

- `harmony/AppScope/app.json5`：versionName `1.5` → `1.6`，versionCode `1005000` → `1006000`
- HANDOVER 路线图顺延：分享/导入 → v1.7，云同步 → v1.8+

## [1.5] - 2026-11-23

滚动体验修复：无缝循环滚动 + 方向模型简化（左右两向，横竖屏由展示模式区分）。

### 修复

- **无缝循环滚动**：原实现为"滚出屏幕 → 空窗期 → 从另一侧重新进入"。重构 DanmakuView 为**多副本循环带**——渲染多个相同文本副本，循环节宽 = 文字宽 + 间距，偏移取模环绕后副本依次接替，首尾相接永无空窗；副本数按屏幕宽度动态计算（横竖屏切换自动重建），间距随字号自适应（`max(24, 字号)`）
- **方向模型简化**：删除「向上 / 向下」滚动。上下滚动本质是横屏下的左右滚动，方向只保留**向左 / 向右 / 静止**；横竖屏由「展示模式」（竖屏 / 横屏，原「横屏播放」开关改为 Chip 二选一）区分，播放页按模式自动旋转屏幕

### 变更

- `DIR_UP` / `DIR_DOWN` 常量移除；RDB 反序列化方向白名单同步收紧，旧存量数据 `up` / `down` 自动回退默认 `left`
- 模型/组件/页面全链路清理纵向滚动状态（offsetY、双轴测量、Flex wrap 布局）

### 验证结果

- `devecocli check arkts`（5 个改动文件）+ `cd harmony && devecocli build` 构建通过

### 版本同步

- `harmony/AppScope/app.json5`：versionName `1.4` → `1.5`，versionCode `1004000` → `1005000`

## [1.4] - 2026-11-21

弹幕库 + 场景模板 + RelationalStore（RDB）数据层升级：可保存多条弹幕、内置场景一键套用，离"能用"再进一步。

### 新增

- **弹幕库**（路由 `danmaku_library`，新页面 `DanmakuLibrary.ets`）
  - 编辑页右上角「弹幕库」入口；底部新增「保存到库」按钮（名称默认取弹幕文本，Toast 反馈结果）
  - 库内点击任意记录/模板即应用配置并返回编辑页（`pushDestinationByName` 的 `onPop` + `pop(result)` 传配置）
  - 记录支持收藏（★ 星标，收藏优先排序）、删除（`showAlertDialog` 二次确认）
- **场景模板**：内置 6 个预设（应援打call / 生日祝福 / 告白表白 / 接机接站 / 为你加油 / 跨年倒数），横向滑动卡片，点击即套用
- **DanmakuLibraryRepository**：弹幕库数据层，RelationalStore 落库
  - `danmaku_library.db`（securityLevel S1），`library` 表存 name/config(JSON)/favorite/updated_at
  - `store.version` 版本化：首次建库 version 0 → 建表置 1，后续表结构升级在此递增补 DDL
  - 配置以 JSON 文本存储，读取时逐字段校验（方向/样式/特效白名单 + 数值范围），脏数据回退默认
- 新增模型：`DanmakuRecord`（库记录）、`DanmakuTemplate` + `DANMAKU_TEMPLATES`（内置模板）
- 新增颜色 Token：`danger`（删除）、`star_active`（收藏星标），base/dark 双目录登记

### 设计说明

- 弹幕库记录用 RDB 而非 preferences：列表查询/排序/增量版本化是关系型强项
- 单条"当前配置"（编辑草稿）保留 preferences（key-value 语义天然匹配），`DanmakuRepository` 对外接口不变
- 模板为只读常量不入库；点击模板 = 应用其配置，与库记录同一 `onPop` 通道

### 验证结果

- `devecocli check arkts`（6 个改动文件）+ `cd mobile && devecocli build` 构建通过

### 版本同步

- `mobile/AppScope/app.json5`：versionName `1.3` → `1.4`，versionCode `1003000` → `1004000`

## [1.3] - 2026-11-21

显示引擎补全：滚动方向四向扩展 + 字体样式 + 特效体系，全部设置实时预览、持久化生效。

### 新增

- **四向滚动**：滚动方向新增「向上 / 向下」纵向滚动，与原「向左 / 向右 / 静止」组合为五向（`DIR_UP` / `DIR_DOWN` 常量入 model）
- **字体样式**：常规 / 斜体 / 窄体（系统 HarmonyOS Sans Condensed）/ 等宽（monospace）四选一（`fontStyleVal` 字段 + `FONT_STYLE_*` 常量）
- **特效体系**：`glowOn` 布尔升级为 `effectVal` 单选特效（`EFFECT_*` 常量）
  - 发光：原有 textShadow 发光保留
  - 描边：8 向硬阴影环绕文字实现描边（亮处可读性提升，见 HANDOVER 差距②部分缓解）
  - 闪烁：透明度周期切换（约 0.8s 周期）
  - 无：关闭特效
- 彩虹色与特效可叠加（彩虹描边 / 彩虹闪烁均可生效）

### 变更

- DanmakuView 支持纵向滚动渲染：`translate` 双轴偏移 + 文字/容器宽高分别测量，方向切换经 `@Monitor` 重置滚动状态
- 编辑页「发光效果」开关改为「显示特效」四选一 Chip 组
- 滚动方向区改用 `Flex wrap` 布局，五向选项窄屏自动换行不溢出

### 验证结果

- `devecocli check arkts`（5 个改动文件）+ `cd mobile && devecocli build` 构建通过

### 版本同步

- `mobile/AppScope/app.json5`：versionName `1.2` → `1.3`，versionCode `1002000` → `1003000`

## [1.2] - 2026-11-20

仓库结构统一为 monorepo（参考 mark-reading 布局），版本号规范调整为两段式 `1.x`。

### 结构迁移（迁移映射）

- `AppScope/`、`entry/`、`hvigor/`、`hvigorfile.ts`、`build-profile.json5`、`code-linter.json5`、`oh-package.json5`、`oh-package-lock.json5` → `mobile/`（HarmonyOS 工程整体迁入，DevEco Studio 改打开 `mobile/`）
- `docs/HANDOVER.md` → 根目录 `HANDOVER.md`（交接文档与 README / CHANGELOG 同级）
- `docs/ARCHITECTURE.md` → `docs/architecture.md`（更名对齐参考布局）
- 根 `.gitignore` → `mobile/.gitignore`（HarmonyOS 专用规则随工程下沉）

### 新增

- `web/`：Web 端预留空壳（定位说明 README，配合 v1.5 分享/导入）
- `server/`：服务端预留空壳（定位说明 README，配合 v1.4 弹幕库 / v1.5 分享）
- 根 `.gitignore`：根级通用忽略规则
- **版本号规范**：三段式 `v主.次.修订` → 两段式 `v1.x`（`x` 上限 999），全部文档切换

### 文档

- **确定项目主体方向**：明确"手持弹幕产品"为唯一主线，工程模板与 AI 练手降级为附属定位（README / HANDOVER 定位重写）
- **新增工作交接文档**：项目概况、架构快照与关键决策记录、开发/发版流程、路线图、已知技术债
- **优化 README**：功能总览参数明细（字号 16–96、速度 1–10 档、字重三档）、仓库结构、文档导航
- **路线图顺延**：显示引擎 → v1.3、弹幕库/RDB → v1.4、分享/卡片 → v1.5（版本号被本轮占用一位）

### 验证结果

- `cd mobile && devecocli build` 构建通过（签名 WARN 为已知项，见 HANDOVER 技术债）

### 版本同步

- `mobile/AppScope/app.json5`：versionName `1.1.0` → `1.2`，versionCode `1001000` → `1002000`

## [1.1] - 2026-11-20

企业级分层架构改造，功能与视觉不变，为后续可持续新增功能铺路。

### 重构（架构）

- **单模块内分层**：新增 `core/`（log / theme / ui 基础设施）与 `features/danmaku/`（model / data / components / pages 业务模块），`pages/Index.ets` 退化为纯入口壳（只保留 Navigation 宿主）
- **统一日志**：新增 `core/log/Logger`，业务代码不再直接使用 hilog、不再各自定义 DOMAIN
- **主题系统**：新增 `core/theme/AppTheme` Token，原散落各页面的魔法色值全部迁入 `resources color.json`（base/dark 双目录），支持后续一键深浅色
- **通用组件抽取**：新增 `Chip` / `ColorSwatch` / `PrimaryButton` / `SettingRow`，编辑页内联重复代码大幅收敛
- **数据层**：弹幕配置持久化迁移至 `features/danmaku/data/DanmakuRepository`，页面不再直接访问 preferences；后续可平滑替换为 RDB / 云同步
- **状态管理统一 V2**：全部业务组件迁移到 `@ComponentV2` + `@Local` / `@Param` / `@Event`，避免 V1/V2 混用
- **路由命名空间化**：`playDanmaku` → `danmaku_play`，路由目的地文件移入 feature 目录

### 文档

- 新增 `README.md`（项目说明、目录结构、练手约定）
- 新增 `docs/ARCHITECTURE.md`（分层规则、依赖方向、新增功能步骤、演进路线）
- 新增本更新日志

## [1.0] - 2026-11-20

初始版本。

### 新增

- 手持弹幕编辑页：文本（≤30 字）、字号、字重、滚动方向、速度、颜色（预设色板 + 彩虹）、发光、横屏播放
- 全屏播放页：屏幕常亮、自动横竖屏、轻触返回
- 配置基于用户首选项持久化，启动自动恢复
- 路由表（router_map）管理目的地跳转
