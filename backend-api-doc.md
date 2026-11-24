# PomoDork 后端接口说明文档

## 基础信息

- **基础 URL**: `http://172.24.55.205:8086`
- **认证方式**: JWT Token（除注册和登录外，其他接口需在请求头携带 `Authorization: Bearer <token>`）
- **统一响应格式**:

```json
{
  "code": 0,
  "data": {},
  "msg": "success"
}
```

| 字段 | 类型 | 说明 |
|------|------|------|
| code | int | 0=成功, -1=失败, 401=未认证 |
| data | object | 业务数据 |
| msg | string | 提示信息 |

---

## 接口总览

| 模块 | 接口数量 |
|------|---------|
| 用户管理 | 5 |
| 任务管理 | 7 |
| 打卡管理 | 6 |
| 专注记录 | 2 |
| 统计数据 | 1 |
| **合计** | **21** |

---

## 一、用户管理接口（5个）

### 1.1 用户注册

- **接口地址**: `/api/user/register`
- **请求方式**: POST
- **认证**: 无需

**请求参数**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| nickName | string | 是 | 用户昵称 |
| password | string | 是 | 用户密码 |
| characterKey | string | 是 | 角色标识（如 cinnamoroll、kitty 等） |

**请求示例**:
```json
{
  "nickName": "张三",
  "password": "123456",
  "characterKey": "cinnamoroll"
}
```

**响应示例**:
```json
{
  "code": 0,
  "data": {
    "id": 1,
    "nickName": "张三",
    "characterKey": "cinnamoroll"
  },
  "msg": "注册成功"
}
```

---

### 1.2 用户登录

- **接口地址**: `/api/user/login`
- **请求方式**: POST
- **认证**: 无需

**请求参数**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| nickName | string | 是 | 用户昵称 |
| password | string | 是 | 用户密码 |

**请求示例**:
```json
{
  "nickName": "张三",
  "password": "123456"
}
```

**响应示例**:
```json
{
  "code": 0,
  "data": {
    "id": 1,
    "nickName": "张三",
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "characterKey": "cinnamoroll"
  },
  "msg": "登录成功"
}
```

---

### 1.3 修改密码

- **接口地址**: `/api/user/change-password`
- **请求方式**: POST
- **认证**: 需要（JWT Token）

**请求参数**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| oldPassword | string | 是 | 原密码 |
| newPassword | string | 是 | 新密码 |

**请求示例**:
```json
{
  "oldPassword": "123456",
  "newPassword": "654321"
}
```

**响应示例**:
```json
{
  "code": 0,
  "data": "",
  "msg": "密码修改成功"
}
```

---

### 1.4 重置用户数据

- **接口地址**: `/api/user/reset`
- **请求方式**: POST
- **认证**: 需要（JWT Token）

**请求参数**: 无

**响应示例**:
```json
{
  "code": 0,
  "data": "",
  "msg": "重置成功"
}
```

---

### 1.5 更新用户资料

- **接口地址**: `/api/user/update-profile`
- **请求方式**: POST
- **认证**: 需要（JWT Token）

**请求参数**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| nickName | string | 否 | 用户昵称 |
| characterKey | string | 否 | 角色标识 |

**请求示例**:
```json
{
  "nickName": "李四",
  "characterKey": "kitty"
}
```

**响应示例**:
```json
{
  "code": 0,
  "data": {
    "id": 1,
    "nickName": "李四",
    "characterKey": "kitty"
  },
  "msg": "更新成功"
}
```

---

## 二、任务管理接口（7个）

### 2.1 获取任务列表

- **接口地址**: `/api/tasks`
- **请求方式**: GET
- **认证**: 需要（JWT Token）

**请求参数（Query）**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| status | string | 否 | 状态筛选（all/pending/finished），默认 all |
| keyword | string | 否 | 关键词搜索 |

**请求示例**:
```
GET /api/tasks?status=pending&keyword=学习
```

**响应示例**:
```json
{
  "code": 0,
  "data": [
    {
      "id": 1,
      "content": "完成数学作业",
      "emoji": "📝",
      "color": "#FF5733",
      "duration": 25,
      "characterKey": "kitty",
      "isFinish": false,
      "createTime": "2024-01-01 10:00:00"
    },
    {
      "id": 2,
      "content": "阅读英文书籍",
      "emoji": "📚",
      "color": "#3366FF",
      "duration": 30,
      "characterKey": "cinnamoroll",
      "isFinish": false,
      "createTime": "2024-01-01 11:00:00"
    }
  ],
  "msg": "success"
}
```

---

### 2.2 创建任务

- **接口地址**: `/api/tasks`
- **请求方式**: POST
- **认证**: 需要（JWT Token）

**请求参数**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| content | string | 是 | 任务内容 |
| emoji | string | 否 | 表情符号 |
| color | string | 否 | 颜色值 |
| duration | int | 否 | 预计时长（分钟），默认 25 |
| characterKey | string | 否 | 角色标识 |

**请求示例**:
```json
{
  "content": "完成项目文档",
  "emoji": "📋",
  "color": "#00CC99",
  "duration": 45,
  "characterKey": "kitty"
}
```

**响应示例**:
```json
{
  "code": 0,
  "data": {
    "id": 3,
    "content": "完成项目文档",
    "emoji": "📋",
    "color": "#00CC99",
    "duration": 45,
    "characterKey": "kitty",
    "isFinish": false,
    "createTime": "2024-01-01 14:00:00"
  },
  "msg": "创建成功"
}
```

---

### 2.3 获取单个任务

- **接口地址**: `/api/tasks/{id}`
- **请求方式**: GET
- **认证**: 需要（JWT Token）

**路径参数**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | int | 是 | 任务ID |

**请求示例**:
```
GET /api/tasks/1
```

**响应示例**:
```json
{
  "code": 0,
  "data": {
    "id": 1,
    "content": "完成数学作业",
    "emoji": "📝",
    "color": "#FF5733",
    "duration": 25,
    "characterKey": "kitty",
    "isFinish": false,
    "createTime": "2024-01-01 10:00:00"
  },
  "msg": "success"
}
```

---

### 2.4 更新任务

- **接口地址**: `/api/tasks/{id}`
- **请求方式**: PUT
- **认证**: 需要（JWT Token）

**路径参数**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | int | 是 | 任务ID |

**请求参数**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| content | string | 否 | 任务内容 |
| emoji | string | 否 | 表情符号 |
| color | string | 否 | 颜色值 |
| duration | int | 否 | 预计时长（分钟） |
| characterKey | string | 否 | 角色标识 |

**请求示例**:
```json
{
  "content": "完成数学作业（修改后）",
  "duration": 30
}
```

**响应示例**:
```json
{
  "code": 0,
  "data": {
    "id": 1,
    "content": "完成数学作业（修改后）",
    "emoji": "📝",
    "color": "#FF5733",
    "duration": 30,
    "characterKey": "kitty",
    "isFinish": false,
    "createTime": "2024-01-01 10:00:00"
  },
  "msg": "更新成功"
}
```

---

### 2.5 删除任务

- **接口地址**: `/api/tasks/{id}`
- **请求方式**: DELETE
- **认证**: 需要（JWT Token）

**路径参数**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | int | 是 | 任务ID |

**请求示例**:
```
DELETE /api/tasks/1
```

**响应示例**:
```json
{
  "code": 0,
  "data": null,
  "msg": "删除成功"
}
```

---

### 2.6 完成任务

- **接口地址**: `/api/tasks/{id}/finish`
- **请求方式**: POST
- **认证**: 需要（JWT Token）

**路径参数**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | int | 是 | 任务ID |

**请求示例**:
```
POST /api/tasks/1/finish
```

**响应示例**:
```json
{
  "code": 0,
  "data": {
    "id": 1,
    "content": "完成数学作业",
    "emoji": "📝",
    "color": "#FF5733",
    "duration": 25,
    "characterKey": "kitty",
    "isFinish": true,
    "createTime": "2024-01-01 10:00:00"
  },
  "msg": "完成成功"
}
```

---

### 2.7 切换任务状态

- **接口地址**: `/api/tasks/{id}/toggle`
- **请求方式**: POST
- **认证**: 需要（JWT Token）

**路径参数**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | int | 是 | 任务ID |

**请求示例**:
```
POST /api/tasks/1/toggle
```

**响应示例**:
```json
{
  "code": 0,
  "data": {
    "id": 1,
    "content": "完成数学作业",
    "emoji": "📝",
    "color": "#FF5733",
    "duration": 25,
    "characterKey": "kitty",
    "isFinish": true,
    "createTime": "2024-01-01 10:00:00"
  },
  "msg": "切换成功"
}
```

---

## 三、打卡管理接口（6个）

### 3.1 获取打卡项列表

- **接口地址**: `/api/check-in/items`
- **请求方式**: GET
- **认证**: 需要（JWT Token）

**请求参数**: 无

**响应示例**:
```json
{
  "code": 0,
  "data": [
    {
      "id": 1,
      "title": "每日阅读",
      "targetDays": 30,
      "characterKey": "kitty",
      "createTime": "2024-01-01 10:00:00",
      "isActive": true
    },
    {
      "id": 2,
      "title": "早起运动",
      "targetDays": 21,
      "characterKey": "cinnamoroll",
      "createTime": "2024-01-02 07:00:00",
      "isActive": true
    }
  ],
  "msg": "success"
}
```

---

### 3.2 创建打卡项

- **接口地址**: `/api/check-in/items`
- **请求方式**: POST
- **认证**: 需要（JWT Token）

**请求参数**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| title | string | 是 | 打卡项标题 |
| targetDays | int | 否 | 目标天数，默认 30 |
| characterKey | string | 否 | 角色标识 |

**请求示例**:
```json
{
  "title": "背单词",
  "targetDays": 100,
  "characterKey": "kitty"
}
```

**响应示例**:
```json
{
  "code": 0,
  "data": {
    "id": 3,
    "title": "背单词",
    "targetDays": 100,
    "characterKey": "kitty",
    "createTime": "2024-01-03 08:00:00",
    "isActive": true
  },
  "msg": "创建成功"
}
```

---

### 3.3 删除打卡项

- **接口地址**: `/api/check-in/items/{id}`
- **请求方式**: DELETE
- **认证**: 需要（JWT Token）

**路径参数**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | int | 是 | 打卡项ID |

**请求示例**:
```
DELETE /api/check-in/items/1
```

**响应示例**:
```json
{
  "code": 0,
  "data": null,
  "msg": "删除成功"
}
```

---

### 3.4 执行打卡

- **接口地址**: `/api/check-in/items/{id}/check`
- **请求方式**: POST
- **认证**: 需要（JWT Token）

**路径参数**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | int | 是 | 打卡项ID |

**请求示例**:
```
POST /api/check-in/items/1/check
```

**响应示例**:
```json
{
  "code": 0,
  "data": {
    "id": 1,
    "itemId": 1,
    "checkTime": "2024-01-03 20:00:00"
  },
  "msg": "打卡成功"
}
```

---

### 3.5 获取打卡记录列表

- **接口地址**: `/api/check-in/records`
- **请求方式**: GET
- **认证**: 需要（JWT Token）

**请求参数**: 无

**响应示例**:
```json
{
  "code": 0,
  "data": [
    {
      "id": 1,
      "itemId": 1,
      "itemTitle": "每日阅读",
      "checkTime": "2024-01-01 20:00:00"
    },
    {
      "id": 2,
      "itemId": 1,
      "itemTitle": "每日阅读",
      "checkTime": "2024-01-02 20:30:00"
    }
  ],
  "msg": "success"
}
```

---

### 3.6 获取连续打卡天数

- **接口地址**: `/api/check-in/continuous-days`
- **请求方式**: GET
- **认证**: 需要（JWT Token）

**请求参数**: 无

**响应示例**:
```json
{
  "code": 0,
  "data": 7,
  "msg": "success"
}
```

---

## 四、专注记录接口（2个）

### 4.1 创建专注记录

- **接口地址**: `/api/focus-records`
- **请求方式**: POST
- **认证**: 需要（JWT Token）

**请求参数**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| durationMin | int | 是 | 专注时长（分钟） |
| taskName | string | 否 | 关联任务名 |
| startTime | string | 否 | 开始时间（格式：yyyy-MM-dd HH:mm:ss） |
| endTime | string | 否 | 结束时间（格式：yyyy-MM-dd HH:mm:ss） |

**请求示例**:
```json
{
  "durationMin": 25,
  "taskName": "完成数学作业",
  "startTime": "2024-01-01 10:00:00",
  "endTime": "2024-01-01 10:25:00"
}
```

**响应示例**:
```json
{
  "code": 0,
  "data": {
    "id": 1,
    "userId": 1,
    "durationMin": 25,
    "taskName": "完成数学作业",
    "startTime": "2024-01-01 10:00:00",
    "endTime": "2024-01-01 10:25:00",
    "createdAt": "2024-01-01 10:25:00"
  },
  "msg": "记录成功"
}
```

---

### 4.2 获取专注记录列表

- **接口地址**: `/api/focus-records`
- **请求方式**: GET
- **认证**: 需要（JWT Token）

**请求参数（Query）**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| startDate | string | 否 | 开始日期（格式：yyyy-MM-dd） |
| endDate | string | 否 | 结束日期（格式：yyyy-MM-dd） |

**请求示例**:
```
GET /api/focus-records?startDate=2024-01-01&endDate=2024-01-31
```

**响应示例**:
```json
{
  "code": 0,
  "data": [
    {
      "id": 1,
      "userId": 1,
      "durationMin": 25,
      "taskName": "完成数学作业",
      "startTime": "2024-01-01 10:00:00",
      "endTime": "2024-01-01 10:25:00",
      "createdAt": "2024-01-01 10:25:00"
    },
    {
      "id": 2,
      "userId": 1,
      "durationMin": 30,
      "taskName": "阅读英文书籍",
      "startTime": "2024-01-01 14:00:00",
      "endTime": "2024-01-01 14:30:00",
      "createdAt": "2024-01-01 14:30:00"
    }
  ],
  "msg": "success"
}
```

---

## 五、统计数据接口（1个）

### 5.1 获取用户统计数据

- **接口地址**: `/api/statistics`
- **请求方式**: GET
- **认证**: 需要（JWT Token）

**请求参数**: 无

**响应示例**:
```json
{
  "code": 0,
  "data": {
    "completionRate": 85.5,
    "weeklyFocusMinutes": 150,
    "continuousCheckInDays": 7,
    "totalTasks": 20,
    "finishedTasks": 17
  },
  "msg": "success"
}
```

**响应字段说明**:

| 字段 | 类型 | 说明 |
|------|------|------|
| completionRate | double | 任务完成率（百分比） |
| weeklyFocusMinutes | int | 本周专注时长（分钟） |
| continuousCheckInDays | int | 连续打卡天数 |
| totalTasks | int | 总任务数 |
| finishedTasks | int | 已完成任务数 |

---

## 六、错误响应示例

### 6.1 未认证（401）

```json
{
  "code": 401,
  "data": null,
  "msg": "未登录或Token已过期"
}
```

### 6.2 参数错误

```json
{
  "code": -1,
  "data": null,
  "msg": "参数错误"
}
```

### 6.3 业务逻辑错误

```json
{
  "code": -1,
  "data": null,
  "msg": "用户名已存在"
}
```

---

## 七、接口清单汇总

| # | 模块 | 接口地址 | 请求方式 | 认证 |
|---|------|---------|---------|------|
| 1 | 用户管理 | `/api/user/register` | POST | 否 |
| 2 | 用户管理 | `/api/user/login` | POST | 否 |
| 3 | 用户管理 | `/api/user/change-password` | POST | 是 |
| 4 | 用户管理 | `/api/user/reset` | POST | 是 |
| 5 | 用户管理 | `/api/user/update-profile` | POST | 是 |
| 6 | 任务管理 | `/api/tasks` | GET | 是 |
| 7 | 任务管理 | `/api/tasks` | POST | 是 |
| 8 | 任务管理 | `/api/tasks/{id}` | GET | 是 |
| 9 | 任务管理 | `/api/tasks/{id}` | PUT | 是 |
| 10 | 任务管理 | `/api/tasks/{id}` | DELETE | 是 |
| 11 | 任务管理 | `/api/tasks/{id}/finish` | POST | 是 |
| 12 | 任务管理 | `/api/tasks/{id}/toggle` | POST | 是 |
| 13 | 打卡管理 | `/api/check-in/items` | GET | 是 |
| 14 | 打卡管理 | `/api/check-in/items` | POST | 是 |
| 15 | 打卡管理 | `/api/check-in/items/{id}` | DELETE | 是 |
| 16 | 打卡管理 | `/api/check-in/items/{id}/check` | POST | 是 |
| 17 | 打卡管理 | `/api/check-in/records` | GET | 是 |
| 18 | 打卡管理 | `/api/check-in/continuous-days` | GET | 是 |
| 19 | 专注记录 | `/api/focus-records` | POST | 是 |
| 20 | 专注记录 | `/api/focus-records` | GET | 是 |
| 21 | 统计数据 | `/api/statistics` | GET | 是 |
