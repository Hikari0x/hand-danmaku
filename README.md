# HarmonyAi · 手持弹幕

HarmonyOS（ArkTS / ArkUI）手持弹幕应用。既是练手项目，也作为可持续演进的企业级工程模板：分层清晰、约定明确，新增页面/功能只需按目录约定落位，不碰存量代码。

## 功能

- 弹幕编辑：文本（≤30 字）、字号、字重、滚动方向、速度、颜色（预设色板 + 彩虹）、发光、横屏播放
- 全屏播放：屏幕常亮、自动横竖屏、轻触返回
- 配置持久化：基于用户首选项，启动自动恢复

## 快速开始

```bash
devecocli build          # 构建
devecocli run --skip-build   # 运行到已连接的设备/模拟器
devecocli check arkts <files...>  # ArkTS 静态检查（提交前建议跑）
```

或在 DevEco Studio 中直接打开运行。

## 目录结构

```
entry/src/main/ets/
├── core/                       # 基础设施层（与业务无关，禁止 import features）
│   ├── log/Logger.ets          # 统一日志封装（禁止直接用 hilog）
│   ├── theme/AppTheme.ets      # 主题 Token（颜色/圆角，禁止硬编码色值）
│   └── ui/                     # 通用基础组件
│       ├── Chip.ets            # 选项 Chip（选中态）
│       ├── ColorSwatch.ets     # 圆形色块（纯色/彩虹）
│       ├── PrimaryButton.ets   # 主操作按钮
│       └── SettingRow.ets      # 设置行（标签 + 内容槽）
├── features/                   # 业务层（feature 之间禁止互相 import）
│   └── danmaku/
│       ├── model/              # 数据模型
│       ├── data/               # Repository（页面不直接碰存储 API）
│       ├── components/         # feature 内复用组件
│       └── pages/              # 页面
├── pages/Index.ets             # 入口壳：只有 Navigation 宿主，无业务
└── entryability/               # Ability 壳
```

架构约定、依赖方向、新增功能步骤详见 [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)。

## 工作交接

项目现状、决策记录、待办路线图、已知技术债，统一维护在 [docs/HANDOVER.md](docs/HANDOVER.md)。接手工作或规划新版本前先读它；完成一个版本后记得同步更新该文档。

## 版本与更新日志

- 版本号 `v主.次.修订`，git tag 与 `AppScope/app.json5` 的 `versionName` 保持同步
- 每次发版在 [CHANGELOG.md](CHANGELOG.md) 顶部追加一节，git 打对应 tag（如 `v1.1.0`）

## 练手约定

用 AI 生成一遍、再手写一遍的重复页面，统一放 `features/<练习名>/` 下，命名如 `features/practice_xxx/`。练手页面也必须遵守架构约定（用 core 组件、走主题 Token），这正是检验抽象是否合格的试金石；废弃的练手 feature 整目录删除即可，不影响其他模块。
