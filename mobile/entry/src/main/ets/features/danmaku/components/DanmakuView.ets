/**
 * 弹幕滚动组件
 * Marquee 不支持 textShadow 阴影，故使用 Text + translate + 定时器实现自定义滚动，
 * 支持横向（左/右）与纵向（上/下）滚动、静止居中，
 * 以及字号/字重/字体样式/颜色/速度/彩虹色/特效（发光/描边/闪烁）全部设置实时生效。
 */
import {
  DIR_DOWN,
  DIR_LEFT,
  DIR_RIGHT,
  DIR_STATIC,
  DIR_UP,
  EFFECT_BLINK,
  EFFECT_GLOW,
  EFFECT_OUTLINE,
  FONT_STYLE_CONDENSED,
  FONT_STYLE_ITALIC,
  FONT_STYLE_MONO
} from '../model/DanmakuSettings';

const TICK_MS: number = 16;
const SPEED_FACTOR: number = 0.5;
const RAINBOW_STEP: number = 3;
/** 闪烁半周期（tick 数），24 tick ≈ 384ms */
const BLINK_HALF_PERIOD: number = 24;
/** 描边偏移量（vp） */
const OUTLINE_OFFSET: number = 2;
/** 描边颜色（纯黑） */
const OUTLINE_COLOR: string = '#FF000000';
/** 无特效时的全透明阴影色 */
const SHADOW_NONE: string = '#00000000';

@ComponentV2
export struct DanmakuView {
  /** 弹幕文本 */
  @Param dmText: string = '';
  /** 字号（fp） */
  @Param dmFontSize: number = 48;
  /** 字体粗细（100-900） */
  @Param dmFontWeight: number = 700;
  /** 字体样式（常规/斜体/窄体/等宽） */
  @Param dmFontStyle: string = 'normal';
  /** 文字颜色（十六进制） */
  @Param dmColor: string = '#FFFFFF';
  /** 滚动速度档位（1-10） */
  @Param dmSpeed: number = 4;
  /** 滚动方向（左/右/上/下/静止） */
  @Param dmDirection: string = DIR_LEFT;
  /** 彩虹色开关 */
  @Param dmRainbow: boolean = false;
  /** 显示特效（无/发光/描边/闪烁） */
  @Param dmEffect: string = EFFECT_GLOW;

  /** 当前水平偏移（vp），初始大数等待布局测量完成后初始化 */
  @Local scrollOffsetX: number = 100000;
  /** 当前垂直偏移（vp），初始大数等待布局测量完成后初始化 */
  @Local scrollOffsetY: number = 100000;
  /** 彩虹色当前色相（0-360） */
  @Local rainbowHue: number = 0;
  /** 闪烁特效当前透明度 */
  @Local blinkAlpha: number = 1;

  private timerId: number = -1;
  private scrollStarted: boolean = false;
  private containerWidthVp: number = 0;
  private containerHeightVp: number = 0;
  private textWidthVp: number = 0;
  private textHeightVp: number = 0;
  private tickCount: number = 0;

  /** 方向切换时重置滚动，等待按新方向重新初始化偏移 */
  @Monitor('dmDirection')
  onDirectionChange(): void {
    this.scrollStarted = false;
  }

  aboutToAppear(): void {
    this.timerId = setInterval(() => {
      this.tickCount++;
      // 彩虹模式：色相持续轮换
      if (this.dmRainbow) {
        this.rainbowHue = (this.rainbowHue + RAINBOW_STEP) % 360;
      }
      // 闪烁特效：半周期切换透明度
      if (this.dmEffect === EFFECT_BLINK) {
        const phase: number = Math.floor(this.tickCount / BLINK_HALF_PERIOD) % 2;
        this.blinkAlpha = phase === 0 ? 1 : 0.15;
      } else {
        this.blinkAlpha = 1;
      }
      if (this.dmDirection === DIR_STATIC) {
        return;
      }
      // 布局测量完成后再开始滚动
      if (!this.scrollStarted) {
        if (this.isVertical()) {
          if (this.containerHeightVp <= 0 || this.textHeightVp <= 0) {
            return;
          }
          this.scrollStarted = true;
          this.scrollOffsetY = this.dmDirection === DIR_DOWN ? -this.textHeightVp : this.containerHeightVp;
          return;
        }
        if (this.containerWidthVp <= 0 || this.textWidthVp <= 0) {
          return;
        }
        this.scrollStarted = true;
        this.scrollOffsetX = this.dmDirection === DIR_RIGHT ? -this.textWidthVp : this.containerWidthVp;
        return;
      }
      const step: number = this.dmSpeed * SPEED_FACTOR;
      if (this.dmDirection === DIR_LEFT) {
        this.scrollOffsetX -= step;
        // 完全滚出左侧后重置到容器右侧，无限循环
        if (this.scrollOffsetX <= -this.textWidthVp) {
          this.scrollOffsetX = this.containerWidthVp;
        }
      } else if (this.dmDirection === DIR_RIGHT) {
        this.scrollOffsetX += step;
        // 完全滚出右侧后重置到容器左侧，无限循环
        if (this.scrollOffsetX >= this.containerWidthVp) {
          this.scrollOffsetX = -this.textWidthVp;
        }
      } else if (this.dmDirection === DIR_UP) {
        this.scrollOffsetY -= step;
        // 完全滚出顶部后重置到容器底部，无限循环
        if (this.scrollOffsetY <= -this.textHeightVp) {
          this.scrollOffsetY = this.containerHeightVp;
        }
      } else if (this.dmDirection === DIR_DOWN) {
        this.scrollOffsetY += step;
        // 完全滚出底部后重置到容器顶部，无限循环
        if (this.scrollOffsetY >= this.containerHeightVp) {
          this.scrollOffsetY = -this.textHeightVp;
        }
      }
    }, TICK_MS);
  }

  aboutToDisappear(): void {
    if (this.timerId !== -1) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
  }

  /** 是否纵向滚动（上/下） */
  isVertical(): boolean {
    return this.dmDirection === DIR_UP || this.dmDirection === DIR_DOWN;
  }

  /** 当前文字颜色：彩虹模式按色相轮换，否则使用选定颜色 */
  currentColor(): string {
    return this.dmRainbow ? DanmakuView.hsvToHex(this.rainbowHue) : this.dmColor;
  }

  /** 发光阴影颜色：关闭发光时使用全透明色 */
  glowShadowColor(): string {
    return this.dmEffect === EFFECT_GLOW ? this.currentColor() : SHADOW_NONE;
  }

  /** 文字阴影：描边用多向黑影环绕，发光用单发光，其余透明 */
  buildTextShadow(): ShadowOptions[] | ShadowOptions {
    if (this.dmEffect === EFFECT_OUTLINE) {
      return DanmakuView.outlineShadows();
    }
    return {
      radius: 12,
      color: this.glowShadowColor(),
      offsetX: 0,
      offsetY: 0
    };
  }

  /** 字体倾斜：斜体样式生效，其余正体 */
  textFontStyle(): FontStyle {
    return this.dmFontStyle === FONT_STYLE_ITALIC ? FontStyle.Italic : FontStyle.Normal;
  }

  /** 字体族：窄体用系统 Condensed 字族，等宽用 monospace，其余默认 */
  textFontFamily(): string {
    if (this.dmFontStyle === FONT_STYLE_CONDENSED) {
      return 'HarmonyOS Sans Condensed';
    }
    if (this.dmFontStyle === FONT_STYLE_MONO) {
      return 'monospace';
    }
    return 'HarmonyOS Sans';
  }

  /** 文字水平位移：静止与纵向滚动时不位移 */
  translateX(): number {
    return this.dmDirection === DIR_STATIC || this.isVertical() ? 0 : this.scrollOffsetX;
  }

  /** 文字垂直位移：横向滚动与静止时不位移 */
  translateY(): number {
    return this.isVertical() ? this.scrollOffsetY : 0;
  }

  /** 文字排布：静止与纵向滚动时水平居中，横向滚动从起点开始 */
  contentAlign(): FlexAlign {
    return this.dmDirection === DIR_STATIC || this.isVertical() ? FlexAlign.Center : FlexAlign.Start;
  }

  /** 描边阴影组：四正四斜共 8 向硬阴影环绕文字形成描边 */
  static outlineShadows(): ShadowOptions[] {
    const diag: number = OUTLINE_OFFSET * 0.7;
    return [
      { radius: 0, color: OUTLINE_COLOR, offsetX: OUTLINE_OFFSET, offsetY: 0 },
      { radius: 0, color: OUTLINE_COLOR, offsetX: -OUTLINE_OFFSET, offsetY: 0 },
      { radius: 0, color: OUTLINE_COLOR, offsetX: 0, offsetY: OUTLINE_OFFSET },
      { radius: 0, color: OUTLINE_COLOR, offsetX: 0, offsetY: -OUTLINE_OFFSET },
      { radius: 0, color: OUTLINE_COLOR, offsetX: diag, offsetY: diag },
      { radius: 0, color: OUTLINE_COLOR, offsetX: -diag, offsetY: diag },
      { radius: 0, color: OUTLINE_COLOR, offsetX: diag, offsetY: -diag },
      { radius: 0, color: OUTLINE_COLOR, offsetX: -diag, offsetY: -diag }
    ];
  }

  /** HSV(hue, 1, 1) 转十六进制颜色 */
  static hsvToHex(hue: number): string {
    const hp: number = ((hue % 360) + 360) % 360 / 60;
    const x: number = 1 - Math.abs(hp % 2 - 1);
    let r: number = 0;
    let g: number = 0;
    let b: number = 0;
    if (hp < 1) {
      r = 1;
      g = x;
    } else if (hp < 2) {
      r = x;
      g = 1;
    } else if (hp < 3) {
      g = 1;
      b = x;
    } else if (hp < 4) {
      g = x;
      b = 1;
    } else if (hp < 5) {
      r = x;
      b = 1;
    } else {
      r = 1;
      b = x;
    }
    return '#' + DanmakuView.toHexByte(r * 255) + DanmakuView.toHexByte(g * 255) + DanmakuView.toHexByte(b * 255);
  }

  /** 0-255 数值转两位十六进制字节 */
  static toHexByte(n: number): string {
    const hex: string = Math.round(n).toString(16).toUpperCase();
    return hex.length === 1 ? '0' + hex : hex;
  }

  build() {
    Row() {
      Text(this.dmText)
        .fontSize(this.dmFontSize)
        .fontColor(this.currentColor())
        .fontWeight(this.dmFontWeight)
        .fontStyle(this.textFontStyle())
        .fontFamily(this.textFontFamily())
        .maxLines(1)
        .opacity(this.blinkAlpha)
        .textShadow(this.buildTextShadow())
        .translate({ x: this.translateX(), y: this.translateY() })
        .onAreaChange((oldArea: Area, newArea: Area) => {
          // 测量文字实际宽高（px 转 vp）
          this.textWidthVp = this.getUIContext().px2vp(Number(newArea.width));
          this.textHeightVp = this.getUIContext().px2vp(Number(newArea.height));
        })
    }
    .width('100%')
    .height('100%')
    .justifyContent(this.contentAlign())
    .alignItems(VerticalAlign.Center)
    .clip(true)
    .onAreaChange((oldArea: Area, newArea: Area) => {
      // 测量容器宽高（px 转 vp）
      this.containerWidthVp = this.getUIContext().px2vp(Number(newArea.width));
      this.containerHeightVp = this.getUIContext().px2vp(Number(newArea.height));
    })
  }
}
