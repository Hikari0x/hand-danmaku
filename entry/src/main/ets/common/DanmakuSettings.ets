/**
 * 手持弹幕配置模型与持久化辅助
 */
import { preferences } from '@kit.ArkData';

/** 弹幕滚动方向：向左滚动（默认） */
export const DIR_LEFT: string = 'left';
/** 弹幕滚动方向：向右滚动 */
export const DIR_RIGHT: string = 'right';
/** 弹幕滚动方向：静止居中 */
export const DIR_STATIC: string = 'static';

/**
 * 手持弹幕显示配置
 */
export class DanmakuSettings {
  /** 弹幕文本 */
  text: string = '手持弹幕';
  /** 字号（fp） */
  fontSizeVp: number = 48;
  /** 字重（100-900） */
  fontWeightNum: number = 700;
  /** 滚动速度档位（1-10） */
  speedVal: number = 4;
  /** 滚动方向 */
  direction: string = DIR_LEFT;
  /** 文字颜色（十六进制） */
  colorHex: string = '#FFFFFF';
  /** 彩虹色开关 */
  rainbowOn: boolean = false;
  /** 发光效果开关 */
  glowOn: boolean = true;
  /** 横屏播放开关 */
  landscapeOn: boolean = false;
}

/**
 * 弹幕配置持久化辅助类（基于用户首选项）
 */
export class DanmakuPrefsHelper {
  private static readonly KEY_TEXT: string = 'text';
  private static readonly KEY_FONT_SIZE: string = 'fontSize';
  private static readonly KEY_FONT_WEIGHT: string = 'fontWeight';
  private static readonly KEY_SPEED: string = 'speed';
  private static readonly KEY_DIRECTION: string = 'direction';
  private static readonly KEY_COLOR: string = 'color';
  private static readonly KEY_RAINBOW: string = 'rainbow';
  private static readonly KEY_GLOW: string = 'glow';
  private static readonly KEY_LANDSCAPE: string = 'landscape';

  /** 从首选项读取配置，读取失败的字段回退默认值 */
  static loadSettings(store: preferences.Preferences): DanmakuSettings {
    const cfg: DanmakuSettings = new DanmakuSettings();
    cfg.text = DanmakuPrefsHelper.readString(store, DanmakuPrefsHelper.KEY_TEXT, cfg.text);
    cfg.fontSizeVp = DanmakuPrefsHelper.readNumber(store, DanmakuPrefsHelper.KEY_FONT_SIZE, cfg.fontSizeVp);
    cfg.fontWeightNum = DanmakuPrefsHelper.readNumber(store, DanmakuPrefsHelper.KEY_FONT_WEIGHT, cfg.fontWeightNum);
    cfg.speedVal = DanmakuPrefsHelper.readNumber(store, DanmakuPrefsHelper.KEY_SPEED, cfg.speedVal);
    cfg.direction = DanmakuPrefsHelper.readString(store, DanmakuPrefsHelper.KEY_DIRECTION, cfg.direction);
    cfg.colorHex = DanmakuPrefsHelper.readString(store, DanmakuPrefsHelper.KEY_COLOR, cfg.colorHex);
    cfg.rainbowOn = DanmakuPrefsHelper.readBoolean(store, DanmakuPrefsHelper.KEY_RAINBOW, cfg.rainbowOn);
    cfg.glowOn = DanmakuPrefsHelper.readBoolean(store, DanmakuPrefsHelper.KEY_GLOW, cfg.glowOn);
    cfg.landscapeOn = DanmakuPrefsHelper.readBoolean(store, DanmakuPrefsHelper.KEY_LANDSCAPE, cfg.landscapeOn);
    return cfg;
  }

  /** 保存配置到首选项并落盘，成功返回 true */
  static saveSettings(store: preferences.Preferences, cfg: DanmakuSettings): boolean {
    try {
      store.putSync(DanmakuPrefsHelper.KEY_TEXT, cfg.text);
      store.putSync(DanmakuPrefsHelper.KEY_FONT_SIZE, cfg.fontSizeVp);
      store.putSync(DanmakuPrefsHelper.KEY_FONT_WEIGHT, cfg.fontWeightNum);
      store.putSync(DanmakuPrefsHelper.KEY_SPEED, cfg.speedVal);
      store.putSync(DanmakuPrefsHelper.KEY_DIRECTION, cfg.direction);
      store.putSync(DanmakuPrefsHelper.KEY_COLOR, cfg.colorHex);
      store.putSync(DanmakuPrefsHelper.KEY_RAINBOW, cfg.rainbowOn);
      store.putSync(DanmakuPrefsHelper.KEY_GLOW, cfg.glowOn);
      store.putSync(DanmakuPrefsHelper.KEY_LANDSCAPE, cfg.landscapeOn);
      store.flushSync();
      return true;
    } catch (err) {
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
