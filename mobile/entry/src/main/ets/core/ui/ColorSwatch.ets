/**
 * 圆形色块：预设颜色选择，支持纯色与彩虹渐变两种填充
 */
import { AppTheme } from '../theme/AppTheme';

const SWATCH_SIZE: number = 26;

@ComponentV2
export struct ColorSwatch {
  /** 纯色填充色（十六进制），swatchRainbow 为 true 时不生效 */
  @Param swatchColor: string = '#FFFFFF';
  /** 是否选中（选中时描边高亮） */
  @Param swatchSelected: boolean = false;
  /** 是否使用彩虹渐变填充 */
  @Param swatchRainbow: boolean = false;
  /** 点击回调 */
  @Event onSwatchClick: () => void = () => {
  };

  build() {
    Stack() {
      if (this.swatchRainbow) {
        Text('')
          .width(SWATCH_SIZE)
          .height(SWATCH_SIZE)
          .borderRadius(AppTheme.radiusChip)
          .linearGradient({
            angle: 90,
            colors: [['#FF5252', 0], ['#FFD700', 0.35], ['#66BB6A', 0.65], ['#40C4FF', 1]]
          })
      } else {
        Text('')
          .width(SWATCH_SIZE)
          .height(SWATCH_SIZE)
          .borderRadius(AppTheme.radiusChip)
          .backgroundColor(this.swatchColor)
      }
    }
    .width(SWATCH_SIZE)
    .height(SWATCH_SIZE)
    .borderRadius(AppTheme.radiusChip)
    .border({
      width: 2,
      color: this.swatchSelected ? AppTheme.textPrimary : AppTheme.borderDefault
    })
    .onClick(() => {
      this.onSwatchClick();
    })
  }
}
