/**
 * 手持弹幕编辑页（应用首页内容）
 * 1. 顶部弹幕滚动实时预览；
 * 2. 弹幕内容输入（最多 30 字）；
 * 3. 显示设置：字号、字重、字体样式、滚动方向（左/右/静止）、速度、颜色（含彩虹色）、特效、展示模式（竖屏/横屏）、横屏满屏、镜像；
 * 4. 底部“显示弹幕”按钮，携带配置进入全屏播放页；
 * 5. 配置经 DanmakuRepository 持久化，下次启动自动恢复。
 */
import { BusinessError } from '@kit.BasicServicesKit';
import { Logger } from '../../../core/log/Logger';
import { AppTheme } from '../../../core/theme/AppTheme';
import { Chip } from '../../../core/ui/Chip';
import { ColorSwatch } from '../../../core/ui/ColorSwatch';
import { SettingRow } from '../../../core/ui/SettingRow';
import { DanmakuView } from '../components/DanmakuView';
import { DanmakuLibraryRepository } from '../data/DanmakuLibraryRepository';
import { DanmakuRepository } from '../data/DanmakuRepository';
import {
  DANMAKU_PRESET_COLORS,
  DIR_LEFT,
  DIR_RIGHT,
  DIR_STATIC,
  EFFECT_BLINK,
  EFFECT_GLOW,
  EFFECT_NONE,
  EFFECT_OUTLINE,
  FONT_STYLE_CONDENSED,
  FONT_STYLE_ITALIC,
  FONT_STYLE_MONO,
  FONT_STYLE_NORMAL,
  DanmakuSettings
} from '../model/DanmakuSettings';

const LOG_TAG: string = 'DanmakuEdit';

@ComponentV2
export struct DanmakuEdit {
  /** 弹幕文本内容 */
  @Local textContent: string = '手持弹幕';
  /** 字号（fp） */
  @Local fontSizeVal: number = 48;
  /** 字重：300 细 / 400 常规 / 700 粗 */
  @Local fontWeightVal: number = 700;
  /** 字体样式：常规 / 斜体 / 窄体 / 等宽 */
  @Local fontStyleVal: string = FONT_STYLE_NORMAL;
  /** 滚动速度档位（1-10） */
  @Local speedVal: number = 4;
  /** 滚动方向 */
  @Local directionVal: string = DIR_LEFT;
  /** 文字颜色（十六进制） */
  @Local colorVal: string = '#FFFFFF';
  /** 彩虹色开关 */
  @Local rainbowOn: boolean = false;
  /** 显示特效：无 / 发光 / 描边 / 闪烁 */
  @Local effectVal: string = EFFECT_GLOW;
  /** 横屏播放开关 */
  @Local landscapeOn: boolean = false;
  /** 横屏满屏：播放时按屏幕高度放大字号 */
  @Local autoFitOn: boolean = false;
  /** 镜像显示：文字左右翻转 */
  @Local mirrorOn: boolean = false;

  /** 宿主 Navigation 的路由栈，由入口壳注入 */
  @Param editStack: NavPathStack = new NavPathStack();

  private repository: DanmakuRepository = new DanmakuRepository();
  private libraryRepository: DanmakuLibraryRepository = new DanmakuLibraryRepository();

  aboutToAppear(): void {
    const hostCtx = this.getUIContext().getHostContext();
    if (hostCtx === null || hostCtx === undefined) {
      return;
    }
    this.repository.init(hostCtx);
    this.libraryRepository.init(hostCtx);
    const saved: DanmakuSettings = this.repository.load();
    this.textContent = saved.text;
    this.fontSizeVal = saved.fontSizeVp;
    this.fontWeightVal = saved.fontWeightNum;
    this.fontStyleVal = saved.fontStyleVal;
    this.speedVal = saved.speedVal;
    this.directionVal = saved.direction;
    this.colorVal = saved.colorHex;
    this.rainbowOn = saved.rainbowOn;
    this.effectVal = saved.effectVal;
    this.landscapeOn = saved.landscapeOn;
    this.autoFitOn = saved.autoFitOn;
    this.mirrorOn = saved.mirrorOn;
  }

  /** 预览文案：未输入内容时显示占位提示 */
  displayText(): string {
    return this.textContent === '' ? '请输入弹幕内容' : this.textContent;
  }

  /** 由当前编辑状态构造弹幕配置 */
  buildSettings(): DanmakuSettings {
    const cfg: DanmakuSettings = new DanmakuSettings();
    cfg.text = this.textContent;
    cfg.fontSizeVp = this.fontSizeVal;
    cfg.fontWeightNum = this.fontWeightVal;
    cfg.fontStyleVal = this.fontStyleVal;
    cfg.speedVal = this.speedVal;
    cfg.direction = this.directionVal;
    cfg.colorHex = this.colorVal;
    cfg.rainbowOn = this.rainbowOn;
    cfg.effectVal = this.effectVal;
    cfg.landscapeOn = this.landscapeOn;
    cfg.autoFitOn = this.autoFitOn;
    cfg.mirrorOn = this.mirrorOn;
    return cfg;
  }

  /** 保存配置并进入全屏播放页 */
  startPlay(): void {
    const cfg: DanmakuSettings = this.buildSettings();
    this.repository.save(cfg);
    this.editStack.pushDestinationByName('danmaku_play', cfg).catch((err: BusinessError) => {
      Logger.error(LOG_TAG, `push danmaku_play failed: ${err.code}`);
    });
  }

  /** 保存当前配置到弹幕库（名称取弹幕文本） */
  saveToLibrary(): void {
    const name: string = this.textContent === '' ? '未命名弹幕' : this.textContent;
    const ok: boolean = this.libraryRepository.add(name, this.buildSettings());
    this.getUIContext().getPromptAction().showToast({
      message: ok ? '已保存到弹幕库' : '保存失败，请稍后重试'
    });
  }

  /** 打开弹幕库：选择记录/模板后经 onPop 应用其配置 */
  openLibrary(): void {
    this.editStack.pushDestinationByName('danmaku_library', '', (popInfo: PopInfo) => {
      const cfg = popInfo.result as DanmakuSettings;
      if (cfg !== null && cfg !== undefined && cfg instanceof DanmakuSettings) {
        this.applyConfig(cfg);
      }
    }).catch((err: BusinessError) => {
      Logger.error(LOG_TAG, `push danmaku_library failed: ${err.code}`);
    });
  }

  /** 应用弹幕库/模板挑回的配置到编辑状态 */
  applyConfig(cfg: DanmakuSettings): void {
    this.textContent = cfg.text;
    this.fontSizeVal = cfg.fontSizeVp;
    this.fontWeightVal = cfg.fontWeightNum;
    this.fontStyleVal = cfg.fontStyleVal;
    this.speedVal = cfg.speedVal;
    this.directionVal = cfg.direction;
    this.colorVal = cfg.colorHex;
    this.rainbowOn = cfg.rainbowOn;
    this.effectVal = cfg.effectVal;
    this.landscapeOn = cfg.landscapeOn;
    this.autoFitOn = cfg.autoFitOn;
    this.mirrorOn = cfg.mirrorOn;
  }

  build() {
    Column() {
      // 顶部标题栏：标题 + 弹幕库入口
      Row() {
        Text('手持弹幕')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.textPrimary)
        Text('弹幕库')
          .fontSize(14)
          .fontColor(AppTheme.textPrimary)
          .padding({ left: 14, right: 14, top: 6, bottom: 6 })
          .backgroundColor(AppTheme.inputBg)
          .borderRadius(AppTheme.radiusChip)
          .onClick(() => {
            this.openLibrary();
          })
      }
      .width('100%')
      .height(56)
      .justifyContent(FlexAlign.SpaceBetween)
      .padding({ left: 16, right: 16 })

      // 弹幕滚动实时预览区域
      Column() {
        DanmakuView({
          dmText: this.displayText(),
          dmFontSize: this.fontSizeVal,
          dmFontWeight: this.fontWeightVal,
          dmFontStyle: this.fontStyleVal,
          dmColor: this.colorVal,
          dmSpeed: this.speedVal,
          dmDirection: this.directionVal,
          dmRainbow: this.rainbowOn,
          dmEffect: this.effectVal
        })
      }
      .width('100%')
      .height(140)
      .backgroundColor(AppTheme.previewBg)
      .clip(true)

      // 中部可滚动区域：内容输入 + 显示设置
      Scroll() {
        Column() {
          // ---- 弹幕内容输入卡片 ----
          Column() {
            Text('弹幕内容')
              .fontSize(14)
              .fontColor(AppTheme.textSecondary)
              .margin({ bottom: 8 })

            TextInput({ text: this.textContent, placeholder: '请输入弹幕内容' })
              .width('100%')
              .height(44)
              .fontSize(15)
              .fontColor(AppTheme.textPrimary)
              .placeholderColor(AppTheme.textPlaceholder)
              .backgroundColor(AppTheme.inputBg)
              .borderRadius(8)
              .padding({ left: 12, right: 12 })
              .maxLength(30)
              .onChange((value: string) => {
                this.textContent = value;
              })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .backgroundColor(AppTheme.cardBg)
          .borderRadius(AppTheme.radiusCard)
          .padding(14)
          .margin({ left: 14, right: 14, top: 14 })

          // ---- 显示设置卡片 ----
          Column() {
            Text('显示设置')
              .fontSize(14)
              .fontColor(AppTheme.textSecondary)
              .margin({ bottom: 4 })

            // 字体大小：上限 300，拉满可让短文本铺满屏幕
            SettingRow({ rowLabel: '字体大小', rowMarginTop: 12 }) {
              Slider({ value: this.fontSizeVal, min: 16, max: 300, step: 1 })
                .layoutWeight(1)
                .selectedColor(AppTheme.primary)
                .trackColor(AppTheme.trackInactive)
                .blockColor(AppTheme.textPrimary)
                .onChange((value: number, mode: SliderChangeMode) => {
                  this.fontSizeVal = Math.round(value);
                })
              Text(`${this.fontSizeVal}`)
                .fontSize(14)
                .fontColor(AppTheme.textPrimary)
                .width(36)
                .textAlign(TextAlign.Center)
            }

            // 字体粗细：细 / 常规 / 粗
            SettingRow({ rowLabel: '字体粗细' }) {
              Row({ space: 10 }) {
                Chip({
                  label: '细',
                  chipOn: this.fontWeightVal === 300,
                  onChipClick: () => {
                    this.fontWeightVal = 300;
                  }
                })
                Chip({
                  label: '常规',
                  chipOn: this.fontWeightVal === 400,
                  onChipClick: () => {
                    this.fontWeightVal = 400;
                  }
                })
                Chip({
                  label: '粗',
                  chipOn: this.fontWeightVal === 700,
                  onChipClick: () => {
                    this.fontWeightVal = 700;
                  }
                })
              }
              .layoutWeight(1)
              .justifyContent(FlexAlign.End)
            }

            // 字体样式：常规 / 斜体 / 窄体 / 等宽
            SettingRow({ rowLabel: '字体样式' }) {
              Row({ space: 8 }) {
                Chip({
                  label: '常规',
                  chipOn: this.fontStyleVal === FONT_STYLE_NORMAL,
                  onChipClick: () => {
                    this.fontStyleVal = FONT_STYLE_NORMAL;
                  }
                })
                Chip({
                  label: '斜体',
                  chipOn: this.fontStyleVal === FONT_STYLE_ITALIC,
                  onChipClick: () => {
                    this.fontStyleVal = FONT_STYLE_ITALIC;
                  }
                })
                Chip({
                  label: '窄体',
                  chipOn: this.fontStyleVal === FONT_STYLE_CONDENSED,
                  onChipClick: () => {
                    this.fontStyleVal = FONT_STYLE_CONDENSED;
                  }
                })
                Chip({
                  label: '等宽',
                  chipOn: this.fontStyleVal === FONT_STYLE_MONO,
                  onChipClick: () => {
                    this.fontStyleVal = FONT_STYLE_MONO;
                  }
                })
              }
              .layoutWeight(1)
              .justifyContent(FlexAlign.End)
            }

            // 滚动方向：向左 / 向右 / 静止（横竖屏由展示模式决定，滚动始终沿屏幕宽边）
            SettingRow({ rowLabel: '滚动方向' }) {
              Row({ space: 10 }) {
                Chip({
                  label: '向左',
                  chipOn: this.directionVal === DIR_LEFT,
                  onChipClick: () => {
                    this.directionVal = DIR_LEFT;
                  }
                })
                Chip({
                  label: '向右',
                  chipOn: this.directionVal === DIR_RIGHT,
                  onChipClick: () => {
                    this.directionVal = DIR_RIGHT;
                  }
                })
                Chip({
                  label: '静止',
                  chipOn: this.directionVal === DIR_STATIC,
                  onChipClick: () => {
                    this.directionVal = DIR_STATIC;
                  }
                })
              }
              .layoutWeight(1)
              .justifyContent(FlexAlign.End)
            }

            // 滚动速度：仅滚动模式下有意义
            if (this.directionVal !== DIR_STATIC) {
              SettingRow({ rowLabel: '滚动速度', rowMarginTop: 10 }) {
                Slider({ value: this.speedVal, min: 1, max: 10, step: 1 })
                  .layoutWeight(1)
                  .selectedColor(AppTheme.primary)
                  .trackColor(AppTheme.trackInactive)
                  .blockColor(AppTheme.textPrimary)
                  .onChange((value: number, mode: SliderChangeMode) => {
                    this.speedVal = Math.round(value);
                  })
                Text(`${this.speedVal}`)
                  .fontSize(14)
                  .fontColor(AppTheme.textPrimary)
                  .width(36)
                  .textAlign(TextAlign.Center)
              }
            }

            // 文字颜色：预设色板 + 彩虹色
            SettingRow({ rowLabel: '文字颜色', rowMarginTop: 16 }) {
              Row({ space: 12 }) {
                ForEach(DANMAKU_PRESET_COLORS, (item: string) => {
                  ColorSwatch({
                    swatchColor: item,
                    swatchSelected: !this.rainbowOn && this.colorVal === item,
                    onSwatchClick: () => {
                      this.colorVal = item;
                      this.rainbowOn = false;
                    }
                  })
                }, (item: string) => item)
                ColorSwatch({
                  swatchRainbow: true,
                  swatchSelected: this.rainbowOn,
                  onSwatchClick: () => {
                    this.rainbowOn = !this.rainbowOn;
                  }
                })
              }
              .layoutWeight(1)
              .justifyContent(FlexAlign.End)
            }

            // 显示特效：无 / 发光 / 描边 / 闪烁
            SettingRow({ rowLabel: '显示特效' }) {
              Row({ space: 8 }) {
                Chip({
                  label: '无',
                  chipOn: this.effectVal === EFFECT_NONE,
                  onChipClick: () => {
                    this.effectVal = EFFECT_NONE;
                  }
                })
                Chip({
                  label: '发光',
                  chipOn: this.effectVal === EFFECT_GLOW,
                  onChipClick: () => {
                    this.effectVal = EFFECT_GLOW;
                  }
                })
                Chip({
                  label: '描边',
                  chipOn: this.effectVal === EFFECT_OUTLINE,
                  onChipClick: () => {
                    this.effectVal = EFFECT_OUTLINE;
                  }
                })
                Chip({
                  label: '闪烁',
                  chipOn: this.effectVal === EFFECT_BLINK,
                  onChipClick: () => {
                    this.effectVal = EFFECT_BLINK;
                  }
                })
              }
              .layoutWeight(1)
              .justifyContent(FlexAlign.End)
            }

            // 展示模式：竖屏 / 横屏（决定播放页屏幕方向）
            SettingRow({ rowLabel: '展示模式' }) {
              Row({ space: 10 }) {
                Chip({
                  label: '竖屏',
                  chipOn: !this.landscapeOn,
                  onChipClick: () => {
                    this.landscapeOn = false;
                  }
                })
                Chip({
                  label: '横屏',
                  chipOn: this.landscapeOn,
                  onChipClick: () => {
                    this.landscapeOn = true;
                  }
                })
              }
              .layoutWeight(1)
              .justifyContent(FlexAlign.End)
            }

            // 横屏增强：满屏（播放时按屏幕高度放大字号）/ 镜像（左右翻转）
            SettingRow({ rowLabel: '横屏增强' }) {
              Row({ space: 10 }) {
                Chip({
                  label: '满屏',
                  chipOn: this.autoFitOn,
                  onChipClick: () => {
                    this.autoFitOn = !this.autoFitOn;
                  }
                })
                Chip({
                  label: '镜像',
                  chipOn: this.mirrorOn,
                  onChipClick: () => {
                    this.mirrorOn = !this.mirrorOn;
                  }
                })
              }
              .layoutWeight(1)
              .justifyContent(FlexAlign.End)
            }
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .backgroundColor(AppTheme.cardBg)
          .borderRadius(AppTheme.radiusCard)
          .padding(14)
          .margin({ left: 14, right: 14, top: 12, bottom: 14 })
        }
        .width('100%')
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      // 底部操作区：保存到库 + 显示弹幕
      Row({ space: 12 }) {
        Button('保存到库')
          .layoutWeight(1)
          .height(50)
          .fontSize(16)
          .fontColor(AppTheme.textPrimary)
          .backgroundColor(AppTheme.inputBg)
          .borderRadius(AppTheme.radiusButton)
          .onClick(() => {
            this.saveToLibrary();
          })
        Button('显示弹幕')
          .layoutWeight(1.6)
          .height(50)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.textPrimary)
          .backgroundColor(AppTheme.primary)
          .borderRadius(AppTheme.radiusButton)
          .onClick(() => {
            this.startPlay();
          })
      }
      .width('92%')
      .margin({ top: 10, bottom: 24 })
    }
    .width('100%')
    .height('100%')
  }
}
