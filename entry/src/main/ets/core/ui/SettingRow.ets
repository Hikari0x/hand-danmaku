/**
 * 设置行：左侧固定宽度标签 + 右侧内容槽（尾随闭包）
 * 用法：SettingRow({ rowLabel: '字号' }) { Slider(...) }
 */
import { AppTheme } from '../theme/AppTheme';

@Builder
function emptyRowContent(): void {
}

@ComponentV2
export struct SettingRow {
  /** 左侧标签文字 */
  @Param rowLabel: string = '';
  /** 行顶部间距（vp） */
  @Param rowMarginTop: number = 14;
  /** 右侧内容槽 */
  @BuilderParam rowContent: () => void = emptyRowContent;

  build() {
    Row() {
      Text(this.rowLabel)
        .fontSize(14)
        .fontColor(AppTheme.textLabel)
        .width(72)
      this.rowContent()
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .margin({ top: this.rowMarginTop })
  }
}
