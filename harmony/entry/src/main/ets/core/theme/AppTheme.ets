/**
 * 主题 Token
 * 颜色统一引用 resources color.json（base/dark 双目录），业务代码禁止硬编码色值。
 * 新增颜色：先在 color.json（base + dark）登记，再在此处补一个 token。
 */
export class AppTheme {
  /** 页面背景 */
  static readonly pageBg: ResourceColor = $r('app.color.bg_page');
  /** 卡片背景 */
  static readonly cardBg: ResourceColor = $r('app.color.bg_card');
  /** 输入框 / 未选中 Chip 背景 */
  static readonly inputBg: ResourceColor = $r('app.color.bg_input');
  /** 弹幕预览 / 播放页背景 */
  static readonly previewBg: ResourceColor = $r('app.color.bg_preview');
  /** 主题色 */
  static readonly primary: ResourceColor = $r('app.color.primary');

  /** 主文字 */
  static readonly textPrimary: ResourceColor = $r('app.color.text_primary');
  /** 次要文字 */
  static readonly textSecondary: ResourceColor = $r('app.color.text_secondary');
  /** 分组标签文字 */
  static readonly textLabel: ResourceColor = $r('app.color.text_label');
  /** 占位符文字 */
  static readonly textPlaceholder: ResourceColor = $r('app.color.text_placeholder');
  /** 弱提示文字 */
  static readonly textHint: ResourceColor = $r('app.color.text_hint');

  /** 默认描边 */
  static readonly borderDefault: ResourceColor = $r('app.color.border_default');
  /** 滑轨未激活颜色 */
  static readonly trackInactive: ResourceColor = $r('app.color.track_inactive');
  /** 危险操作（删除）文字 */
  static readonly danger: ResourceColor = $r('app.color.danger');
  /** 收藏星标激活色 */
  static readonly starActive: ResourceColor = $r('app.color.star_active');

  /** 卡片圆角（vp） */
  static readonly radiusCard: number = 12;
  /** Chip / 色块圆角（vp） */
  static readonly radiusChip: number = 13;
  /** 主按钮圆角（vp） */
  static readonly radiusButton: number = 25;
}
