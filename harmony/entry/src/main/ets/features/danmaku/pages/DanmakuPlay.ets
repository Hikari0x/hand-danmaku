/**
 * 全屏弹幕播放页（路由：danmaku_play）
 * 1. 接收编辑页传入的弹幕配置，全屏黑底展示；
 * 2. 播放期间保持屏幕常亮，按配置切换横竖屏；
 * 3. 轻触屏幕任意位置返回编辑页。
 */
import { window } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import { Logger } from '../../../core/log/Logger';
import { AppTheme } from '../../../core/theme/AppTheme';
import { DanmakuView } from '../components/DanmakuView';
import { DanmakuSettings } from '../model/DanmakuSettings';

const LOG_TAG: string = 'DanmakuPlay';
const HINT_DURATION_MS: number = 3000;

@ComponentV2
export struct DanmakuPlay {
  /** 播放配置，由编辑页经路由参数传入 */
  @Local cfg: DanmakuSettings = new DanmakuSettings();
  /** 底部操作提示可见性，数秒后自动隐藏 */
  @Local hintVisible: boolean = true;

  private navPathStack: NavPathStack = new NavPathStack();
  private hintTimerId: number = -1;

  aboutToDisappear(): void {
    if (this.hintTimerId !== -1) {
      clearTimeout(this.hintTimerId);
      this.hintTimerId = -1;
    }
    this.restoreWindowSettings();
  }

  /** 播放文案：空文本时显示占位提示 */
  displayText(): string {
    return this.cfg.text === '' ? '请输入弹幕内容' : this.cfg.text;
  }

  /** 播放期间保持屏幕常亮，按配置切换横竖屏 */
  async applyWindowSettings(): Promise<void> {
    const hostCtx = this.getUIContext().getHostContext();
    if (hostCtx === null || hostCtx === undefined) {
      return;
    }
    try {
      const win: window.Window = await window.getLastWindow(hostCtx);
      await win.setWindowKeepScreenOn(true);
    } catch (err) {
      const e = err as BusinessError;
      Logger.warn(LOG_TAG, `keep screen on failed: ${e.code} ${e.message}`);
    }
    await this.applyOrientation();
  }

  /** 按配置切换窗口方向；与常亮拆分独立调用，常亮失败不阻断横竖屏切换 */
  async applyOrientation(): Promise<void> {
    const hostCtx = this.getUIContext().getHostContext();
    if (hostCtx === null || hostCtx === undefined) {
      return;
    }
    try {
      const win: window.Window = await window.getLastWindow(hostCtx);
      await win.setPreferredOrientation(
        this.cfg.landscapeOn ? window.Orientation.LANDSCAPE : window.Orientation.UNSPECIFIED
      );
    } catch (err) {
      const e = err as BusinessError;
      Logger.error(LOG_TAG, `set preferred orientation failed: ${e.code} ${e.message}`);
    }
  }

  /** 退出播放时恢复屏幕常亮与窗口方向 */
  async restoreWindowSettings(): Promise<void> {
    const hostCtx = this.getUIContext().getHostContext();
    if (hostCtx === null || hostCtx === undefined) {
      return;
    }
    try {
      const win: window.Window = await window.getLastWindow(hostCtx);
      await win.setWindowKeepScreenOn(false);
    } catch (err) {
      const e = err as BusinessError;
      Logger.warn(LOG_TAG, `restore keep screen on failed: ${e.code} ${e.message}`);
    }
    try {
      const win: window.Window = await window.getLastWindow(hostCtx);
      await win.setPreferredOrientation(window.Orientation.UNSPECIFIED);
    } catch (err) {
      const e = err as BusinessError;
      Logger.warn(LOG_TAG, `restore orientation failed: ${e.code} ${e.message}`);
    }
  }

  build() {
    NavDestination() {
      Stack() {
        DanmakuView({
          dmText: this.displayText(),
          dmFontSize: this.cfg.fontSizeVp,
          dmFontWeight: this.cfg.fontWeightNum,
          dmFontStyle: this.cfg.fontStyleVal,
          dmColor: this.cfg.colorHex,
          dmSpeed: this.cfg.speedVal,
          dmDirection: this.cfg.direction,
          dmRainbow: this.cfg.rainbowOn,
          dmEffect: this.cfg.effectVal
        })

        if (this.hintVisible) {
          Column() {
            Text('轻触屏幕返回')
              .fontSize(12)
              .fontColor(AppTheme.textHint)
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.End)
          .alignItems(HorizontalAlign.Center)
          .padding({ bottom: 16 })
        }
      }
      .width('100%')
      .height('100%')
    }
    .hideTitleBar(true)
    .backgroundColor(AppTheme.previewBg)
    .onReady((ctx: NavDestinationContext) => {
      this.navPathStack = ctx.pathStack;
      const raw = ctx.pathInfo.param as DanmakuSettings;
      if (raw !== null && raw !== undefined) {
        this.cfg = raw;
      }
      this.applyWindowSettings();
      this.hintTimerId = setTimeout(() => {
        this.hintVisible = false;
      }, HINT_DURATION_MS);
    })
    .onShown(() => {
      // 每次页面显示时重申窗口方向，避免 onReady 阶段竞态丢失横屏设置
      this.applyOrientation();
    })
    .onClick(() => {
      // 轻触屏幕任意位置返回编辑页
      this.navPathStack.pop();
    })
  }
}

/**
 * 路由表构建函数：对应 router_map.json 中 danmaku_play 路由
 */
@Builder
export function danmakuPlayBuilder(): void {
  DanmakuPlay()
}
