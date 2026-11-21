/**
 * 弹幕滚动组件
 * Marquee 不支持 textShadow 阴影，故使用 Text + translate + 定时器实现自定义滚动，
 * 支持字号/字重/颜色/速度/方向/彩虹色/发光效果全部设置实时生效。
 */
import { DIR_LEFT, DIR_RIGHT, DIR_STATIC } from '../model/DanmakuSettings';

const TICK_MS: number = 16;
const SPEED_FACTOR: number = 0.5;
const RAINBOW_STEP: number = 3;

@ComponentV2
export struct DanmakuView {
  /** 弹幕文本 */
  @Param dmText: string = '';
  /** 字号（fp） */
  @Param dmFontSize: number = 48;
  /** 字体粗细（100-900） */
  @Param dmFontWeight: number = 700;
  /** 文字颜色（十六进制） */
  @Param dmColor: string = '#FFFFFF';
  /** 滚动速度档位（1-10） */
  @Param dmSpeed: number = 4;
  /** 滚动方向 */
  @Param dmDirection: string = DIR_LEFT;
  /** 彩虹色开关 */
  @Param dmRainbow: boolean = false;
  /** 发光效果开关 */
  @Param dmGlow: boolean = true;

  /** 当前水平偏移（vp），初始大数等待布局测量完成后初始化 */
  @Local scrollOffsetX: number = 100000;
  /** 彩虹色当前色相（0-360） */
  @Local rainbowHue: number = 0;

  private timerId: number = -1;
  private scrollStarted: boolean = false;
  private containerWidthVp: number = 0;
  private textWidthVp: number = 0;

  aboutToAppear(): void {
    this.timerId = setInterval(() => {
      // 彩虹模式：色相持续轮换
      if (this.dmRainbow) {
        this.rainbowHue = (this.rainbowHue + RAINBOW_STEP) % 360;
      }
      if (this.dmDirection === DIR_STATIC) {
        return;
      }
      // 布局测量完成后再开始滚动
      if (!this.scrollStarted) {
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
      } else {
        this.scrollOffsetX += step;
        // 完全滚出右侧后重置到容器左侧，无限循环
        if (this.scrollOffsetX >= this.containerWidthVp) {
          this.scrollOffsetX = -this.textWidthVp;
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

  /** 当前文字颜色：彩虹模式按色相轮换，否则使用选定颜色 */
  currentColor(): string {
    return this.dmRainbow ? DanmakuView.hsvToHex(this.rainbowHue) : this.dmColor;
  }

  /** 发光阴影颜色：关闭发光时使用全透明色 */
  shadowColor(): string {
    return this.dmGlow ? this.currentColor() : '#00000000';
  }

  /** 文字水平位移：静止方向不位移 */
  translateX(): number {
    return this.dmDirection === DIR_STATIC ? 0 : this.scrollOffsetX;
  }

  /** 文字水平排布：静止方向居中，滚动方向从起点开始 */
  contentAlign(): FlexAlign {
    return this.dmDirection === DIR_STATIC ? FlexAlign.Center : FlexAlign.Start;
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
        .maxLines(1)
        .textShadow({
          radius: 12,
          color: this.shadowColor(),
          offsetX: 0,
          offsetY: 0
        })
        .translate({ x: this.translateX() })
        .onAreaChange((oldArea: Area, newArea: Area) => {
          // 测量文字实际宽度（px 转 vp）
          this.textWidthVp = this.getUIContext().px2vp(Number(newArea.width));
        })
    }
    .width('100%')
    .height('100%')
    .justifyContent(this.contentAlign())
    .alignItems(VerticalAlign.Center)
    .clip(true)
    .onAreaChange((oldArea: Area, newArea: Area) => {
      // 测量容器宽度（px 转 vp）
      this.containerWidthVp = this.getUIContext().px2vp(Number(newArea.width));
    })
  }
}
