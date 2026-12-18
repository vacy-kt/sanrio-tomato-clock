// entry/src/main/ets/model/ApiTypes.ets

export class ApiResponse<T> {
  code: number = 0;
  data: T | null = null;
  msg: string = '';
}

export class UserInfo {
  id: number = 0;
  nickName: string = '';
  token: string = '';
  createTime: string = '';
  characterKey: string = '';
}

export class UserRegisterRequest {
  nickName: string = '';
  password: string = '';
  characterKey: string = '';
}

export class UserLoginRequest {
  nickName: string = '';
  password: string = '';
}

export class ChangePasswordRequest {
  oldPassword: string = '';
  newPassword: string = '';
}

export class UpdateProfileRequest {
  nickName: string = '';
  characterKey: string = '';
}

export class Task {
  id: number = 0;
  content: string = '';
  emoji: string = '';
  color: string = '';
  duration: number = 0;
  characterKey: string = '';
  isFinish: boolean = false;
  createTime: string = '';
}

export class TaskCreateRequest {
  content: string = '';
  duration: number = 0;
  characterKey: string = '';
}

export class TaskUpdateRequest {
  content?: string = '';
  duration?: number = 0;
  characterKey?: string = '';
}

export class CheckInItem {
  id: number = 0;
  title: string = '';
  targetDays: number = 0;
  characterKey: string = '';
  createTime: string = '';
  isActive: boolean = false;
}

export class CheckInItemCreateRequest {
  title: string = '';
  targetDays: number = 0;
  characterKey: string = '';
}

export class CheckInRecord {
  id: number = 0;
  itemId: number = 0;
  userId: number = 0;
  checkDate: string = '';
  createdAt: string = '';
}

export class CheckInStatus {
  isChecked: boolean = false;
  continuousDays: number = 0;
}

export class FocusRecord {
  id: number = 0;
  userId: number = 0;
  durationMin: number = 0;
  taskName: string = '';
  startTime: string = '';
  endTime: string = '';
  createdAt: string = '';
}

export class FocusRecordCreateRequest {
  durationMin: number = 0;
  taskName: string = '';
  startTime: string = '';
  endTime: string = '';
}

export class Statistics {
  completionRate: number = 0;
  weeklyFocusMinutes: number = 0;
  continuousCheckInDays: number = 0;
  totalTasks: number = 0;
  finishedTasks: number = 0;
}