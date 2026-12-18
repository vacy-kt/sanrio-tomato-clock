// 本地持久化存储工具 - 使用 preferences 实现
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

const STORE_NAME = 'pomodork_store';
const CURRENT_USER_ID_KEY = 'current_user_id';

export class LocalUtil {
  private static context: common.UIAbilityContext | null = null;
  private static prefs: preferences.Preferences | null = null;

  static init(ctx: common.UIAbilityContext): void {
    LocalUtil.context = ctx;
    try {
      LocalUtil.prefs = preferences.getPreferencesSync(ctx, { name: STORE_NAME });
    } catch (e) {
      console.error('LocalUtil init error: ' + JSON.stringify(e));
    }
  }

  static getString(key: string, def: string = ''): string {
    try {
      if (LocalUtil.prefs) {
        return LocalUtil.prefs.getSync(key, def) as string;
      }
    } catch (e) {
      console.error('LocalUtil getString error: ' + JSON.stringify(e));
    }
    return def;
  }

  static setString(key: string, value: string): void {
    try {
      if (LocalUtil.prefs) {
        LocalUtil.prefs.putSync(key, value);
        LocalUtil.prefs.flush();
      }
    } catch (e) {
      console.error('LocalUtil setString error: ' + JSON.stringify(e));
    }
  }

  static getNumber(key: string, def: number = 0): number {
    try {
      if (LocalUtil.prefs) {
        return LocalUtil.prefs.getSync(key, def) as number;
      }
    } catch (e) {
      console.error('LocalUtil getNumber error: ' + JSON.stringify(e));
    }
    return def;
  }

  static setNumber(key: string, value: number): void {
    LocalUtil.setString(key, String(value));
  }

  static getObject<T>(key: string, def: T): T {
    const raw = LocalUtil.getString(key, '');
    if (!raw) return def;
    try {
      return JSON.parse(raw) as T;
    } catch (e) {
      console.error('LocalUtil getObject error: ' + JSON.stringify(e));
      return def;
    }
  }

  static setObject(key: string, value: Object): void {
    LocalUtil.setString(key, JSON.stringify(value));
  }

  static remove(key: string): void {
    try {
      if (LocalUtil.prefs) {
        LocalUtil.prefs.deleteSync(key);
        LocalUtil.prefs.flush();
      }
    } catch (e) {
      console.error('LocalUtil remove error: ' + JSON.stringify(e));
    }
  }

  // 获取当前登录用户ID（未登录返回0）
  static getCurrentUserId(): number {
    return LocalUtil.getNumber(CURRENT_USER_ID_KEY, 0);
  }

  // 设置当前登录用户ID
  static setCurrentUserId(userId: number): void {
    LocalUtil.setNumber(CURRENT_USER_ID_KEY, userId);
  }

  // 清除当前登录用户ID（退出登录时调用）
  static clearCurrentUserId(): void {
    LocalUtil.remove(CURRENT_USER_ID_KEY);
  }

  // 根据用户ID获取该用户的globalData key
  static getUserDataKey(userId: number): string {
    return 'user_' + userId + '_globalData';
  }
}
