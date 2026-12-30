/**
 * 弹幕配置仓库
 * 封装用户首选项（preferences）的读写，页面不直接接触存储 API。
 * 后续切换 RDB / 云同步时，只需替换本类实现，UI 与模型不动。
 */
import { preferences } from '@kit.ArkData';
import { Logger } from '../../../core/log/Logger';
import { DanmakuSettings } from '../model/DanmakuSettings';

const LOG_TAG: string = 'DanmakuRepository';
const PREF_STORE_NAME: string = 'danmaku_prefs';

export class DanmakuRepository {
  private static readonly KEY_TEXT: string = 'text';
  private static readonly KEY_FONT_SIZE: string = 'fontSize';
  private static readonly KEY_FONT_WEIGHT: string = 'fontWeight';
  private static readonly KEY_FONT_STYLE: string = 'fontStyle';
  private static readonly KEY_SPEED: string = 'speed';
  private static readonly KEY_DIRECTION: string = 'direction';
  private static readonly KEY_COLOR: string = 'color';
  private static readonly KEY_RAINBOW: string = 'rainbow';
  private static readonly KEY_EFFECT: string = 'effect';
  private static readonly KEY_LANDSCAPE: string = 'landscape';
  private static readonly KEY_AUTO_FIT: string = 'autoFit';
  private static readonly KEY_MIRROR: string = 'mirror';

  private store: preferences.Preferences | null = null;

  /** 初始化首选项存储，页面 aboutToAppear 中调用一次 */
  init(context: Context): void {
    try {
      this.store = preferences.getPreferencesSync(context, { name: PREF_STORE_NAME });
    } catch (err) {
      this.store = null;
      Logger.warn(LOG_TAG, `init preferences failed: ${JSON.stringify(err)}`);
    }
  }

  /** 读取配置，未初始化或读取失败的字段回退默认值 */
  load(): DanmakuSettings {
    const cfg: DanmakuSettings = new DanmakuSettings();
    if (this.store === null) {
      return cfg;
    }
    cfg.text = DanmakuRepository.readString(this.store, DanmakuRepository.KEY_TEXT, cfg.text);
    cfg.fontSizeVp = DanmakuRepository.readNumber(this.store, DanmakuRepository.KEY_FONT_SIZE, cfg.fontSizeVp);
    cfg.fontWeightNum = DanmakuRepository.readNumber(this.store, DanmakuRepository.KEY_FONT_WEIGHT, cfg.fontWeightNum);
    cfg.fontStyleVal = DanmakuRepository.readString(this.store, DanmakuRepository.KEY_FONT_STYLE, cfg.fontStyleVal);
    cfg.speedVal = DanmakuRepository.readNumber(this.store, DanmakuRepository.KEY_SPEED, cfg.speedVal);
    cfg.direction = DanmakuRepository.readString(this.store, DanmakuRepository.KEY_DIRECTION, cfg.direction);
    cfg.colorHex = DanmakuRepository.readString(this.store, DanmakuRepository.KEY_COLOR, cfg.colorHex);
    cfg.rainbowOn = DanmakuRepository.readBoolean(this.store, DanmakuRepository.KEY_RAINBOW, cfg.rainbowOn);
    cfg.effectVal = DanmakuRepository.readString(this.store, DanmakuRepository.KEY_EFFECT, cfg.effectVal);
    cfg.landscapeOn = DanmakuRepository.readBoolean(this.store, DanmakuRepository.KEY_LANDSCAPE, cfg.landscapeOn);
    cfg.autoFitOn = DanmakuRepository.readBoolean(this.store, DanmakuRepository.KEY_AUTO_FIT, cfg.autoFitOn);
    cfg.mirrorOn = DanmakuRepository.readBoolean(this.store, DanmakuRepository.KEY_MIRROR, cfg.mirrorOn);
    return cfg;
  }

  /** 更新缓存并异步落盘，成功返回 true */
  async save(cfg: DanmakuSettings): Promise<boolean> {
    if (this.store === null) {
      return false;
    }
    try {
      this.store.putSync(DanmakuRepository.KEY_TEXT, cfg.text);
      this.store.putSync(DanmakuRepository.KEY_FONT_SIZE, cfg.fontSizeVp);
      this.store.putSync(DanmakuRepository.KEY_FONT_WEIGHT, cfg.fontWeightNum);
      this.store.putSync(DanmakuRepository.KEY_FONT_STYLE, cfg.fontStyleVal);
      this.store.putSync(DanmakuRepository.KEY_SPEED, cfg.speedVal);
      this.store.putSync(DanmakuRepository.KEY_DIRECTION, cfg.direction);
      this.store.putSync(DanmakuRepository.KEY_COLOR, cfg.colorHex);
      this.store.putSync(DanmakuRepository.KEY_RAINBOW, cfg.rainbowOn);
      this.store.putSync(DanmakuRepository.KEY_EFFECT, cfg.effectVal);
      this.store.putSync(DanmakuRepository.KEY_LANDSCAPE, cfg.landscapeOn);
      this.store.putSync(DanmakuRepository.KEY_AUTO_FIT, cfg.autoFitOn);
      this.store.putSync(DanmakuRepository.KEY_MIRROR, cfg.mirrorOn);
      await this.store.flush();
      return true;
    } catch (err) {
      Logger.warn(LOG_TAG, `save settings failed: ${JSON.stringify(err)}`);
      return false;
    }
  }

  private static readString(store: preferences.Preferences, key: string, fallback: string): string {
    const raw: preferences.ValueType = store.getSync(key, fallback);
    return typeof raw === 'string' ? raw : fallback;
  }

  private static readNumber(store: preferences.Preferences, key: string, fallback: number): number {
    const raw: preferences.ValueType = store.getSync(key, fallback);
    return typeof raw === 'number' ? raw : fallback;
  }

  private static readBoolean(store: preferences.Preferences, key: string, fallback: boolean): boolean {
    const raw: preferences.ValueType = store.getSync(key, fallback);
    return typeof raw === 'boolean' ? raw : fallback;
  }
}
