// entry/src/main/ets/network/ApiService.ets

import { httpGet, httpPost, httpPut, httpDelete, HttpResponse } from './HttpUtil';
import {
  Task,
  TaskCreateRequest,
  TaskUpdateRequest,
  CheckInItem,
  CheckInItemCreateRequest,
  CheckInRecord,
  FocusRecord,
  FocusRecordCreateRequest,
  Statistics,
  ChangePasswordRequest,
  UpdateProfileRequest,
  UserInfo
} from '../model/ApiTypes';
import { TaskItem, CheckInItem as LocalCheckInItem, FocusRecord as LocalFocusRecord } from '../store/GlobalStore';

export function taskToItem(t: Task): TaskItem {
  const item: TaskItem = {
    id: t.id,
    content: t.content,
    emoji: t.emoji,
    color: t.color,
    duration: t.duration,
    characterKey: t.characterKey,
    isFinish: t.isFinish,
    createTime: t.createTime
  };
  return item;
}

export function checkInItemToLocal(item: CheckInItem, checkDates: string[]): LocalCheckInItem {
  const local: LocalCheckInItem = {
    id: item.id,
    title: item.title,
    days: checkDates.length,
    targetDays: item.targetDays,
    characterKey: item.characterKey,
    createTime: item.createTime,
    checkDates: checkDates
  };
  return local;
}

export function fetchTasks(status: string, keyword?: string): Promise<HttpResponse<Task[]>> {
  const query: Map<string, string> = new Map<string, string>();
  query.set('status', status);
  if (keyword && keyword.trim().length > 0) {
    query.set('keyword', keyword.trim());
  }
  return httpGet<Task[]>('/api/tasks', query);
}

export function createTask(req: TaskCreateRequest): Promise<HttpResponse<Task>> {
  return httpPost<Task>('/api/tasks', JSON.stringify(req));
}

export function finishTask(taskId: number): Promise<HttpResponse<Task>> {
  return httpPost<Task>('/api/tasks/' + taskId + '/finish', '{}');
}

export function toggleTask(taskId: number): Promise<HttpResponse<Task>> {
  return httpPost<Task>('/api/tasks/' + taskId + '/toggle', '{}');
}

export function deleteTask(taskId: number): Promise<HttpResponse<Task>> {
  return httpDelete<Task>('/api/tasks/' + taskId);
}

export function updateTask(taskId: number, req: TaskUpdateRequest): Promise<HttpResponse<Task>> {
  return httpPut<Task>('/api/tasks/' + taskId, JSON.stringify(req));
}

export function fetchCheckInItems(): Promise<HttpResponse<CheckInItem[]>> {
  return httpGet<CheckInItem[]>('/api/check-in/items', null);
}

export function fetchCheckInRecords(): Promise<HttpResponse<CheckInRecord[]>> {
  return httpGet<CheckInRecord[]>('/api/check-in/records', null);
}

export function createCheckInItem(req: CheckInItemCreateRequest): Promise<HttpResponse<CheckInItem>> {
  return httpPost<CheckInItem>('/api/check-in/items', JSON.stringify(req));
}

export function doCheckIn(itemId: number): Promise<HttpResponse<CheckInRecord>> {
  return httpPost<CheckInRecord>('/api/check-in/items/' + itemId + '/check', '{}');
}

export function deleteCheckInItem(itemId: number): Promise<HttpResponse<CheckInItem>> {
  return httpDelete<CheckInItem>('/api/check-in/items/' + itemId);
}

export function fetchContinuousDays(): Promise<HttpResponse<number>> {
  return httpGet<number>('/api/check-in/continuous-days', null);
}

export function createFocusRecord(req: FocusRecordCreateRequest): Promise<HttpResponse<FocusRecord>> {
  return httpPost<FocusRecord>('/api/focus-records', JSON.stringify(req));
}

export function fetchFocusRecords(): Promise<HttpResponse<FocusRecord[]>> {
  return httpGet<FocusRecord[]>('/api/focus-records', null);
}

export function fetchStatistics(): Promise<HttpResponse<Statistics>> {
  return httpGet<Statistics>('/api/statistics', null);
}

export function changePassword(req: ChangePasswordRequest): Promise<HttpResponse<string>> {
  return httpPost<string>('/api/user/change-password', JSON.stringify(req));
}

export function resetUserData(): Promise<HttpResponse<string>> {
  return httpPost<string>('/api/user/reset', '{}');
}

export function updateProfile(req: UpdateProfileRequest): Promise<HttpResponse<UserInfo>> {
  return httpPost<UserInfo>('/api/user/update-profile', JSON.stringify(req));
}

export function focusRecordToLocal(r: FocusRecord): LocalFocusRecord {
  let dateStr: string = '';
  if (r.startTime.length >= 10) {
    dateStr = r.startTime.substring(0, 10);
  }
  const local: LocalFocusRecord = {
    id: r.id,
    date: dateStr,
    durationMin: r.durationMin,
    taskName: r.taskName,
    startTime: r.startTime
  };
  return local;
}
