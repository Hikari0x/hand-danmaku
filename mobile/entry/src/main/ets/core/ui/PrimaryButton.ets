/**
 * 主操作按钮：主题色实底、胶囊圆角
 */
import { AppTheme } from '../theme/AppTheme';

@ComponentV2
export struct PrimaryButton {
  /** 按钮文字 */
  @Param buttonLabel: string = '';
  /** 点击回调 */
  @Event onButtonClick: () => void = () => {
  };

  build() {
    Button(this.buttonLabel)
      .width('92%')
      .height(50)
      .fontSize(18)
      .fontWeight(FontWeight.Bold)
      .fontColor(AppTheme.textPrimary)
      .backgroundColor(AppTheme.primary)
      .borderRadius(AppTheme.radiusButton)
      .onClick(() => {
        this.onButtonClick();
      })
  }
}
