# 工作交接文档

> 最后更新：2026-12-25 · 对应版本：v1.7（已打 tag，与 `harmony/AppScope/app.json5` versionName 同步；另有未发布的大字号文本截断修复）

## 1. 项目概况

- **主体方向（唯一主线）**：把手持弹幕做成"能用"的产品。所有版本规划、排期、技术决策以产品为主线展开。
- **附属定位**：工程模板与 AI 编程练手是副产品——分层架构是维护产品的工程底座，练手代码服从主线、不抢排期。
- **是什么**：HarmonyOS（ArkTS / ArkUI）手持弹幕应用。
- **项目名**：hand-danmaku（原 HarmonyAi，2026-11-21 更名，仓库简介同步改写）
- **仓库**：https://cnb.cool/Hikari0x/hand-danmaku（remote 名 `cnb`，main 分支；平台更名后若本地推送失败，执行 `git remote set-url cnb https://cnb.cool/Hikari0x/hand-danmaku.git`）
- **仓库结构**：monorepo——`harmony/`（鸿蒙移动端工程，唯一实际开发端）、`web/`（前端，预留空壳）、`server/`（后端，预留空壳）、`docs/`（文档包，按端归档 `docs/<端>/`：harmony / web / server）、根级 README / CHANGELOG / HANDOVER / .gitignore
- **当前状态**：v1.7（横屏播放体验增强）已构建通过、HarmonyOS 模拟器验证横屏/全屏/亮度/镜像/满屏，并已提交打 tag、推送至 cnb 远端；v1.6 及之前已发版。下一步继续 §5 的 v1.8 分享/导入。**离"能用"仍有差距**：分享/导入与留存点缺失（见 §5 路线图）。
- **工作方式**：练习项目，常用"AI 生成一遍 + 手写一遍"的方式写重复页面；重复练手代码放 `features/practice_xxx/`，遵守架构约定，废弃整目录删除。

## 2. 必读文档（按顺序）

1. `README.md` — 项目说明、仓库结构、功能总览
2. `docs/harmony/architecture.md` — 分层规则、依赖方向、新增功能 5 步流程
3. `CHANGELOG.md` — 版本历史
4. `web/README.md`、`server/README.md` — 预留端定位说明

## 3. 当前架构快照

monorepo 根 → `harmony/`（HarmonyOS 工程，DevEco Studio 打开 `harmony/`）：

```
harmony/entry/src/main/ets/
├── core/                  # 基础设施（禁止 import features）
│   ├── log/Logger.ets
│   ├── theme/AppTheme.ets # 主题 Token，颜色在 resources color.json（base/dark）
│   ├── window/PlayWindowManager.ets # 全屏/系统栏/常亮/亮度/方向统一管理
│   └── ui/                # Chip / ColorSwatch / PrimaryButton / SettingRow
├── features/danmaku/      # 唯一业务模块
│   ├── model/DanmakuSettings.ets      # 单条配置 + 方向/样式/特效常量
│   ├── model/DanmakuRecord.ets        # 弹幕库记录
│   ├── model/DanmakuTemplates.ets     # 内置场景模板
│   ├── data/DanmakuRepository.ets     # 当前配置：preferences 封装
│   ├── data/DanmakuLibraryRepository.ets  # 弹幕库：RelationalStore 版本化封装
│   ├── components/DanmakuView.ets     # Text+translate+定时器 自绘滚动
│   └── pages/DanmakuEdit.ets / DanmakuPlay.ets / DanmakuLibrary.ets
└── pages/Index.ets        # 纯入口壳（Navigation 宿主）
```

**关键决策记录（为什么是现在这样）：**

| 决策 | 理由 |
|---|---|
| 项目更名 HarmonyAi → hand-danmaku | 两单词表达"手持弹幕"，小写连字符格式，符合仓库命名规范 |
| monorepo：harmony / web / server / docs + 根级三文档 | 参考 mark-reading 布局统一；web/server 为分享与云同步预留，当前空壳不排期 |
| core / features 单模块内分层，暂不拆 HAR | 项目规模小，拆多模块收益 < 维护成本；触发条件见 architecture.md 演进备忘 |
| 状态管理统一 V2（@ComponentV2/@Local/@Param/@Event） | 避免 V1/V2 混用观察失效；新页面一律 V2 |
| 路由命名空间 `danmaku_play` | 多 feature 并存时路由名不冲突 |
| 页面 → Repository → preferences | 后续 v1.4 换 RDB / 云同步只动 data 层 |
| 颜色全部走 AppTheme + color.json（base/dark 同值） | 深色即设计稿；补浅色只需改 base/element/color.json |
| SettingRow 用 @Param `rowMarginTop` 而非外链 .margin() | 尾随闭包后链式属性解析器不支持（v1.1 实测） |
| 版本号两段式 `v1.x`（上限 999，无修订号） | 用户约定；历史三段式 tag v1.0.0 / v1.1.0 对应 1.0 / 1.1 |
| 描边用 textShadow 8 向硬阴影实现（v1.3） | 不引入双层 Text 叠加或 Drawing 重构，单组件内完成；`radius:0` 硬阴影即描边效果 |
| 特效单选 `effectVal`（v1.3）取代 glowOn 布尔 | 发光/描边/闪烁互斥单选语义清晰；旧偏好 key `glow` 弃用，回退默认发光 |
| 弹幕库落 RDB、当前配置保留 preferences（v1.4） | 库记录需列表查询/排序/版本化迁移，关系型强项；编辑草稿是单键值语义，preferences 天然匹配 |
| 弹幕库配置列存 JSON 文本（v1.4） | 后续加配置字段不动表结构，parse 逐字段白名单校验防脏数据 |
| 库页选配置走 `pop(result)` + `onPop` 回调（v1.4） | 配置对象随路由栈回传，不引入全局状态；模板与库记录同一通道 |
| 移动端目录 `mobile/` → `harmony/`（2026-11-21） | 目录名与端技术栈对齐（harmony 即 HarmonyOS 端），消除"mobile"语义模糊；`git mv` 保留历史 |
| 初始结构规范（2026-11-21）：工程目录 `web` / `server` / `harmony`，文档包 `docs/<端>/` 同名归档 | 三端命名统一；docs 按端分文件夹，端文档不再散落 `docs/` 根（architecture.md → `docs/harmony/`，web/server 文档随开工补充） |
| 无缝循环用多副本循环带（v1.5） | 单文本"滚出再进入"必有空窗；内层 `Row({space})` 承载副本、副本节距 = 循环节宽，整条带单一 `translate` + 取模环绕即首尾相接（v1.6 修正：副本不单独 translate，避免与 Row 布局偏移双重计入） |
| 删除上下滚动方向，横竖屏由展示模式区分（v1.5） | 上下滚动本质是横屏下的左右滚动，属概念冗余；方向只留左/右/静止，展示模式（竖屏/横屏）决定播放页屏幕方向；旧存量数据 up/down 经反序列化白名单回退默认 left |
| 屏幕常亮与方向设置拆分独立 try（v1.6） | 两者原同处一个 try，任一失败连带跳过另一个；拆分后互不阻断，方向失败日志升级 error 便于定位 |
| 字号上限 300（v1.6） | 96 拉满也无法铺满屏幕；300 下短文本可达满屏效果，弹幕库校验范围同步放宽 |
| 播放期窗口能力下沉 `core/window/PlayWindowManager`（v1.7） | 原「横屏」只设方向，未隐藏系统栏、未全屏布局、未提升亮度且退出不恢复；市场同类应用均已解决。集中管理后可逐项恢复，避免状态泄漏到编辑页 |
| 横屏满屏按容器高度放大字号（v1.7） | 横屏屏幕更宽更矮，固定 fp 字号显得小；按容器高度取 50%（滚动）/60%（静止），用户字号作为下限只放大不缩小；仅在播放页生效，不影响编辑预览 |
| 镜像显示 `mirrorOn`（v1.7） | 市场常见能力：隔着玻璃/车窗外观看需左右翻转文字；用组件 scale(x:-1) 实现，不引入第二套布局 |

## 4. 开发与发布流程

```bash
cd harmony                                   # 所有构建命令在 harmony/ 下执行
devecocli check arkts <改动的 .ets 文件>    # 提交前静态检查
devecocli build                             # 构建
devecocli run --skip-build                  # 运行到设备/模拟器
```

发版五步：根目录 `CHANGELOG.md` 追加条目 → `harmony/AppScope/app.json5` 改 versionName/versionCode → `devecocli build` 验证 → `git commit` → `git push cnb main --tags`（tag 两段式 `v1.x`，`x` 顺延、上限 999）。

## 5. 待办与路线图（下一步工作从这里开始）

**离"能用"的核心差距**：① 无分享/导入（口令/二维码），弹幕库只能本机自用 ② 留存点弱（模板已内置，但无用户自定义模板）③ 亮处可读性的底色块/亮度控制未做。

```
v1.7  横屏播放体验增强（已完成，模拟器验证通过，已打 tag）
      - 沉浸式全屏 + 隐藏系统栏 + 屏幕常亮 + 亮度拉满，退出逐项恢复（core/window/PlayWindowManager）
      - 横屏满屏字号（按容器高度自适应）+ 镜像显示；model/preferences/RDB 反序列化白名单已同步

v1.8  分享/导入 + 桌面卡片（口令/二维码导入，FormExtensionAbility 卡片）
      - 分享落地页可落 web/（当前预留空壳）
      - 口令编码：DanmakuSettings → base64/JSON 压缩串，库页加「导入」入口

v1.8+ 显示引擎增量（v1.3 未覆盖部分，随需排期）
      - 底色块/半透明底：model 加 bgEnabled/bgOpacity
      - 动画扩展：跳动/呼吸（@ohos.curves + animateTo），闪烁已在 v1.3 落地
      - 用户自定义模板（收藏的库记录可转模板）
      - 注：播放时亮度拉满与退出恢复已在 v1.7 落地

v1.8+ 云同步（弹幕库跨设备，可落 server/）
      - 库表已 RDB 版本化（store.version），同步字段（uuid/deleted_at）在此版加

v2.0  分布式双屏 + 平板适配（手机编辑、手表/平板显示，DistributedKVStore；deviceTypes 加 tablet）
```

## 6. 已知技术债 / 坑

- **签名未配置**：构建有 WARN `Will skip sign`，真机安装需在 DevEco Studio 手动配置 signingConfigs
- **历史 tag 为三段式**：`v1.0.0` / `v1.1.0` 与现行两段式规范不一致，保留作历史，自 v1.2 起两段式
- **DanmakuRepository 有 3 个 `getSync` 可能抛异常的 lint 警告**（preferences.ValueType 读取），未处理，属已知项
- **浅色模式未适配**：color.json base/dark 同值，切浅色不会出错但观感未设计
- **deviceTypes 只有 phone**：平板/折叠屏未适配
- **DanmakuView 依赖 `setInterval` 驱动滚动**：精度受事件循环影响，做描边重构时可评估改 displaySync 帧回调
- **`onAreaChange` 返回的 `Area` 单位是 vp**（v1.5 曾误做 `px2vp` 换算致测量缩小 3 倍，v1.6 已修）：后续任何组件测量直接用 Area 值，勿再转换单位；而 `MeasureUtils.measureText` 返回 **px**，用于计算整句文本宽度时必须 `px2vp`——两者单位相反，勿混用
- **大字号文本宽度不能依赖 `onAreaChange` 反推**（2026-12-25 修复）：副本 `Text` 未设显式宽度时受父 `Row` 宽度与 `maxLines(1)` 约束，300fp 下「原神启动」被裁成约一字宽、循环带只剩首字；现改为 `MeasureUtils.measureText` 测量后 `.width()` + `.flexShrink(0)`，静止模式超宽则等比缩字
- **EntryAbility/EntryBackupAbility 仍是模板代码**，hilog 直用未接 Logger，属可接受欠账

## 7. 版本历史摘要

| 版本 | 内容 |
|---|---|
| v1.7（模拟器验证通过，已打 tag） | 横屏播放体验增强：沉浸全屏 + 隐藏系统栏 + 亮度管理与恢复、横屏满屏字号、镜像显示；窗口能力下沉 core/window |
| v1.0（原 v1.0.0） | 手持弹幕初始版本（编辑页 + 播放页 + preferences 持久化） |
| v1.1（原 v1.1.0） | 企业级分层改造：core/features 分层、主题 Token、通用组件、Repository、V2 状态、路由命名空间、三份文档 |
| v1.2 | monorepo 结构统一（mobile / web / server / docs + 根级三文档）；版本号改两段式 v1.x（上限 999）；确定产品主线方向 |
| v1.3 | 显示引擎补全：滚动方向扩至四向+静止（横竖屏均可滚动、方向可切换）、字体样式（斜体/窄体/等宽）、特效体系（发光/描边/闪烁，`effectVal` 单选取代 glowOn） |
| v1.4 | 弹幕库 + 场景模板 + RDB：DanmakuLibraryRepository（RelationalStore 版本化）、弹幕库页（收藏/删除/套用）、内置 6 场景模板、编辑页保存到库与 onPop 配置回传 |
| v1.5 | 无缝循环滚动（多副本循环带，首尾相接无空窗）+ 方向模型简化（删上下滚动，方向只留左/右/静止；「横屏播放」改「展示模式」竖屏/横屏 Chip） |
| v1.6 | v1.5 缺陷修复：循环带测量单位（Area 为 vp 勿 px2vp）与副本定位（内层 Row 整带 translate）修复、常亮/方向拆分独立调用 + onShown 重申、字号上限 96 → 300 |
