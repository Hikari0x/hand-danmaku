/**
 * 统一日志封装
 * 统一 DOMAIN 与输出格式，业务代码只传 TAG 与消息，禁止直接使用 hilog。
 */
import { hilog } from '@kit.PerformanceAnalysisKit';

const APP_DOMAIN: number = 0x0001;

export class Logger {
  static info(tag: string, msg: string): void {
    hilog.info(APP_DOMAIN, tag, '%{public}s', msg);
  }

  static warn(tag: string, msg: string): void {
    hilog.warn(APP_DOMAIN, tag, '%{public}s', msg);
  }

  static error(tag: string, msg: string): void {
    hilog.error(APP_DOMAIN, tag, '%{public}s', msg);
  }
}
