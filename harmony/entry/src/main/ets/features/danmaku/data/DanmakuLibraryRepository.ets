/**
 * 弹幕库仓库
 * 封装关系型数据库（RelationalStore）的读写，页面不直接接触存储 API。
 * 库表带版本号（store.version），后续表结构升级在此做增量迁移。
 */
import { relationalStore } from '@kit.ArkData';
import { BusinessError } from '@kit.BasicServicesKit';
import { Logger } from '../../../core/log/Logger';
import { DanmakuRecord } from '../model/DanmakuRecord';
import {
  DanmakuSettings,
  DIR_LEFT,
  DIR_RIGHT,
  DIR_STATIC,
  EFFECT_BLINK,
  EFFECT_GLOW,
  EFFECT_NONE,
  EFFECT_OUTLINE,
  FONT_STYLE_CONDENSED,
  FONT_STYLE_ITALIC,
  FONT_STYLE_MONO,
  FONT_STYLE_NORMAL
} from '../model/DanmakuSettings';

const LOG_TAG: string = 'DanmakuLibraryRepository';

/** 弹幕配置 JSON 的原始结构（反序列化中转，逐字段校验后拷入模型） */
interface SettingsRaw {
  text?: string;
  fontSizeVp?: number;
  fontWeightNum?: number;
  fontStyleVal?: string;
  speedVal?: number;
  direction?: string;
  colorHex?: string;
  rainbowOn?: boolean;
  effectVal?: string;
  landscapeOn?: boolean;
  autoFitOn?: boolean;
  mirrorOn?: boolean;
}

/** 弹幕方向合法值集合（反序列化白名单，防脏数据；旧数据 up/down 回退默认） */
const VALID_DIRECTIONS: string[] = [DIR_LEFT, DIR_RIGHT, DIR_STATIC];
/** 字体样式合法值集合 */
const VALID_FONT_STYLES: string[] =
  [FONT_STYLE_NORMAL, FONT_STYLE_ITALIC, FONT_STYLE_CONDENSED, FONT_STYLE_MONO];
/** 特效合法值集合 */
const VALID_EFFECTS: string[] = [EFFECT_NONE, EFFECT_GLOW, EFFECT_OUTLINE, EFFECT_BLINK];

export class DanmakuLibraryRepository {
  private static readonly DB_NAME: string = 'danmaku_library.db';
  /** 当前库表结构版本（升级表结构时递增并在 init 中补增量 DDL） */
  private static readonly DB_VERSION: number = 1;
  private static readonly SQL_CREATE: string =
    'CREATE TABLE IF NOT EXISTS library (' +
    'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
    'name TEXT NOT NULL, ' +
    'config TEXT NOT NULL, ' +
    'favorite INTEGER NOT NULL DEFAULT 0, ' +
    'updated_at INTEGER NOT NULL)';
  private static readonly SQL_LIST: string =
    'SELECT id, name, config, favorite, updated_at FROM library ' +
    'ORDER BY favorite DESC, updated_at DESC';

  private store: relationalStore.RdbStore | null = null;

  /** 初始化关系型数据库（异步），页面 onReady 中调用一次 */
  async init(context: Context): Promise<void> {
    try {
      const config: relationalStore.StoreConfig = {
        name: DanmakuLibraryRepository.DB_NAME,
        securityLevel: relationalStore.SecurityLevel.S1
      };
      this.store = await relationalStore.getRdbStore(context, config);
      // 版本化迁移：0 为首次建库，执行建表；后续升级在此按 version 递增补 DDL
      if (this.store.version === 0) {
        this.store.executeSync(DanmakuLibraryRepository.SQL_CREATE);
        this.store.version = DanmakuLibraryRepository.DB_VERSION;
      }
    } catch (err) {
      this.store = null;
      const e = err as BusinessError;
      Logger.warn(LOG_TAG, `init rdb store failed: ${e.message}`);
    }
  }

  /** 存储是否就绪 */
  isReady(): boolean {
    return this.store !== null;
  }

  /** 查询弹幕库全部记录：收藏优先，其次按更新时间倒序 */
  list(): DanmakuRecord[] {
    const records: DanmakuRecord[] = [];
    if (this.store === null) {
      return records;
    }
    let resultSet: relationalStore.ResultSet | null = null;
    try {
      resultSet = this.store.querySqlSync(DanmakuLibraryRepository.SQL_LIST);
      while (resultSet.goToNextRow()) {
        const record: DanmakuRecord = new DanmakuRecord();
        record.id = resultSet.getLong(resultSet.getColumnIndex('id'));
        record.name = resultSet.getString(resultSet.getColumnIndex('name'));
        record.config = DanmakuLibraryRepository.parseConfig(resultSet.getString(resultSet.getColumnIndex('config')));
        record.favorite = resultSet.getLong(resultSet.getColumnIndex('favorite')) === 1;
        record.updatedAt = resultSet.getLong(resultSet.getColumnIndex('updated_at'));
        records.push(record);
      }
    } catch (err) {
      const e = err as BusinessError;
      Logger.warn(LOG_TAG, `list records failed: ${e.message}`);
    } finally {
      if (resultSet !== null) {
        resultSet.close();
      }
    }
    return records;
  }

  /** 新增一条弹幕记录，成功返回 true */
  add(name: string, cfg: DanmakuSettings): boolean {
    if (this.store === null || name === '') {
      return false;
    }
    try {
      this.store.executeSync(
        'INSERT INTO library (name, config, favorite, updated_at) VALUES (?, ?, ?, ?)',
        [name, JSON.stringify(cfg), 0, Date.now()]
      );
      return true;
    } catch (err) {
      const e = err as BusinessError;
      Logger.warn(LOG_TAG, `add record failed: ${e.message}`);
      return false;
    }
  }

  /** 删除指定记录，成功返回 true */
  remove(id: number): boolean {
    if (this.store === null) {
      return false;
    }
    try {
      this.store.executeSync('DELETE FROM library WHERE id = ?', [id]);
      return true;
    } catch (err) {
      const e = err as BusinessError;
      Logger.warn(LOG_TAG, `remove record failed: ${e.message}`);
      return false;
    }
  }

  /** 切换指定记录的收藏状态，成功返回 true */
  setFavorite(id: number, favorite: boolean): boolean {
    if (this.store === null) {
      return false;
    }
    try {
      this.store.executeSync(
        'UPDATE library SET favorite = ? WHERE id = ?',
        [favorite ? 1 : 0, id]
      );
      return true;
    } catch (err) {
      const e = err as BusinessError;
      Logger.warn(LOG_TAG, `set favorite failed: ${e.message}`);
      return false;
    }
  }

  /** 解析配置 JSON：脏数据 / 非法值逐字段回退默认，保证返回可用配置 */
  private static parseConfig(json: string): DanmakuSettings {
    const cfg: DanmakuSettings = new DanmakuSettings();
    try {
      const raw = JSON.parse(json) as SettingsRaw;
      if (typeof raw.text === 'string') {
        cfg.text = raw.text;
      }
      if (typeof raw.fontSizeVp === 'number' && raw.fontSizeVp >= 16 && raw.fontSizeVp <= 300) {
        cfg.fontSizeVp = raw.fontSizeVp;
      }
      if (typeof raw.fontWeightNum === 'number') {
        cfg.fontWeightNum = raw.fontWeightNum;
      }
      if (typeof raw.fontStyleVal === 'string' && VALID_FONT_STYLES.indexOf(raw.fontStyleVal) >= 0) {
        cfg.fontStyleVal = raw.fontStyleVal;
      }
      if (typeof raw.speedVal === 'number' && raw.speedVal >= 1 && raw.speedVal <= 10) {
        cfg.speedVal = raw.speedVal;
      }
      if (typeof raw.direction === 'string' && VALID_DIRECTIONS.indexOf(raw.direction) >= 0) {
        cfg.direction = raw.direction;
      }
      if (typeof raw.colorHex === 'string' && raw.colorHex !== '') {
        cfg.colorHex = raw.colorHex;
      }
      if (typeof raw.rainbowOn === 'boolean') {
        cfg.rainbowOn = raw.rainbowOn;
      }
      if (typeof raw.effectVal === 'string' && VALID_EFFECTS.indexOf(raw.effectVal) >= 0) {
        cfg.effectVal = raw.effectVal;
      }
      if (typeof raw.landscapeOn === 'boolean') {
        cfg.landscapeOn = raw.landscapeOn;
      }
      if (typeof raw.autoFitOn === 'boolean') {
        cfg.autoFitOn = raw.autoFitOn;
      }
      if (typeof raw.mirrorOn === 'boolean') {
        cfg.mirrorOn = raw.mirrorOn;
      }
    } catch (err) {
      Logger.warn(LOG_TAG, 'parse config json failed, fallback to default');
    }
    return cfg;
  }
}
