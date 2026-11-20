# 更新日志

本项目版本号形如 `v主.次.修订`，git tag 与 `AppScope/app.json5` 的 `versionName` 同步。每个版本一节，新版本在上。

## [1.1.0] - 2026-11-20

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

## [1.0.0] - 2026-11-20

初始版本。

### 新增

- 手持弹幕编辑页：文本（≤30 字）、字号、字重、滚动方向、速度、颜色（预设色板 + 彩虹）、发光、横屏播放
- 全屏播放页：屏幕常亮、自动横竖屏、轻触返回
- 配置基于用户首选项持久化，启动自动恢复
- 路由表（router_map）管理目的地跳转
