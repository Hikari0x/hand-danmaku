/**
 * 内置场景模板：常见使用场景的一键套用预设
 * 模板为只读常量，不入库；点击模板即应用其配置。
 */
import {
  DIR_LEFT,
  DIR_STATIC,
  EFFECT_BLINK,
  EFFECT_GLOW,
  EFFECT_OUTLINE,
  DanmakuSettings
} from './DanmakuSettings';

/** 场景模板：模板名 + 完整弹幕配置 */
export class DanmakuTemplate {
  /** 模板名称 */
  name: string = '';
  /** 模板弹幕配置 */
  config: DanmakuSettings = new DanmakuSettings();
}

/** 按字段快速构造模板配置（全部字段显式传入，避免遗漏新字段） */
function tplConfig(text: string, fontSize: number, colorHex: string, direction: string,
  speed: number, effect: string, rainbow: boolean): DanmakuSettings {
  const cfg: DanmakuSettings = new DanmakuSettings();
  cfg.text = text;
  cfg.fontSizeVp = fontSize;
  cfg.colorHex = colorHex;
  cfg.direction = direction;
  cfg.speedVal = speed;
  cfg.effectVal = effect;
  cfg.rainbowOn = rainbow;
  return cfg;
}

/** 组装模板 */
function tpl(name: string, config: DanmakuSettings): DanmakuTemplate {
  const template: DanmakuTemplate = new DanmakuTemplate();
  template.name = name;
  template.config = config;
  return template;
}

/** 内置场景模板（展示顺序即数组顺序） */
export const DANMAKU_TEMPLATES: DanmakuTemplate[] = [
  tpl('应援打call', tplConfig('前方高能 应援中', 64, '#40C4FF', DIR_LEFT, 6, EFFECT_GLOW, false)),
  tpl('生日祝福', tplConfig('生日快乐', 72, '#FF4081', DIR_STATIC, 4, EFFECT_GLOW, true)),
  tpl('告白表白', tplConfig('我喜欢你', 80, '#FF4081', DIR_STATIC, 4, EFFECT_OUTLINE, false)),
  tpl('接机接站', tplConfig('接：小明同学', 72, '#FFFFFF', DIR_STATIC, 4, EFFECT_OUTLINE, false)),
  tpl('为你加油', tplConfig('必胜 加油', 72, '#FFD700', DIR_LEFT, 5, EFFECT_BLINK, false)),
  tpl('跨年倒数', tplConfig('新年快乐 2027', 64, '#FFD700', DIR_LEFT, 7, EFFECT_GLOW, true))
];
