/**
 * 弹幕滚动组件
 * Marquee 不支持 textShadow 阴影，故使用 Text + translate + 定时器实现自定义滚动。
 * 滚动为无缝循环带：内层 Row 渲染多个相同文本副本（Row space = 副本间距），
 * 副本节距 = 文字宽 + 间距 = 循环节宽，整条带 translate 偏移并在 [-循环节宽, 0) 内
 * 取模环绕，副本依次接替，首尾相接永无空窗。
 * 文字宽度由 MeasureUtils.measureText 测量整句单行宽度（返回 px，需 px2vp 换算）并显式设置到每个副本，
 * 避免大字号下 Text 受容器宽度约束与 maxLines(1) 截断、只显示首字；容器尺寸由 onAreaChange 测量，
 * 其 Area 单位为 vp，直接使用，无需 px2vp 换算。
 * 支持字号/字重/字体样式/颜色/速度/方向（左/右/静止）/彩虹色/特效（发光/描边/闪烁）实时生效。
 */
import {
  DIR_LEFT,
  DIR_RIGHT,
  DIR_STATIC,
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
/** 循环副本数下限 */
const MIN_COPIES: number = 2;
/** 副本最小间距（vp），实际取 max(该值, 字号) */
const MIN_SPACING: number = 24;
/** 文本测量安全余量比例，覆盖字族/字重测量误差 */
const TEXT_WIDTH_SLACK_RATIO: number = 0.05;
/** 文本测量最小安全余量（vp） */
const TEXT_WIDTH_SLACK_MIN: number = 8;
/** 静止模式左右留白（vp） */
const STATIC_PADDING: number = 8;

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
  /** 滚动方向（左/右/静止） */
  @Param dmDirection: string = DIR_LEFT;
  /** 彩虹色开关 */
  @Param dmRainbow: boolean = false;
  /** 显示特效（无/发光/描边/闪烁） */
  @Param dmEffect: string = EFFECT_GLOW;
  /** 横屏满屏：按容器高度自动放大字号，仅在播放页传入 */
  @Param dmAutoFit: boolean = false;
  /** 镜像显示：文字左右翻转 */
  @Param dmMirror: boolean = false;

  /** 实际渲染字号（fp）：横屏满屏开启时按容器高度放大 */
  @Local effectiveFontSizeVp: number = 48;

  /** 循环带当前偏移（vp），向左滚动落在 [-loopWidthVp, 0)，向右滚动落在 (-loopWidthVp, 0] */
  @Local scrollOffsetX: number = 0;
  /** 完整单行文本宽度（vp），由文本测量得出并显式设置到副本，防止被容器宽度截断 */
  @Local textWidthVp: number = 0;
  /** 循环节宽（vp）= 文字宽 + 副本间距 */
  @Local loopWidthVp: number = 0;
  /** 内层 Row 副本间距（vp） */
  @Local bandSpacingVp: number = MIN_SPACING;
  /** 循环副本索引（数量按屏幕宽度覆盖需要动态计算） */
  @Local loopCopies: number[] = [0, 1];
  /** 彩虹色当前色相（0-360） */
  @Local rainbowHue: number = 0;
  /** 闪烁特效当前透明度 */
  @Local blinkAlpha: number = 1;

  private timerId: number = -1;
  private containerWidthVp: number = 0;
  private containerHeightVp: number = 0;
  private tickCount: number = 0;

  /** 方向切换时重算字号、文本宽度与循环带 */
  @Monitor('dmDirection')
  onDirectionChange(): void {
    this.recalculateLayout();
  }

  /** 文本/字号/字重/字体样式变化时重算文本宽度与循环带 */
  @Monitor('dmText', 'dmFontSize', 'dmFontWeight', 'dmFontStyle')
  onTextStyleChange(): void {
    this.recalculateLayout();
  }

  /** 满屏开关变化时重算字号、文本宽度与循环带 */
  @Monitor('dmAutoFit')
  onAutoFitChange(): void {
    this.recalculateLayout();
  }

  /**
   * 测量指定字号下完整单行文本宽度（px）。
   * 额外取等宽字族结果兜底，覆盖窄体/等宽等字族测量偏差。
   */
  private measureTextPx(size: number, fontFamily: string): number {
    return this.getUIContext().getMeasureUtils().measureText({
      textContent: this.dmText,
      fontSize: size,
      fontWeight: this.dmFontWeight,
      fontStyle: this.textFontStyle(),
      fontFamily: fontFamily
    });
  }

  /**
   * 测量指定字号下完整单行文本宽度（vp）。
   * withSlack 为 true 时附带安全余量，防止副本 Text 因测量误差裁掉末字。
   * 注意：MeasureUtils.measureText 返回 px，此处换算为 vp；容器 onAreaChange 的 Area 本就是 vp，不要换算。
   */
  private measureTextWidthVp(size: number, withSlack: boolean): number {
    if (this.dmText.length === 0) {
      return 0;
    }
    let widthPx: number = 0;
    try {
      widthPx = Math.max(this.measureTextPx(size, this.textFontFamily()),
        this.measureTextPx(size, 'monospace'));
    } catch (err) {
      // 测量异常时按每字一个字号估算（中文近似上界），保证不截断
      widthPx = this.getUIContext().vp2px(this.dmText.length * size);
    }
    let widthVp: number = this.getUIContext().px2vp(widthPx);
    if (withSlack) {
      widthVp += Math.max(TEXT_WIDTH_SLACK_MIN, size * TEXT_WIDTH_SLACK_RATIO);
    }
    return Math.ceil(widthVp);
  }

  /**
   * 横屏满屏：让字高接近屏幕高度的固定比例（静止 60%、滚动 50%），
   * 用户设定字号作为下限，只放大不缩小，避免精心调好的小字被改小。
   * 静止模式无法靠滚动展示全文，文本宽于容器时按测量宽度等比缩小字号，保证全文可见。
   */
  private updateEffectiveFontSize(): void {
    let size: number = this.dmFontSize;
    if (this.dmAutoFit && this.containerHeightVp > 0) {
      const ratio: number = this.dmDirection === DIR_STATIC ? 0.6 : 0.5;
      const fitSize: number = Math.floor(this.containerHeightVp * ratio);
      size = Math.max(size, Math.min(300, Math.max(16, fitSize)));
    }
    if (this.dmDirection === DIR_STATIC && this.containerWidthVp > 0) {
      const available: number = Math.max(16, this.containerWidthVp - STATIC_PADDING * 2);
      const measured: number = this.measureTextWidthVp(size, true);
      if (measured > available) {
        size = Math.floor(size * available / measured);
        // 字号取整与字距误差可能残留，再收敛一次
        const retry: number = this.measureTextWidthVp(Math.max(16, size), true);
        if (retry > available) {
          size = Math.floor(size * available / retry);
        }
      }
    }
    this.effectiveFontSizeVp = Math.max(16, Math.min(300, size));
  }

  /** 统一重算实际字号、整句文本宽度与循环带 */
  private recalculateLayout(): void {
    this.updateEffectiveFontSize();
    this.textWidthVp = this.measureTextWidthVp(this.effectiveFontSizeVp, true);
    this.initLoop();
  }

  aboutToAppear(): void {
    this.recalculateLayout();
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
      if (this.dmDirection === DIR_STATIC || this.loopWidthVp <= 0) {
        return;
      }
      const step: number = this.dmSpeed * SPEED_FACTOR;
      if (this.dmDirection === DIR_LEFT) {
        // 向左滚动：偏移负向移动，越过一个循环节后回绕，副本依次接替形成无缝循环
        this.scrollOffsetX -= step;
        if (this.scrollOffsetX <= -this.loopWidthVp) {
          this.scrollOffsetX += this.loopWidthVp;
        }
      } else {
        // 向右滚动：偏移正向移动，到达 0 后回绕到循环节首
        this.scrollOffsetX += step;
        if (this.scrollOffsetX >= 0) {
          this.scrollOffsetX -= this.loopWidthVp;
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

  /**
   * 初始化/重建循环带：文字与容器测量完成后调用。
   * 副本数按"覆盖屏幕 + 两端各留余量"计算；初始偏移按方向取循环节两端，
   * 保证文字从屏幕边缘完整进入、环绕时无跳变。
   */
  initLoop(): void {
    if (this.textWidthVp <= 0 || this.containerWidthVp <= 0) {
      return;
    }
    const spacing: number = Math.max(MIN_SPACING, this.effectiveFontSizeVp);
    const loopWidth: number = this.textWidthVp + spacing;
    const need: number = Math.max(MIN_COPIES,
      Math.ceil((this.containerWidthVp + loopWidth) / loopWidth) + 1);
    if (need !== this.loopCopies.length) {
      const indexes: number[] = [];
      for (let i: number = 0; i < need; i++) {
        indexes.push(i);
      }
      this.loopCopies = indexes;
    }
    this.bandSpacingVp = spacing;
    this.loopWidthVp = loopWidth;
    // 向左从 0 起步（副本 0 完整可见）；向右从 -循环节宽起步（副本 1 从左缘进入）
    this.scrollOffsetX = this.dmDirection === DIR_RIGHT ? -loopWidth : 0;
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

  /** 文字排布：静止居中，滚动从起点开始 */
  contentAlign(): FlexAlign {
    return this.dmDirection === DIR_STATIC ? FlexAlign.Center : FlexAlign.Start;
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
      if (this.dmDirection === DIR_STATIC) {
        Text(this.dmText)
          .fontSize(this.effectiveFontSizeVp)
          .fontColor(this.currentColor())
          .fontWeight(this.dmFontWeight)
          .fontStyle(this.textFontStyle())
          .fontFamily(this.textFontFamily())
          .maxLines(1)
          .opacity(this.blinkAlpha)
          .textShadow(this.buildTextShadow())
      } else {
        // 内层循环带：Row space = 副本间距，副本节距恰为循环节宽，
        // 整条带 translate 平移 + 取模环绕即无缝滚动
        Row({ space: this.bandSpacingVp }) {
          ForEach(this.loopCopies, (idx: number) => {
            Text(this.dmText)
              .fontSize(this.effectiveFontSizeVp)
              .fontColor(this.currentColor())
              .fontWeight(this.dmFontWeight)
              .fontStyle(this.textFontStyle())
              .fontFamily(this.textFontFamily())
              // 显式设置整句宽度且不收缩，避免受容器宽度约束和 maxLines(1) 截断成单字
              .width(this.textWidthVp)
              .flexShrink(0)
              .maxLines(1)
              .opacity(this.blinkAlpha)
              .textShadow(this.buildTextShadow())
          }, (idx: number) => idx.toString())
        }
        .translate({ x: this.scrollOffsetX })
      }
    }
    .width('100%')
    .height('100%')
    .justifyContent(this.contentAlign())
    .alignItems(VerticalAlign.Center)
    .clip(true)
    .scale({ x: this.dmMirror ? -1 : 1, y: 1 })
    .onAreaChange((oldArea: Area, newArea: Area) => {
      // Area 单位为 vp，直接测量容器尺寸，变化时重算字号/文本宽度/循环带（如横竖屏切换）
      const widthVp: number = Number(newArea.width);
      const heightVp: number = Number(newArea.height);
      let changed: boolean = false;
      if (heightVp > 0 && heightVp !== this.containerHeightVp) {
        this.containerHeightVp = heightVp;
        changed = true;
      }
      if (widthVp > 0 && widthVp !== this.containerWidthVp) {
        this.containerWidthVp = widthVp;
        changed = true;
      }
      if (changed) {
        this.recalculateLayout();
      }
    })
  }
}
