# 更新日志

本项目版本号两段式 `v1.x`（`x` 从 0 递增，上限 999，无修订号），git tag 与 `mobile/AppScope/app.json5` 的 `versionName` 同步。每个版本一节，新版本在上。
历史 tag `v1.0.0` / `v1.1.0` 即下文 `1.0` / `1.1`；自 `1.2` 起 tag 使用两段式（如 `v1.2`）。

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
