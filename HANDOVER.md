# 工作交接文档

> 最后更新：2026-11-21 · 对应版本：v1.2（tag 与 `mobile/AppScope/app.json5` versionName 同步）

## 1. 项目概况

- **主体方向（唯一主线）**：把手持弹幕做成"能用"的产品。所有版本规划、排期、技术决策以产品为主线展开。
- **附属定位**：工程模板与 AI 编程练手是副产品——分层架构是维护产品的工程底座，练手代码服从主线、不抢排期。
- **是什么**：HarmonyOS（ArkTS / ArkUI）手持弹幕应用。
- **项目名**：hand-danmaku（原 HarmonyAi，2026-11-21 更名，仓库简介同步改写）
- **仓库**：https://cnb.cool/Hikari0x/hand-danmaku（remote 名 `cnb`，main 分支；平台更名后若本地推送失败，执行 `git remote set-url cnb https://cnb.cool/Hikari0x/hand-danmaku.git`）
- **仓库结构**：monorepo（参考 mark-reading 布局）——`mobile/`（HarmonyOS 工程，唯一实际开发端）、`web/` 与 `server/`（预留空壳，仅定位说明）、`docs/`（architecture.md）、根级 README / CHANGELOG / HANDOVER / .gitignore
- **当前状态**：v1.2 的全部改动已完成并通过构建验证，但**尚未 commit、尚未打 tag**（工作区约 50 条变更：monorepo 全量迁移 + 文档重写 + 版本号调整）。下次接手第一件事见 §5 开头。功能为"单条弹幕编辑 → 全屏播放"，**尚处于 Demo 水平，未到"能用"级别**（差距见 §5 路线图）。
- **工作方式**：练习项目，常用"AI 生成一遍 + 手写一遍"的方式写重复页面；重复练手代码放 `features/practice_xxx/`，遵守架构约定，废弃整目录删除。

## 2. 必读文档（按顺序）

1. `README.md` — 项目说明、仓库结构、功能总览
2. `docs/architecture.md` — 分层规则、依赖方向、新增功能 5 步流程
3. `CHANGELOG.md` — 版本历史
4. `web/README.md`、`server/README.md` — 预留端定位说明

## 3. 当前架构快照

monorepo 根 → `mobile/`（HarmonyOS 工程，DevEco Studio 打开 `mobile/`）：

```
mobile/entry/src/main/ets/
├── core/                  # 基础设施（禁止 import features）
│   ├── log/Logger.ets
│   ├── theme/AppTheme.ets # 主题 Token，颜色在 resources color.json（base/dark）
│   └── ui/                # Chip / ColorSwatch / PrimaryButton / SettingRow
├── features/danmaku/      # 唯一业务模块
│   ├── model/DanmakuSettings.ets
│   ├── data/DanmakuRepository.ets   # preferences 封装，页面不碰存储
│   ├── components/DanmakuView.ets   # Text+translate+定时器 自绘滚动
│   └── pages/DanmakuEdit.ets / DanmakuPlay.ets
└── pages/Index.ets        # 纯入口壳（Navigation 宿主）
```

**关键决策记录（为什么是现在这样）：**

| 决策 | 理由 |
|---|---|
| 项目更名 HarmonyAi → hand-danmaku | 两单词表达"手持弹幕"，小写连字符格式，符合仓库命名规范 |
| monorepo：mobile / web / server / docs + 根级三文档 | 参考 mark-reading 布局统一；web/server 为分享与云同步预留，当前空壳不排期 |
| core / features 单模块内分层，暂不拆 HAR | 项目规模小，拆多模块收益 < 维护成本；触发条件见 architecture.md 演进备忘 |
| 状态管理统一 V2（@ComponentV2/@Local/@Param/@Event） | 避免 V1/V2 混用观察失效；新页面一律 V2 |
| 路由命名空间 `danmaku_play` | 多 feature 并存时路由名不冲突 |
| 页面 → Repository → preferences | 后续 v1.4 换 RDB / 云同步只动 data 层 |
| 颜色全部走 AppTheme + color.json（base/dark 同值） | 深色即设计稿；补浅色只需改 base/element/color.json |
| SettingRow 用 @Param `rowMarginTop` 而非外链 .margin() | 尾随闭包后链式属性解析器不支持（v1.1 实测） |
| 版本号两段式 `v1.x`（上限 999，无修订号） | 用户约定；历史三段式 tag v1.0.0 / v1.1.0 对应 1.0 / 1.1 |

## 4. 开发与发布流程

```bash
cd mobile                                   # 所有构建命令在 mobile/ 下执行
devecocli check arkts <改动的 .ets 文件>    # 提交前静态检查
devecocli build                             # 构建
devecocli run --skip-build                  # 运行到设备/模拟器
```

发版五步：根目录 `CHANGELOG.md` 追加条目 → `mobile/AppScope/app.json5` 改 versionName/versionCode → `devecocli build` 验证 → `git commit` → `git push cnb main --tags`（tag 两段式 `v1.x`，`x` 顺延、上限 999）。

## 5. 待办与路线图（下一步工作从这里开始）

**⚠ 下次开工第一步（v1.2 收尾发版）**：上轮已完成 monorepo 迁移并构建通过，但未提交。步骤：`git status` 复查 → `cd mobile && devecocli build` 复验 → 根目录 `git add -A && git commit`（建议信息：`refactor: monorepo 结构统一 + 版本规范两段式 (v1.2)`）→ `git tag v1.2` → `git push cnb main --tags`。完成后从下方 v1.3 开始。

**离"能用"的三个核心差距**：① 只能存一条配置 ② 亮处看不清（无描边/底色/亮度控制）③ 无模板与分享、缺乏留存点。

```
v1.3  显示引擎补全（建议下一步，纯 features/danmaku 内升级）
      - 文字描边：Text 不支持描边，需叠双层 Text 或改 Drawing(displaySync+Canvas) 重构 DanmakuView
      - 底色块/半透明底：model 加 bgEnabled/bgOpacity
      - 动画扩展：跳动/闪烁/呼吸（@ohos.curves + animateTo），动画枚举入 model
      - 播放时亮度拉满：window.setWindowScreenBrightness，退出恢复
      ⚠ 描边涉及 DanmakuView 渲染方式重构，越晚做迁移成本越高，优先排期

v1.4  弹幕库 + 场景模板 + RDB 迁移（数据层换血，Repository 对外接口不变）
      - 历史/收藏/预设模板 CRUD；preferences → RelationalStore 版本化迁移
      - 云同步服务可落 server/（当前预留空壳）

v1.5  分享/导入 + 桌面卡片（口令/二维码导入，FormExtensionAbility 卡片）
      - 分享落地页可落 web/（当前预留空壳）

v2.0  分布式双屏 + 平板适配（手机编辑、手表/平板显示，DistributedKVStore；deviceTypes 加 tablet）
```

## 6. 已知技术债 / 坑

- **签名未配置**：构建有 WARN `Will skip sign`，真机安装需在 DevEco Studio 手动配置 signingConfigs
- **历史 tag 为三段式**：`v1.0.0` / `v1.1.0` 与现行两段式规范不一致，保留作历史，自 v1.2 起两段式
- **DanmakuRepository 有 3 个 `getSync` 可能抛异常的 lint 警告**（preferences.ValueType 读取），未处理，属已知项
- **浅色模式未适配**：color.json base/dark 同值，切浅色不会出错但观感未设计
- **deviceTypes 只有 phone**：平板/折叠屏未适配
- **DanmakuView 依赖 `setInterval` 驱动滚动**：精度受事件循环影响，做描边重构时可评估改 displaySync 帧回调
- **EntryAbility/EntryBackupAbility 仍是模板代码**，hilog 直用未接 Logger，属可接受欠账

## 7. 版本历史摘要

| 版本 | 内容 |
|---|---|
| v1.0（原 v1.0.0） | 手持弹幕初始版本（编辑页 + 播放页 + preferences 持久化） |
| v1.1（原 v1.1.0） | 企业级分层改造：core/features 分层、主题 Token、通用组件、Repository、V2 状态、路由命名空间、三份文档 |
| v1.2 | monorepo 结构统一（mobile / web / server / docs + 根级三文档）；版本号改两段式 v1.x（上限 999）；确定产品主线方向 |
