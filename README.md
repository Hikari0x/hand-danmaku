# hand-danmaku · 手持弹幕

HarmonyOS（ArkTS / ArkUI）手持弹幕应用：手机上编辑一条弹幕配置，全屏滚动展示。

**项目主体方向：把手持弹幕做成"能用"的产品**，一切规划围绕这条主线（版本路线图见 [HANDOVER.md](HANDOVER.md)）。
工程模板与 AI 编程练手均为**附属定位**：分层架构是长期维护产品所需的工程底座，不是项目目的；练手代码服从产品主线，不与主线争夺排期。

## 仓库结构（monorepo）

```
hand-danmaku/
├── harmony/       # 鸿蒙移动端：HarmonyOS 工程（当前唯一实际开发端）
├── web/           # 前端：Web 端（预留空壳，仅定位说明 README）
├── server/        # 后端：服务端（预留空壳，仅定位说明 README）
├── docs/          # 文档包（按端归档：harmony / web / server 子文件夹）
│   └── harmony/   # 鸿蒙移动端文档（architecture.md 架构说明）
├── README.md      # 项目说明
├── CHANGELOG.md   # 版本变更记录
├── HANDOVER.md    # 工作交接（现状、决策、路线图、技术债）
└── .gitignore     # 根级忽略规则（HarmonyOS 专用规则在 harmony/.gitignore）
```

## 移动端功能总览

| 能力 | 说明 |
|---|---|
| 弹幕编辑 | 文本（≤30 字）、字号 16–300（拉满可铺满屏幕）、字重（细/常规/粗）、字体样式（常规/斜体/窄体/等宽）、滚动方向（左/右/静止）、速度 1–10 档、颜色（6 预设色板 + 彩虹）、特效（无/发光/描边/闪烁，可与彩虹叠加）、展示模式（竖屏/横屏），编辑时实时预览 |
| 弹幕库 | 保存多条弹幕配置（RelationalStore 持久化）、收藏（★ 优先排序）、删除（二次确认）、点击记录一键套用到编辑页 |
| 场景模板 | 内置 6 个预设（应援 / 生日 / 告白 / 接机 / 加油 / 跨年），横向滑动点击即套用 |
| 全屏播放 | 沉浸全屏（隐藏系统栏）、屏幕常亮、亮度拉满并在退出时恢复、按配置自动横/竖屏、轻触返回编辑页 |
| 横屏增强 | 横屏满屏（播放时按屏幕高度自动放大字号）、镜像显示（文字左右翻转，适合隔玻璃观看） |
| 配置持久化 | 基于用户首选项（preferences），启动自动恢复上次配置 |

## 快速开始（移动端）

```bash
cd harmony
devecocli build                    # 构建
devecocli run --skip-build         # 运行到已连接的设备/模拟器
devecocli check arkts <files...>   # ArkTS 静态检查（提交前建议跑）
```

或在 DevEco Studio 中打开 `harmony/` 目录运行。

## 移动端目录结构

```
harmony/entry/src/main/ets/
├── core/                       # 基础设施层（与业务无关，禁止 import features）
│   ├── log/Logger.ets          # 统一日志封装（禁止直接用 hilog）
│   ├── theme/AppTheme.ets      # 主题 Token（颜色/圆角，禁止硬编码色值）
│   ├── window/PlayWindowManager.ets # 播放窗口：全屏/系统栏/常亮/亮度/方向统一管理
│   └── ui/                     # 通用基础组件
│       ├── Chip.ets            # 选项 Chip（选中态）
│       ├── ColorSwatch.ets     # 圆形色块（纯色/彩虹）
│       ├── PrimaryButton.ets   # 主操作按钮
│       └── SettingRow.ets      # 设置行（标签 + 内容槽）
├── features/                   # 业务层（feature 之间禁止互相 import）
│   └── danmaku/                # 手持弹幕
│       ├── model/              # 数据模型与常量
│       ├── data/               # Repository（页面不直接碰存储 API）
│       ├── components/         # feature 内复用组件（DanmakuView 滚动渲染）
│       └── pages/              # 页面（编辑页 / 播放页）
├── pages/Index.ets             # 入口壳：只有 Navigation 宿主，无业务
└── entryability/               # Ability 壳
```

## 文档导航

| 文档 | 内容 | 什么时候读 |
|---|---|---|
| [README.md](README.md) | 项目说明、仓库结构、功能 | 本文档，首先读 |
| [docs/harmony/architecture.md](docs/harmony/architecture.md) | 分层规则、依赖方向、新增功能 5 步流程 | 动手写代码前 |
| [CHANGELOG.md](CHANGELOG.md) | 各版本变更记录 | 了解版本历史 / 发版时追加 |
| [HANDOVER.md](HANDOVER.md) | 项目现状、决策记录、路线图、技术债 | 接手工作或规划新版本前 |

## 版本约定

- 版本号两段式 `v1.x`：`x` 从 0 递增，**上限 999**，无修订号；git tag 与 `harmony/AppScope/app.json5` 的 `versionName` 保持同步
- 每次发版在 [CHANGELOG.md](CHANGELOG.md) 顶部追加一节，git 打对应 tag（如 `v1.2`）

## 练手约定

用 AI 生成一遍、再手写一遍的重复页面，统一放 `harmony/entry/src/main/ets/features/practice_xxx/` 下。练手页面也必须遵守架构约定（用 core 组件、走主题 Token）；废弃的练手 feature 整目录删除即可，不影响其他模块。
