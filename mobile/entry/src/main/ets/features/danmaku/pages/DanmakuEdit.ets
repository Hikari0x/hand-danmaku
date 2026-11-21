/**
 * 手持弹幕编辑页（应用首页内容）
 * 1. 顶部弹幕滚动实时预览；
 * 2. 弹幕内容输入（最多 30 字）；
 * 3. 显示设置：字号、字重、滚动方向、速度、颜色（含彩虹色）、发光、横屏播放；
 * 4. 底部“显示弹幕”按钮，携带配置进入全屏播放页；
 * 5. 配置经 DanmakuRepository 持久化，下次启动自动恢复。
 */
import { BusinessError } from '@kit.BasicServicesKit';
import { Logger } from '../../../core/log/Logger';
import { AppTheme } from '../../../core/theme/AppTheme';
import { Chip } from '../../../core/ui/Chip';
import { ColorSwatch } from '../../../core/ui/ColorSwatch';
import { PrimaryButton } from '../../../core/ui/PrimaryButton';
import { SettingRow } from '../../../core/ui/SettingRow';
import { DanmakuView } from '../components/DanmakuView';
import { DanmakuRepository } from '../data/DanmakuRepository';
import { DANMAKU_PRESET_COLORS, DIR_LEFT, DIR_RIGHT, DIR_STATIC, DanmakuSettings } from '../model/DanmakuSettings';

const LOG_TAG: string = 'DanmakuEdit';

@ComponentV2
export struct DanmakuEdit {
  /** 弹幕文本内容 */
  @Local textContent: string = '手持弹幕';
  /** 字号（fp） */
  @Local fontSizeVal: number = 48;
  /** 字重：300 细 / 400 常规 / 700 粗 */
  @Local fontWeightVal: number = 700;
  /** 滚动速度档位（1-10） */
  @Local speedVal: number = 4;
  /** 滚动方向 */
  @Local directionVal: string = DIR_LEFT;
  /** 文字颜色（十六进制） */
  @Local colorVal: string = '#FFFFFF';
  /** 彩虹色开关 */
  @Local rainbowOn: boolean = false;
  /** 发光效果开关 */
  @Local glowOn: boolean = true;
  /** 横屏播放开关 */
  @Local landscapeOn: boolean = false;

  /** 宿主 Navigation 的路由栈，由入口壳注入 */
  @Param editStack: NavPathStack = new NavPathStack();

  private repository: DanmakuRepository = new DanmakuRepository();

  aboutToAppear(): void {
    const hostCtx = this.getUIContext().getHostContext();
    if (hostCtx === null || hostCtx === undefined) {
      return;
    }
    this.repository.init(hostCtx);
    const saved: DanmakuSettings = this.repository.load();
    this.textContent = saved.text;
    this.fontSizeVal = saved.fontSizeVp;
    this.fontWeightVal = saved.fontWeightNum;
    this.speedVal = saved.speedVal;
    this.directionVal = saved.direction;
    this.colorVal = saved.colorHex;
    this.rainbowOn = saved.rainbowOn;
    this.glowOn = saved.glowOn;
    this.landscapeOn = saved.landscapeOn;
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
    cfg.speedVal = this.speedVal;
    cfg.direction = this.directionVal;
    cfg.colorHex = this.colorVal;
    cfg.rainbowOn = this.rainbowOn;
    cfg.glowOn = this.glowOn;
    cfg.landscapeOn = this.landscapeOn;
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

  build() {
    Column() {
      // 顶部标题栏
      Row() {
        Text('手持弹幕')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.textPrimary)
      }
      .width('100%')
      .height(56)
      .justifyContent(FlexAlign.Center)

      // 弹幕滚动实时预览区域
      Column() {
        DanmakuView({
          dmText: this.displayText(),
          dmFontSize: this.fontSizeVal,
          dmFontWeight: this.fontWeightVal,
          dmColor: this.colorVal,
          dmSpeed: this.speedVal,
          dmDirection: this.directionVal,
          dmRainbow: this.rainbowOn,
          dmGlow: this.glowOn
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

            // 字体大小
            SettingRow({ rowLabel: '字体大小', rowMarginTop: 12 }) {
              Slider({ value: this.fontSizeVal, min: 16, max: 96, step: 1 })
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

            // 滚动方向：向左 / 向右 / 静止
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

            // 发光效果开关
            SettingRow({ rowLabel: '发光效果' }) {
              Row() {
                Toggle({ type: ToggleType.Switch, isOn: this.glowOn })
                  .selectedColor(AppTheme.primary)
                  .onChange((isOn: boolean) => {
                    this.glowOn = isOn;
                  })
              }
              .layoutWeight(1)
              .justifyContent(FlexAlign.End)
            }

            // 横屏播放开关
            SettingRow({ rowLabel: '横屏播放' }) {
              Row() {
                Toggle({ type: ToggleType.Switch, isOn: this.landscapeOn })
                  .selectedColor(AppTheme.primary)
                  .onChange((isOn: boolean) => {
                    this.landscapeOn = isOn;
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

      // 底部“显示弹幕”按钮
      PrimaryButton({
        buttonLabel: '显示弹幕',
        onButtonClick: () => {
          this.startPlay();
        }
      })
      .margin({ top: 10, bottom: 24 })
    }
    .width('100%')
    .height('100%')
  }
}
