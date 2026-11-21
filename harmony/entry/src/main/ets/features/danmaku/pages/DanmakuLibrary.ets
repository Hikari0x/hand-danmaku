/**
 * 弹幕库页面（路由：danmaku_library）
 * 1. 场景模板：内置预设横向滑动卡片，点击即应用并返回编辑页；
 * 2. 我的弹幕：RDB 持久化的保存记录，支持收藏（排序靠前）与删除；
 * 3. 点击任意记录/模板，携带配置 pop 回编辑页（onPop 回调接收）。
 */
import { AppTheme } from '../../../core/theme/AppTheme';
import { DanmakuLibraryRepository } from '../data/DanmakuLibraryRepository';
import { DanmakuRecord } from '../model/DanmakuRecord';
import { DanmakuTemplate, DANMAKU_TEMPLATES } from '../model/DanmakuTemplates';
import {
  DIR_DOWN,
  DIR_LEFT,
  DIR_RIGHT,
  DIR_STATIC,
  DIR_UP,
  EFFECT_BLINK,
  EFFECT_GLOW,
  EFFECT_OUTLINE,
  DanmakuSettings
} from '../model/DanmakuSettings';

@ComponentV2
export struct DanmakuLibrary {
  /** 弹幕库记录（收藏优先，其次按更新时间倒序） */
  @Local records: DanmakuRecord[] = [];

  private navPathStack: NavPathStack = new NavPathStack();
  private repository: DanmakuLibraryRepository = new DanmakuLibraryRepository();

  /** 重新加载库记录 */
  reloadRecords(): void {
    this.records = this.repository.list();
  }

  /** 应用配置：pop 携带配置返回编辑页 */
  applyConfig(cfg: DanmakuSettings): void {
    this.navPathStack.pop(cfg);
  }

  /** 方向文案 */
  static directionLabel(dir: string): string {
    if (dir === DIR_LEFT) {
      return '向左';
    }
    if (dir === DIR_RIGHT) {
      return '向右';
    }
    if (dir === DIR_UP) {
      return '向上';
    }
    if (dir === DIR_DOWN) {
      return '向下';
    }
    return '静止';
  }

  /** 特效文案 */
  static effectLabel(effect: string): string {
    if (effect === EFFECT_GLOW) {
      return '发光';
    }
    if (effect === EFFECT_OUTLINE) {
      return '描边';
    }
    if (effect === EFFECT_BLINK) {
      return '闪烁';
    }
    return '无特效';
  }

  /** 记录摘要：方向 · 特效 · 字号 */
  describeRecord(rec: DanmakuRecord): string {
    return `${DanmakuLibrary.directionLabel(rec.config.direction)} · ` +
      `${DanmakuLibrary.effectLabel(rec.config.effectVal)} · ` +
      `${rec.config.fontSizeVp}fp` + (rec.config.rainbowOn ? ' · 彩虹' : '');
  }

  /** 确认删除弹窗 */
  confirmRemove(rec: DanmakuRecord): void {
    this.getUIContext().showAlertDialog({
      title: '删除弹幕',
      message: `确定删除「${rec.name}」吗？删除后不可恢复。`,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        action: () => {
          this.repository.remove(rec.id);
          this.reloadRecords();
        }
      }
    });
  }

  build() {
    NavDestination() {
      Column() {
        // 顶部标题栏：返回 + 标题
        Row() {
          Text('‹')
            .fontSize(26)
            .fontColor(AppTheme.textPrimary)
            .padding({ left: 4, right: 8 })
            .onClick(() => {
              this.navPathStack.pop();
            })
          Text('弹幕库')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppTheme.textPrimary)
        }
        .width('100%')
        .height(56)
        .alignItems(VerticalAlign.Center)
        .padding({ left: 12, right: 16 })

        Scroll() {
          Column() {
            // ---- 场景模板：横向滑动 ----
            Text('场景模板')
              .fontSize(14)
              .fontColor(AppTheme.textSecondary)
              .width('100%')
              .margin({ left: 16, bottom: 10 })

            Scroll() {
              Row({ space: 10 }) {
                ForEach(DANMAKU_TEMPLATES, (item: DanmakuTemplate) => {
                  Column() {
                    Text(item.config.text)
                      .fontSize(15)
                      .fontWeight(FontWeight.Bold)
                      .fontColor(item.config.rainbowOn ? AppTheme.starActive : item.config.colorHex)
                      .maxLines(1)
                    Text(item.name)
                      .fontSize(11)
                      .fontColor(AppTheme.textHint)
                      .margin({ top: 8 })
                  }
                  .justifyContent(FlexAlign.Center)
                  .width(108)
                  .height(72)
                  .backgroundColor(AppTheme.cardBg)
                  .borderRadius(AppTheme.radiusCard)
                  .onClick(() => {
                    this.applyConfig(item.config);
                  })
                }, (item: DanmakuTemplate, index: number) => `${item.name}_${index}`)
              }
              .padding({ left: 16, right: 16 })
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width('100%')

            // ---- 我的弹幕：保存记录列表 ----
            Text('我的弹幕')
              .fontSize(14)
              .fontColor(AppTheme.textSecondary)
              .width('100%')
              .margin({ left: 16, top: 20, bottom: 10 })

            if (this.records.length === 0) {
              Column() {
                Text('还没有保存的弹幕')
                  .fontSize(14)
                  .fontColor(AppTheme.textHint)
                Text('在编辑页点击「保存到库」，或点击上方模板快速套用')
                  .fontSize(12)
                  .fontColor(AppTheme.textHint)
                  .margin({ top: 6 })
              }
              .width('100%')
              .padding({ top: 40, bottom: 40 })
              .alignItems(HorizontalAlign.Center)
            } else {
              List({ space: 10 }) {
                ForEach(this.records, (rec: DanmakuRecord) => {
                  ListItem() {
                    Row() {
                      Column() {
                        Text(rec.name)
                          .fontSize(16)
                          .fontWeight(FontWeight.Medium)
                          .fontColor(AppTheme.textPrimary)
                          .maxLines(1)
                        Text(this.describeRecord(rec))
                          .fontSize(12)
                          .fontColor(AppTheme.textHint)
                          .margin({ top: 4 })
                      }
                      .layoutWeight(1)
                      .alignItems(HorizontalAlign.Start)

                      // 收藏星标
                      Text(rec.favorite ? '★' : '☆')
                        .fontSize(20)
                        .fontColor(rec.favorite ? AppTheme.starActive : AppTheme.textHint)
                        .padding(8)
                        .onClick(() => {
                          this.repository.setFavorite(rec.id, !rec.favorite);
                          this.reloadRecords();
                        })

                      // 删除
                      Text('删除')
                        .fontSize(13)
                        .fontColor(AppTheme.danger)
                        .padding({ left: 6, right: 6, top: 8, bottom: 8 })
                        .onClick(() => {
                          this.confirmRemove(rec);
                        })
                    }
                    .width('100%')
                    .alignItems(VerticalAlign.Center)
                    .backgroundColor(AppTheme.cardBg)
                    .borderRadius(AppTheme.radiusCard)
                    .padding({ left: 14, right: 10, top: 12, bottom: 12 })
                    .onClick(() => {
                      this.applyConfig(rec.config);
                    })
                  }
                }, (rec: DanmakuRecord) => rec.id.toString())
              }
              .scrollBar(BarState.Off)
              .width('100%')
              .padding({ left: 16, right: 16, bottom: 16 })
            }
          }
          .width('100%')
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.TopStart)
      }
      .width('100%')
      .height('100%')
    }
    .hideTitleBar(true)
    .backgroundColor(AppTheme.pageBg)
    .onReady((ctx: NavDestinationContext) => {
      this.navPathStack = ctx.pathStack;
      const hostCtx = this.getUIContext().getHostContext();
      if (hostCtx === null || hostCtx === undefined) {
        return;
      }
      this.repository.init(hostCtx).then(() => {
        this.reloadRecords();
      });
    })
  }
}

/**
 * 路由表构建函数：对应 router_map.json 中 danmaku_library 路由
 */
@Builder
export function danmakuLibraryBuilder(): void {
  DanmakuLibrary()
}
