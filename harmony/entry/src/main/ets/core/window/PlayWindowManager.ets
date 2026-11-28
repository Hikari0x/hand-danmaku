/**
 * 播放窗口管理
 * 集中处理全屏播放期间的窗口能力：沉浸式全屏、隐藏系统栏、屏幕常亮、
 * 亮度拉满与恢复、屏幕方向。页面不直接操作 window API。
 *
 * 每个能力独立 try/catch：任一项失败不影响其他项；进入时记录原始亮度，
 * 退出时逐项恢复，避免把全屏/高亮状态泄漏到编辑页。
 */
import { window } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import { Logger } from '../log/Logger';

const LOG_TAG: string = 'PlayWindowManager';
/** 窗口亮度满值 */
const MAX_BRIGHTNESS: number = 1;
/** -1 表示跟随系统亮度（HarmonyOS 窗口亮度约定） */
const FOLLOW_SYSTEM_BRIGHTNESS: number = -1;

export class PlayWindowManager {
  private win: window.Window | null = null;
  /** 进入播放时的窗口亮度；小于 0 表示未取到，退出时恢复为跟随系统 */
  private originalBrightness: number = FOLLOW_SYSTEM_BRIGHTNESS;
  private applied: boolean = false;
  /** 防止 onReady 与 onShown 并发进入，重复读取已被改写的亮度 */
  private entering: boolean = false;

  /** 进入播放：拿到窗口、记下原始状态，然后应用播放态 */
  async enter(context: Context, landscape: boolean): Promise<void> {
    if (this.entering || this.win !== null) {
      return;
    }
    this.entering = true;
    try {
      this.win = await window.getLastWindow(context);
    } catch (err) {
      this.win = null;
      this.entering = false;
      PlayWindowManager.logFailure('get last window', err as BusinessError);
      return;
    }
    const win: window.Window = this.win;
    try {
      const brightness: number = win.getWindowProperties().brightness;
      this.originalBrightness = brightness >= 0 ? brightness : FOLLOW_SYSTEM_BRIGHTNESS;
    } catch (err) {
      this.originalBrightness = FOLLOW_SYSTEM_BRIGHTNESS;
      PlayWindowManager.logFailure('read window brightness', err as BusinessError);
    }
    this.applied = true;
    await this.apply(landscape);
    this.entering = false;
  }

  /** 页面再次显示时重申播放态（系统栏可能在退后台后恢复） */
  async reapply(context: Context, landscape: boolean): Promise<void> {
    if (this.entering) {
      return;
    }
    if (this.win === null) {
      await this.enter(context, landscape);
      return;
    }
    this.applied = true;
    await this.apply(landscape);
  }

  /** 退出播放：按进入前的状态逐项恢复，失败不阻断后续恢复 */
  async restore(): Promise<void> {
    if (!this.applied || this.win === null) {
      return;
    }
    this.applied = false;
    const win: window.Window = this.win;
    await PlayWindowManager.run('restore orientation', () =>
      win.setPreferredOrientation(window.Orientation.UNSPECIFIED));
    await PlayWindowManager.run('restore keep screen on', () =>
      win.setWindowKeepScreenOn(false));
    await PlayWindowManager.run('restore brightness', () =>
      win.setWindowBrightness(this.originalBrightness));
    await PlayWindowManager.run('restore system bars', () =>
      win.setWindowSystemBarEnable(['status', 'navigation']));
    await PlayWindowManager.run('restore full screen layout', () =>
      win.setWindowLayoutFullScreen(false));
  }

  /** 应用播放态：横屏方向 / 沉浸式全屏 / 隐藏系统栏 / 常亮 / 亮度拉满 */
  private async apply(landscape: boolean): Promise<void> {
    if (this.win === null) {
      return;
    }
    const target: window.Window = this.win;
    // 常亮与方向互不阻断（v1.6 经验）；其余项同样独立处理
    await PlayWindowManager.run('set keep screen on', () => target.setWindowKeepScreenOn(true));
    await PlayWindowManager.run('set orientation', () =>
      target.setPreferredOrientation(
        landscape ? window.Orientation.LANDSCAPE : window.Orientation.UNSPECIFIED), true);
    await PlayWindowManager.run('set full screen layout', () =>
      target.setWindowLayoutFullScreen(true));
    await PlayWindowManager.run('hide system bars', () =>
      target.setWindowSystemBarEnable([]));
    await PlayWindowManager.run('maximize brightness', () =>
      target.setWindowBrightness(MAX_BRIGHTNESS));
  }

  /** 统一执行一个窗口调用，忽略失败并保证后续调用继续进行 */
  private static async run(action: string, task: () => Promise<void>, isError: boolean = false): Promise<void> {
    try {
      await task();
    } catch (err) {
      if (isError) {
        Logger.error(LOG_TAG, `${action} failed: ${PlayWindowManager.describe(err as BusinessError)}`);
      } else {
        Logger.warn(LOG_TAG, `${action} failed: ${PlayWindowManager.describe(err as BusinessError)}`);
      }
    }
  }

  private static logFailure(action: string, err: BusinessError): void {
    Logger.warn(LOG_TAG, `${action} failed: ${err.code} ${err.message}`);
  }

  private static describe(err: BusinessError): string {
    return `${err.code} ${err.message}`;
  }
}
