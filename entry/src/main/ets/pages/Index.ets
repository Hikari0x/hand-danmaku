/**
 * 手持弹幕编辑页（应用首页）
 * 1. 顶部弹幕滚动实时预览；
 * 2. 弹幕内容输入（最多 30 字）；
 * 3. 显示设置：字号、字重、滚动方向、速度、颜色（含彩虹色）、发光、横屏播放；
 * 4. 底部“显示弹幕”按钮，携带配置进入全屏播放页；
 * 5. 配置通过用户首选项持久化，下次启动自动恢复。
 */
import { preferences } from '@kit.ArkData';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { DanmakuSettings, DanmakuPrefsHelper, DIR_LEFT, DIR_RIGHT, DIR_STATIC } from '../common/DanmakuSettings';
import { DanmakuView } from '../components/DanmakuView';

const DOMAIN: number = 0x0001;
const LOG_TAG: string = 'DanmakuIndex';
const PREF_STORE_NAME: string = 'danmaku_prefs';

@Entry
@Component
struct Index {
  /** 弹幕文本内容 */
  @State textContent: string = '手持弹幕';
  /** 字号（fp） */
  @State fontSizeVal: number = 48;
  /** 字重：300 细 / 400 常规 / 700 粗 */
  @State fontWeightVal: number = 700;
  /** 滚动速度档位（1-10） */
  @State speedVal: number = 4;
  /** 滚动方向 */
  @State directionVal: string = DIR_LEFT;
  /** 文字颜色（十六进制） */
  @State colorVal: string = '#FFFFFF';
  /** 彩虹色开关 */
  @State rainbowOn: boolean = false;
  /** 发光效果开关 */
  @State glowOn: boolean = true;
  /** 横屏播放开关 */
  @State landscapeOn: boolean = false;

  pathStack: NavPathStack = new NavPathStack();
  private prefsStore: preferences.Preferences | null = null;
  private colorList: string[] = ['#FFFFFF', '#FF5252', '#FFD700', '#66BB6A', '#40C4FF', '#FF4081'];

  aboutToAppear(): void {
    this.loadSavedSettings();
  }

  /** 预览文案：未输入内容时显示占位提示 */
  displayText(): string {
    return this.textContent === '' ? '请输入弹幕内容' : this.textContent;
  }

  /** 选项文字颜色：选中白色，未选中灰色 */
  chipFontColor(on: boolean): ResourceColor {
    return on ? Color.White : '#999999';
  }

  /** 选项背景颜色：选中主题蓝，未选中深灰 */
  chipBgColor(on: boolean): ResourceColor {
    return on ? '#3D5AFE' : '#2A2A2A';
  }

  /** 色块描边颜色：选中白色，未选中深灰 */
  swatchBorderColor(on: boolean): ResourceColor {
    return on ? Color.White : '#555555';
  }

  /** 启动时恢复上次保存的配置 */
  loadSavedSettings(): void {
    const hostCtx = this.getUIContext().getHostContext();
    if (hostCtx === null || hostCtx === undefined) {
      return;
    }
    try {
      this.prefsStore = preferences.getPreferencesSync(hostCtx, { name: PREF_STORE_NAME });
      const saved: DanmakuSettings = DanmakuPrefsHelper.loadSettings(this.prefsStore);
      this.textContent = saved.text;
      this.fontSizeVal = saved.fontSizeVp;
      this.fontWeightVal = saved.fontWeightNum;
      this.speedVal = saved.speedVal;
      this.directionVal = saved.direction;
      this.colorVal = saved.colorHex;
      this.rainbowOn = saved.rainbowOn;
      this.glowOn = saved.glowOn;
      this.landscapeOn = saved.landscapeOn;
    } catch (err) {
      const e = err as BusinessError;
      hilog.warn(DOMAIN, LOG_TAG, 'load saved settings failed: %{public}s', e.message);
    }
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
    if (this.prefsStore !== null) {
      DanmakuPrefsHelper.saveSettings(this.prefsStore, cfg);
    }
    this.pathStack.pushDestinationByName('playDanmaku', cfg).catch((err: BusinessError) => {
      hilog.error(DOMAIN, LOG_TAG, 'push playDanmaku failed: %{public}d', err.code);
    });
  }

  build() {
    Navigation(this.pathStack) {
      Column() {
        // 顶部标题栏
        Row() {
          Text('手持弹幕')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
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
        .backgroundColor('#000000')
        .clip(true)

        // 中部可滚动区域：内容输入 + 显示设置
        Scroll() {
          Column() {
            // ---- 弹幕内容输入卡片 ----
            Column() {
              Text('弹幕内容')
                .fontSize(14)
                .fontColor('#999999')
                .margin({ bottom: 8 })

              TextInput({ text: this.textContent, placeholder: '请输入弹幕内容' })
                .width('100%')
                .height(44)
                .fontSize(15)
                .fontColor(Color.White)
                .placeholderColor('#888888')
                .backgroundColor('#2A2A2A')
                .borderRadius(8)
                .padding({ left: 12, right: 12 })
                .maxLength(30)
                .onChange((value: string) => {
                  this.textContent = value;
                })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .backgroundColor('#1E1E1E')
            .borderRadius(12)
            .padding(14)
            .margin({ left: 14, right: 14, top: 14 })

            // ---- 显示设置卡片 ----
            Column() {
              Text('显示设置')
                .fontSize(14)
                .fontColor('#999999')
                .margin({ bottom: 4 })

              // 字体大小
              Row() {
                Text('字体大小').fontSize(14).fontColor('#CCCCCC').width(72)
                Slider({ value: this.fontSizeVal, min: 16, max: 96, step: 1 })
                  .layoutWeight(1)
                  .selectedColor('#3D5AFE')
                  .trackColor('#333333')
                  .blockColor(Color.White)
                  .onChange((value: number, mode: SliderChangeMode) => {
                    this.fontSizeVal = Math.round(value);
                  })
                Text(`${this.fontSizeVal}`)
                  .fontSize(14)
                  .fontColor(Color.White)
                  .width(36)
                  .textAlign(TextAlign.Center)
              }
              .width('100%')
              .margin({ top: 12 })

              // 字体粗细：细 / 常规 / 粗
              Row() {
                Text('字体粗细').fontSize(14).fontColor('#CCCCCC').width(72)
                Row({ space: 10 }) {
                  Text('细')
                    .fontSize(14)
                    .fontColor(this.chipFontColor(this.fontWeightVal === 300))
                    .backgroundColor(this.chipBgColor(this.fontWeightVal === 300))
                    .borderRadius(13)
                    .padding({ left: 14, right: 14, top: 5, bottom: 5 })
                    .onClick(() => {
                      this.fontWeightVal = 300;
                    })
                  Text('常规')
                    .fontSize(14)
                    .fontColor(this.chipFontColor(this.fontWeightVal === 400))
                    .backgroundColor(this.chipBgColor(this.fontWeightVal === 400))
                    .borderRadius(13)
                    .padding({ left: 14, right: 14, top: 5, bottom: 5 })
                    .onClick(() => {
                      this.fontWeightVal = 400;
                    })
                  Text('粗')
                    .fontSize(14)
                    .fontColor(this.chipFontColor(this.fontWeightVal === 700))
                    .backgroundColor(this.chipBgColor(this.fontWeightVal === 700))
                    .borderRadius(13)
                    .padding({ left: 14, right: 14, top: 5, bottom: 5 })
                    .onClick(() => {
                      this.fontWeightVal = 700;
                    })
                }
                .layoutWeight(1)
                .justifyContent(FlexAlign.End)
              }
              .width('100%')
              .margin({ top: 14 })

              // 滚动方向：向左 / 向右 / 静止
              Row() {
                Text('滚动方向').fontSize(14).fontColor('#CCCCCC').width(72)
                Row({ space: 10 }) {
                  Text('向左')
                    .fontSize(14)
                    .fontColor(this.chipFontColor(this.directionVal === DIR_LEFT))
                    .backgroundColor(this.chipBgColor(this.directionVal === DIR_LEFT))
                    .borderRadius(13)
                    .padding({ left: 14, right: 14, top: 5, bottom: 5 })
                    .onClick(() => {
                      this.directionVal = DIR_LEFT;
                    })
                  Text('向右')
                    .fontSize(14)
                    .fontColor(this.chipFontColor(this.directionVal === DIR_RIGHT))
                    .backgroundColor(this.chipBgColor(this.directionVal === DIR_RIGHT))
                    .borderRadius(13)
                    .padding({ left: 14, right: 14, top: 5, bottom: 5 })
                    .onClick(() => {
                      this.directionVal = DIR_RIGHT;
                    })
                  Text('静止')
                    .fontSize(14)
                    .fontColor(this.chipFontColor(this.directionVal === DIR_STATIC))
                    .backgroundColor(this.chipBgColor(this.directionVal === DIR_STATIC))
                    .borderRadius(13)
                    .padding({ left: 14, right: 14, top: 5, bottom: 5 })
                    .onClick(() => {
                      this.directionVal = DIR_STATIC;
                    })
                }
                .layoutWeight(1)
                .justifyContent(FlexAlign.End)
              }
              .width('100%')
              .margin({ top: 14 })

              // 滚动速度：仅滚动模式下有意义
              if (this.directionVal !== DIR_STATIC) {
                Row() {
                  Text('滚动速度').fontSize(14).fontColor('#CCCCCC').width(72)
                  Slider({ value: this.speedVal, min: 1, max: 10, step: 1 })
                    .layoutWeight(1)
                    .selectedColor('#3D5AFE')
                    .trackColor('#333333')
                    .blockColor(Color.White)
                    .onChange((value: number, mode: SliderChangeMode) => {
                      this.speedVal = Math.round(value);
                    })
                  Text(`${this.speedVal}`)
                    .fontSize(14)
                    .fontColor(Color.White)
                    .width(36)
                    .textAlign(TextAlign.Center)
                }
                .width('100%')
                .margin({ top: 10 })
              }

              // 文字颜色：预设色板 + 彩虹色
              Row() {
                Text('文字颜色').fontSize(14).fontColor('#CCCCCC').width(72)
                Row({ space: 12 }) {
                  ForEach(this.colorList, (item: string) => {
                    Text('')
                      .width(26)
                      .height(26)
                      .borderRadius(13)
                      .backgroundColor(item)
                      .border({
                        width: 2,
                        color: this.swatchBorderColor(!this.rainbowOn && this.colorVal === item)
                      })
                      .onClick(() => {
                        this.colorVal = item;
                        this.rainbowOn = false;
                      })
                  }, (item: string) => item)
                  Text('')
                    .width(26)
                    .height(26)
                    .borderRadius(13)
                    .linearGradient({
                      angle: 90,
                      colors: [['#FF5252', 0], ['#FFD700', 0.35], ['#66BB6A', 0.65], ['#40C4FF', 1]]
                    })
                    .border({ width: 2, color: this.swatchBorderColor(this.rainbowOn) })
                    .onClick(() => {
                      this.rainbowOn = !this.rainbowOn;
                    })
                }
                .layoutWeight(1)
                .justifyContent(FlexAlign.End)
              }
              .width('100%')
              .margin({ top: 16 })

              // 发光效果开关
              Row() {
                Text('发光效果').fontSize(14).fontColor('#CCCCCC').width(72)
                Row() {
                  Toggle({ type: ToggleType.Switch, isOn: this.glowOn })
                    .selectedColor('#3D5AFE')
                    .onChange((isOn: boolean) => {
                      this.glowOn = isOn;
                    })
                }
                .layoutWeight(1)
                .justifyContent(FlexAlign.End)
              }
              .width('100%')
              .margin({ top: 14 })

              // 横屏播放开关
              Row() {
                Text('横屏播放').fontSize(14).fontColor('#CCCCCC').width(72)
                Row() {
                  Toggle({ type: ToggleType.Switch, isOn: this.landscapeOn })
                    .selectedColor('#3D5AFE')
                    .onChange((isOn: boolean) => {
                      this.landscapeOn = isOn;
                    })
                }
                .layoutWeight(1)
                .justifyContent(FlexAlign.End)
              }
              .width('100%')
              .margin({ top: 14 })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .backgroundColor('#1E1E1E')
            .borderRadius(12)
            .padding(14)
            .margin({ left: 14, right: 14, top: 12, bottom: 14 })
          }
          .width('100%')
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)

        // 底部“显示弹幕”按钮
        Button('显示弹幕')
          .width('92%')
          .height(50)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
          .backgroundColor('#3D5AFE')
          .borderRadius(25)
          .margin({ top: 10, bottom: 24 })
          .onClick(() => {
            this.startPlay();
          })
      }
      .width('100%')
      .height('100%')
    }
    .mode(NavigationMode.Stack)
    .hideTitleBar(true)
    .backgroundColor('#111111')
  }
}
