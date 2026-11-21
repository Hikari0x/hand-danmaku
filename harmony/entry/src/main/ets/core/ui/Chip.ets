/**
 * 选项 Chip：文本 + 选中态，用于单选/多选选项组
 */
import { AppTheme } from '../theme/AppTheme';

@ComponentV2
export struct Chip {
  /** 选项文字 */
  @Param label: string = '';
  /** 是否选中 */
  @Param chipOn: boolean = false;
  /** 点击回调 */
  @Event onChipClick: () => void = () => {
  };

  build() {
    Text(this.label)
      .fontSize(14)
      .fontColor(this.chipOn ? AppTheme.textPrimary : AppTheme.textSecondary)
      .backgroundColor(this.chipOn ? AppTheme.primary : AppTheme.inputBg)
      .borderRadius(AppTheme.radiusChip)
      .padding({ left: 14, right: 14, top: 5, bottom: 5 })
      .onClick(() => {
        this.onChipClick();
      })
  }
}
