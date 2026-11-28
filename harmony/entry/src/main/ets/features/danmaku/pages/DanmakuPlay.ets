/**
 * 全屏弹幕播放页（路由：danmaku_play）
 * 1. 接收编辑页传入的弹幕配置，沉浸式全屏黑底展示；
 * 2. 播放期间屏幕常亮、亮度拉满、按配置切换横竖屏，退出时逐项恢复；
 * 3. 横屏满屏时按屏幕高度自动放大字号，支持镜像显示；
 * 4. 轻触屏幕任意位置返回编辑页。
 */
import { AppTheme } from '../../../core/theme/AppTheme';
import { PlayWindowManager } from '../../../core/window/PlayWindowManager';
import { DanmakuView } from '../components/DanmakuView';
import { DanmakuSettings } from '../model/DanmakuSettings';

const HINT_DURATION_MS: number = 3000;

@ComponentV2
export struct DanmakuPlay {
  /** 播放配置，由编辑页经路由参数传入 */
  @Local cfg: DanmakuSettings = new DanmakuSettings();
  /** 底部操作提示可见性，数秒后自动隐藏 */
  @Local hintVisible: boolean = true;

  private navPathStack: NavPathStack = new NavPathStack();
  private hintTimerId: number = -1;
  private windowManager: PlayWindowManager = new PlayWindowManager();
  /** onReady 拿到的宿主上下文，供 onShown 重申窗口状态使用 */
  private hostCtx: Context | null = null;

  aboutToDisappear(): void {
    if (this.hintTimerId !== -1) {
      clearTimeout(this.hintTimerId);
      this.hintTimerId = -1;
    }
    this.windowManager.restore();
  }

  /** 播放文案：空文本时显示占位提示 */
  displayText(): string {
    return this.cfg.text === '' ? '请输入弹幕内容' : this.cfg.text;
  }

  /** 进入播放：由 PlayWindowManager 统一处理全屏、系统栏、常亮、亮度与方向 */
  private async applyWindowSettings(): Promise<void> {
    const hostCtx = this.getUIContext().getHostContext();
    if (hostCtx === null || hostCtx === undefined) {
      return;
    }
    this.hostCtx = hostCtx;
    await this.windowManager.enter(hostCtx, this.cfg.landscapeOn);
  }

  /** 页面再次显示时重申播放态，避免退后台后系统栏/亮度恢复 */
  private reapplyWindowSettings(): void {
    if (this.hostCtx === null) {
      return;
    }
    this.windowManager.reapply(this.hostCtx, this.cfg.landscapeOn);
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
          dmEffect: this.cfg.effectVal,
          dmAutoFit: this.cfg.autoFitOn && this.cfg.landscapeOn,
          dmMirror: this.cfg.mirrorOn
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
      // 每次页面显示时重申播放态，避免 onReady 阶段竞态丢失横屏设置
      this.reapplyWindowSettings();
    })
    .onHidden(() => {
      // 退到后台或被遮挡时先恢复系统状态，回到页面再由 onShown 重新应用
      this.windowManager.restore();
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
