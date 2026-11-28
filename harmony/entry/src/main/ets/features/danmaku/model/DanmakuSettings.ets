/**
 * 手持弹幕配置模型
 */

/** 弹幕滚动方向：向左滚动（默认） */
export const DIR_LEFT: string = 'left';
/** 弹幕滚动方向：向右滚动 */
export const DIR_RIGHT: string = 'right';
/** 弹幕滚动方向：静止居中 */
export const DIR_STATIC: string = 'static';

/** 字体样式：常规 */
export const FONT_STYLE_NORMAL: string = 'normal';
/** 字体样式：斜体 */
export const FONT_STYLE_ITALIC: string = 'italic';
/** 字体样式：窄体（系统内置 HarmonyOS Sans Condensed） */
export const FONT_STYLE_CONDENSED: string = 'condensed';
/** 字体样式：等宽体 */
export const FONT_STYLE_MONO: string = 'monospace';

/** 特效：无 */
export const EFFECT_NONE: string = 'none';
/** 特效：发光 */
export const EFFECT_GLOW: string = 'glow';
/** 特效：描边 */
export const EFFECT_OUTLINE: string = 'outline';
/** 特效：闪烁 */
export const EFFECT_BLINK: string = 'blink';

/** 预设文字颜色（色板顺序即展示顺序） */
export const DANMAKU_PRESET_COLORS: string[] =
  ['#FFFFFF', '#FF5252', '#FFD700', '#66BB6A', '#40C4FF', '#FF4081'];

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
  /** 字体样式 */
  fontStyleVal: string = FONT_STYLE_NORMAL;
  /** 滚动速度档位（1-10） */
  speedVal: number = 4;
  /** 滚动方向 */
  direction: string = DIR_LEFT;
  /** 文字颜色（十六进制） */
  colorHex: string = '#FFFFFF';
  /** 彩虹色开关 */
  rainbowOn: boolean = false;
  /** 显示特效（无/发光/描边/闪烁） */
  effectVal: string = EFFECT_GLOW;
  /** 横屏播放开关 */
  landscapeOn: boolean = false;
  /** 横屏满屏：播放时按屏幕高度自动放大字号（编辑预览不放大） */
  autoFitOn: boolean = false;
  /** 镜像显示：文字左右翻转，适合隔着玻璃或在车外/窗外观看 */
  mirrorOn: boolean = false;
}
