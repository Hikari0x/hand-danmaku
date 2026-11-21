/**
 * 手持弹幕配置模型
 */

/** 弹幕滚动方向：向左滚动（默认） */
export const DIR_LEFT: string = 'left';
/** 弹幕滚动方向：向右滚动 */
export const DIR_RIGHT: string = 'right';
/** 弹幕滚动方向：静止居中 */
export const DIR_STATIC: string = 'static';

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
