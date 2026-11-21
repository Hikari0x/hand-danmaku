/**
 * 弹幕库记录模型
 * 保存到弹幕库的一条弹幕配置，存储于 RelationalStore（见 DanmakuLibraryRepository）。
 */
import { DanmakuSettings } from './DanmakuSettings';

export class DanmakuRecord {
  /** 记录 ID（RDB 自增主键） */
  id: number = 0;
  /** 记录名称（默认取弹幕文本） */
  name: string = '';
  /** 弹幕配置 */
  config: DanmakuSettings = new DanmakuSettings();
  /** 是否收藏（收藏项在弹幕库中排序靠前） */
  favorite: boolean = false;
  /** 更新时间戳（ms），列表按其倒序 */
  updatedAt: number = 0;
}
