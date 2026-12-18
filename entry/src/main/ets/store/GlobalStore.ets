// 全局数据模型 - 任务、专注记录、用户信息
// 使用 LocalUtil (preferences) 持久化；AppStorage 连接 @StorageLink 实现跨组件状态同步
import { LocalUtil } from './LocalUtil';

// —— 数据结构 ——
export interface TaskItem {
  id: number;
  content: string;
  isFinish: boolean;
  createTime: string;
  emoji?: string;        // 保留原字段（向后兼容）
  color?: string;
  duration?: number;     // 预计专注分钟
  characterKey?: string; // 角色键：cinnamoroll / melody / kuromi / pochacco / pudding / hellokitty
}

export interface FocusRecord {
  id: number;
  date: string;
  durationMin: number;
  taskName: string;
  startTime: string;
}

export interface CheckInItem {
  id: number;
  title: string;
  days: number;          // 已坚持天数（向后兼容字段，真正有效数据在 checkDates）
  targetDays: number;    // 目标天数
  characterKey?: string; // 角色图标键
  createTime: string;    // 创建时间
  isCheckedToday?: boolean; // 今日是否已打卡（向后兼容字段）
  dateRange?: string;    // 日期范围文本
  rate?: number;         // 完成率
  checkDates?: string[]; // 已打卡日期列表（如 ['2026-06-24']）
}

export class GlobalData {
  taskList: TaskItem[] = [];
  focusRecords: FocusRecord[] = [];
  focusTotalMin: number = 0;
  userName: string = '玉桂狗爱好者';
  finishCount: number = 0;
  themeIndex: number = 0;
  checkInList: CheckInItem[] = [];
  characterKey: string = 'cinnamoroll';
  themeBgKey: string = 'cinnamoroll';
}

const STORAGE_KEY = 'globalData';

export function formatDate(d: Date): string {
  const pad = (n: number): string => (n < 10 ? '0' + n : '' + n);
  return d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate())
    + ' ' + pad(d.getHours()) + ':' + pad(d.getMinutes());
}

// —— 初始数据（进入 App 首次安装时用） ——
export function createDefault(): GlobalData {
  const d = new GlobalData();
  d.taskList = [];
  d.checkInList = [];
  d.focusRecords = [];
  d.focusTotalMin = 0;
  return d;
}

// —— 读写持久化（按用户隔离） ——
function getStorageKey(): string {
  const userId = LocalUtil.getCurrentUserId();
  if (userId > 0) {
    return LocalUtil.getUserDataKey(userId);
  }
  return 'globalData'; // 兼容未登录状态
}

export function getGlobal(): GlobalData {
  try {
    const key = getStorageKey();
    const raw = LocalUtil.getString(key, '');
    if (raw) {
      const obj = JSON.parse(raw) as GlobalData;
      if (obj && obj.taskList) {
        if (!obj.characterKey) {
          obj.characterKey = 'cinnamoroll';
        }
        if (!obj.themeBgKey) {
          obj.themeBgKey = obj.characterKey || 'cinnamoroll';
        }
        return obj;
      }
    }
  } catch (e) { /* noop */ }
  const def = createDefault();
  setGlobal(def);
  return def;
}

export function setGlobal(data: GlobalData): void {
  try {
    const key = getStorageKey();
    LocalUtil.setString(key, JSON.stringify(data));
  } catch (e) { /* noop */ }
  // 同步到 AppStorage（供 @StorageLink 使用）
  try {
    AppStorage.SetOrCreate<GlobalData>('globalData', data);
  } catch (e) { /* noop */ }
}

// 保存当前 AppStorage 中的全局数据到本地持久化（别名：saveGlobal）
export function saveGlobal(): void {
  try {
    const current = AppStorage.Get<GlobalData>('globalData') || createDefault();
    const key = getStorageKey();
    LocalUtil.setString(key, JSON.stringify(current));
  } catch (e) { /* noop */ }
}

// 重置为初始数据（清空所有）
export function initGlobal(): void {
  const def = createDefault();
  const key = getStorageKey();
  try { LocalUtil.setString(key, JSON.stringify(def)); } catch (e) { /* noop */ }
  try { AppStorage.SetOrCreate<GlobalData>('globalData', def); } catch (e) { /* noop */ }
}

// 重置用户数据（保留个人配置：userName、characterKey、themeBgKey，只清除任务、打卡、专注记录）
export function clearUserData(): void {
  try {
    const current = AppStorage.Get<GlobalData>('globalData') || createDefault();
    const reset = new GlobalData();
    reset.userName = current.userName || '玉桂狗爱好者';
    reset.characterKey = current.characterKey || 'cinnamoroll';
    reset.themeBgKey = current.themeBgKey || 'cinnamoroll';
    reset.taskList = [];
    reset.checkInList = [];
    reset.focusRecords = [];
    reset.focusTotalMin = 0;
    reset.finishCount = 0;
    reset.themeIndex = 0;
    const key = getStorageKey();
    try { LocalUtil.setString(key, JSON.stringify(reset)); } catch (e) { /* noop */ }
    try { AppStorage.SetOrCreate<GlobalData>('globalData', reset); } catch (e) { /* noop */ }
  } catch (e) { /* noop */ }
}

// 清空全局存储（退出登录等场景使用）- 现在只清除token，数据保留在用户独立的存储中
export function clearGlobal(): void {
  // 只清除 AppStorage，不清除 LocalUtil 中的用户数据
  const def = createDefault();
  try { AppStorage.SetOrCreate<GlobalData>('globalData', def); } catch (e) { /* noop */ }
}

// 根据用户ID切换到该用户的数据（登录时调用）
export function switchToUser(userId: number): GlobalData {
  LocalUtil.setCurrentUserId(userId);
  return getGlobal();
}

// 获取当前用户ID
export function getCurrentUserId(): number {
  return LocalUtil.getCurrentUserId();
}

// 应用启动时初始化 AppStorage（@StorageLink 会监听这个 key）
AppStorage.SetOrCreate<GlobalData>('globalData', createDefault());
AppStorage.SetOrCreate<string>('themeBgKey', 'cinnamoroll');

export function getThemeBgKey(): string {
  const fromStorage = AppStorage.Get<string>('themeBgKey');
  if (fromStorage) return fromStorage;
  return getGlobal().themeBgKey || 'cinnamoroll';
}

export function setThemeBgKey(key: string, currentData?: GlobalData): void {
  try {
    AppStorage.SetOrCreate<string>('themeBgKey', key);
  } catch (e) { /* noop */ }
  try {
    let current: GlobalData;
    if (currentData) {
      current = currentData;
    } else {
      const key = getStorageKey();
      const raw = LocalUtil.getString(key, '');
      if (raw) {
        current = JSON.parse(raw) as GlobalData;
      } else {
        current = createDefault();
      }
    }
    current.themeBgKey = key;
    const storageKey = getStorageKey();
    LocalUtil.setString(storageKey, JSON.stringify(current));
  } catch (e) { /* noop */ }
}
