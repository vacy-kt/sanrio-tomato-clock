// 首页：今日任务 + 完成率 + 快捷入口
// 状态管理：
//   · @State  组件本地状态（全局数据缓存、排序模式、选中项、当前 Tab 等）
//   · @Link   与 BottomBar 双向同步 currentPath
// 手势系统：
//   · 正常模式 长按任务项 -> 弹出删除确认
//   · 点击"排序"按钮 -> 进入排序模式
//   · 排序模式 长按任务 A -> 选中；再长按任务 B -> A 与 B 交换位置
//   · 排序模式 长按左侧 ↕ 按钮 -> 上移/下移一项
//   · 点击"完成排序" -> 退出排序模式
import { router, promptAction } from '@kit.ArkUI';
import { THEME, CUTE_EMOJIS, randomCute, CharacterIcon, getCharacterColor, getCharacterColorSoft, getThemeBgColor } from '../common/ThemeStyles';
import { GlobalData, TaskItem, getGlobal, setGlobal, formatDate } from '../store/GlobalStore';
import { CinnamorollTitle } from '../components/CinnamorollTitle';
import { BottomBar } from '../components/BottomBar';
import { fetchTasks, toggleTask as apiToggleTask, deleteTask as apiDeleteTask, taskToItem, fetchStatistics } from '../network/ApiService';
import { HttpResponse } from '../network/HttpUtil';
import { Task, Statistics } from '../model/ApiTypes';

// showDialog 返回对象结构（ArkTS 需要明确类型，不能用 any）
interface DialogResult {
  index: number;
}

interface FilterOption {
  label: string;
  value: string;
}

// 辅助：根据 characterKey 返回对应角色图片资源
function iconByKey(key?: string): Resource {
  switch (key) {
    case 'melody': return CharacterIcon.melody;
    case 'kuromi': return CharacterIcon.kuromi;
    case 'pochacco': return CharacterIcon.pochacco;
    case 'pudding': return CharacterIcon.pudding;
    case 'hellokitty': return CharacterIcon.hellokitty;
    case 'cinnamoroll':
    default: return CharacterIcon.cinnamoroll;
  }
}

// 辅助：根据 characterKey 返回对应角色软底色
function colorByKey(key?: string): string {
  return getCharacterColorSoft(key);
}

@Entry
@Component
struct Index {
  @StorageLink('globalData') globalData: GlobalData = getGlobal();
  @StorageLink('themeBgKey') themeBgKey: string = 'cinnamoroll';
  @State totalTasks: number = 0;
  @State doneTasks: number = 0;
  @State pendingTasks: number = 0;
  @State focusTotalMin: number = 0;
  @State completionRate: number = 0;
  @State currentPath: string = 'pages/Index';

  @State reorderMode: boolean = false;
  @State selectedReorderId: number = -1;

  @State searchKeyword: string = '';
  @State filterStatus: string = 'all';
  private filterOptions: FilterOption[] = [
    { label: '全部', value: 'all' },
    { label: '待完成', value: 'pending' },
    { label: '已完成', value: 'finished' }
  ];

  aboutToAppear(): void {
    this.loadTasksFromServer();
  }

  aboutToReappear(): void {
    this.loadTasksFromServer();
  }

  loadTasksFromServer(): void {
    fetchTasks(this.filterStatus, this.searchKeyword).then((resp: HttpResponse<Task[]>) => {
      const apiResp = resp.response;
      if (apiResp !== undefined && apiResp.code === 0) {
        const serverList: Task[] | null = apiResp.data;
        const items: TaskItem[] = [];
        if (serverList !== null && Array.isArray(serverList)) {
          for (let i = 0; i < serverList.length; i++) {
            items.push(taskToItem(serverList[i]));
          }
        }
        const newGlobal = new GlobalData();
        newGlobal.taskList = items;
        newGlobal.focusRecords = this.globalData.focusRecords;
        newGlobal.focusTotalMin = this.globalData.focusTotalMin;
        newGlobal.userName = this.globalData.userName;
        newGlobal.finishCount = this.globalData.finishCount;
        newGlobal.themeIndex = this.globalData.themeIndex;
        newGlobal.checkInList = this.globalData.checkInList;
        newGlobal.characterKey = this.globalData.characterKey;
        this.globalData = newGlobal;
        this.persist();
        this.loadStatistics();
      }
    }).catch((err: Error) => {
      console.error('Load tasks error: ' + err.message);
      this.refreshNumbers();
    });
  }

  loadStatistics(): void {
    fetchStatistics().then((resp: HttpResponse<Statistics>) => {
      const apiResp = resp.response;
      if (apiResp !== undefined && apiResp.code === 0 && apiResp.data !== null) {
        const stats = apiResp.data;
        this.focusTotalMin = typeof stats.weeklyFocusMinutes === 'number' ? stats.weeklyFocusMinutes : 0;
        this.refreshNumbers();
      }
    }).catch((err: Error) => {
      console.error('Load statistics error: ' + err.message);
    });
  }

  // 从 globalData 聚合统计数据到本地 @State 字段（带严格空值防护）
  refreshNumbers(): void {
    const list = Array.isArray(this.globalData.taskList) ? this.globalData.taskList : [];
    this.totalTasks = list.length;
    this.doneTasks = list.filter((t: TaskItem) => t && t.isFinish).length;
    this.pendingTasks = this.totalTasks - this.doneTasks;
    // 注意：不覆盖 this.focusTotalMin，它由 loadStatistics() 从后端获取
    // 显式计算完成率，避免 getter 在首次渲染时返回 NaN/undefined
    if (this.totalTasks === 0) {
      this.completionRate = 0;
    } else {
      this.completionRate = Math.round((this.doneTasks / this.totalTasks) * 100);
    }
  }

  // 保存数据 + 刷新显示（所有修改后都调用它）
  persist(): void {
    setGlobal(this.globalData);
    this.refreshNumbers();
  }

  toggleTask(task: TaskItem): void {
    apiToggleTask(task.id).then((resp: HttpResponse<Task>) => {
      const apiResp = resp.response;
      if (apiResp !== undefined && apiResp.code === 0) {
        const newIsFinish = !task.isFinish;
        const newList = this.globalData.taskList.map((t: TaskItem) => {
          if (t.id === task.id) {
            const updated: TaskItem = {
              id: t.id,
              content: t.content,
              isFinish: newIsFinish,
              createTime: t.createTime,
              emoji: t.emoji,
              color: t.color,
              duration: t.duration,
              characterKey: t.characterKey
            };
            return updated;
          }
          return t;
        });
        const newGlobal = new GlobalData();
        newGlobal.taskList = newList;
        newGlobal.focusRecords = this.globalData.focusRecords;
        newGlobal.focusTotalMin = this.globalData.focusTotalMin;
        newGlobal.userName = this.globalData.userName;
        newGlobal.finishCount = this.globalData.finishCount;
        newGlobal.themeIndex = this.globalData.themeIndex;
        newGlobal.checkInList = this.globalData.checkInList;
        newGlobal.characterKey = this.globalData.characterKey;
        this.globalData = newGlobal;
        this.persist();
        try {
          promptAction.showToast({
            message: newIsFinish ? randomCute() + ' 完成啦！' : '已取消完成',
            duration: 1200
          });
        } catch (e) { /* noop */ }
      } else {
        const errorMsg = apiResp !== undefined ? apiResp.msg : '操作失败';
        try { promptAction.showToast({ message: errorMsg, duration: 1500 }); } catch (e) { /* noop */ }
      }
    }).catch((err: Error) => {
      console.error('Toggle task error: ' + err.message);
      try { promptAction.showToast({ message: '网络异常', duration: 1500 }); } catch (e) { /* noop */ }
    });
  }

  deleteTask(id: number): void {
    apiDeleteTask(id).then((resp: HttpResponse<Task>) => {
      const apiResp = resp.response;
      if (apiResp !== undefined && apiResp.code === 0) {
        const newGlobal = new GlobalData();
        newGlobal.taskList = this.globalData.taskList.filter((t: TaskItem) => t.id !== id);
        newGlobal.focusRecords = this.globalData.focusRecords;
        newGlobal.focusTotalMin = this.globalData.focusTotalMin;
        newGlobal.userName = this.globalData.userName;
        newGlobal.finishCount = this.globalData.finishCount;
        newGlobal.themeIndex = this.globalData.themeIndex;
        newGlobal.checkInList = this.globalData.checkInList;
        newGlobal.characterKey = this.globalData.characterKey;
        this.globalData = newGlobal;
        this.persist();
        try { promptAction.showToast({ message: '任务已删除', duration: 1200 }); } catch (e) { /* noop */ }
      } else {
        const errorMsg = apiResp !== undefined ? apiResp.msg : '删除失败';
        try { promptAction.showToast({ message: errorMsg, duration: 1500 }); } catch (e) { /* noop */ }
      }
    }).catch((err: Error) => {
      console.error('Delete task error: ' + err.message);
      try { promptAction.showToast({ message: '网络异常', duration: 1500 }); } catch (e) { /* noop */ }
    });
  }

  // 进入排序模式：点击"排序"按钮触发
  enterReorderMode(): void {
    this.reorderMode = true;
    this.selectedReorderId = -1;
    try {
      promptAction.showToast({ message: '已进入排序模式，长按任务可调整位置', duration: 1500 });
    } catch (e) { /* noop */ }
  }

  exitReorderMode(): void {
    this.reorderMode = false;
    this.selectedReorderId = -1;
    try { promptAction.showToast({ message: '顺序已保存 ♡', duration: 1000 }); } catch (e) { /* noop */ }
  }

  moveTaskUp(id: number): void {
    const list = this.globalData.taskList || [];
    const idx = list.findIndex((t: TaskItem) => t.id === id);
    if (idx <= 0) return;
    const arr = list.slice();
    const tmp = arr[idx - 1];
    arr[idx - 1] = arr[idx];
    arr[idx] = tmp;
    const newGlobal = new GlobalData();
    newGlobal.taskList = arr;
    newGlobal.focusRecords = this.globalData.focusRecords;
    newGlobal.focusTotalMin = this.globalData.focusTotalMin;
    newGlobal.userName = this.globalData.userName;
    newGlobal.finishCount = this.globalData.finishCount;
    newGlobal.themeIndex = this.globalData.themeIndex;
    newGlobal.checkInList = this.globalData.checkInList;
    newGlobal.characterKey = this.globalData.characterKey;
    this.globalData = newGlobal;
    this.persist();
  }

  moveTaskDown(id: number): void {
    const list = this.globalData.taskList || [];
    const idx = list.findIndex((t: TaskItem) => t.id === id);
    if (idx < 0 || idx >= list.length - 1) return;
    const arr = list.slice();
    const tmp = arr[idx + 1];
    arr[idx + 1] = arr[idx];
    arr[idx] = tmp;
    const newGlobal = new GlobalData();
    newGlobal.taskList = arr;
    newGlobal.focusRecords = this.globalData.focusRecords;
    newGlobal.focusTotalMin = this.globalData.focusTotalMin;
    newGlobal.userName = this.globalData.userName;
    newGlobal.finishCount = this.globalData.finishCount;
    newGlobal.themeIndex = this.globalData.themeIndex;
    newGlobal.checkInList = this.globalData.checkInList;
    newGlobal.characterKey = this.globalData.characterKey;
    this.globalData = newGlobal;
    this.persist();
  }

  goToFocus(): void {
    router.pushUrl({ url: 'pages/Focus' });
  }

  goToAddTask(): void {
    router.pushUrl({ url: 'pages/AddTask' });
  }

  goToTaskDetail(id: number): void {
    router.pushUrl({ url: 'pages/TaskDetail', params: { id: id } });
  }

  // —— UI 构建 ——

  @Builder
  buildRateCard() {
    Row() {
      Column({ space: 0 }) {
        Text('今日完成率').fontSize(14).fontColor(THEME.textSub);
        Row({ space: 2 }) {
          Text(`${this.completionRate}`).fontSize(52).fontWeight(FontWeight.Bold).fontColor(THEME.primaryDeep);
          Text('%').fontSize(22).fontWeight(FontWeight.Bold).fontColor(THEME.primaryDeep).margin({ bottom: 8 });
        }.margin({ top: 4 });
        Text(`${this.doneTasks}/${this.totalTasks} 任务 · 加油哦 ♡`).fontSize(13).fontColor(THEME.textHint).margin({ top: 4 });
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      Stack() {
        Circle().width(118).height(118).fill(getCharacterColorSoft(this.globalData.characterKey));
        Circle().width(100).height(100).fill('#FFFFFF');
        Image(iconByKey(this.globalData.characterKey)).width(78).height(78).borderRadius(39).objectFit(ImageFit.Cover);
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(24)
    .shadow({ radius: 10, color: '#D6E8F7', offsetX: 0, offsetY: 4 });
  }

  @Builder
  buildStatGrid() {
    Row({ space: 10 }) {
      // 专注分钟
      Column({ space: 4 }) {
        Stack() {
          Circle().width(38).height(38).fill(THEME.pinkSoft);
          Image(CharacterIcon.kuromi).width(28).height(28).borderRadius(14).objectFit(ImageFit.Cover);
        }
        Text(`${this.focusTotalMin}`).fontSize(20).fontWeight(FontWeight.Bold).fontColor(THEME.pinkDeep);
        Text('专注分钟').fontSize(11).fontColor(THEME.textSub);
      }
      .layoutWeight(1)
      .padding({ top: 14, bottom: 14 })
      .backgroundColor('#FFFFFF')
      .borderRadius(18)
      .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 })
      .alignItems(HorizontalAlign.Center);

      // 待完成
      Column({ space: 4 }) {
        Stack() {
          Circle().width(38).height(38).fill(THEME.yellowSoft);
          Image(CharacterIcon.pochacco).width(28).height(28).borderRadius(14).objectFit(ImageFit.Cover);
        }
        Text(`${this.pendingTasks}`).fontSize(20).fontWeight(FontWeight.Bold).fontColor(THEME.warning);
        Text('待完成').fontSize(11).fontColor(THEME.textSub);
      }
      .layoutWeight(1)
      .padding({ top: 14, bottom: 14 })
      .backgroundColor('#FFFFFF')
      .borderRadius(18)
      .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 })
      .alignItems(HorizontalAlign.Center);

      // 已完成
      Column({ space: 4 }) {
        Stack() {
          Circle().width(38).height(38).fill(THEME.yellowSoft + '10');
          Image(CharacterIcon.d).width(28).height(28).borderRadius(14).objectFit(ImageFit.Cover);
        }
        Text(`${this.doneTasks}`).fontSize(20).fontWeight(FontWeight.Bold).fontColor(THEME.greenDeep);
        Text('已完成').fontSize(11).fontColor(THEME.textSub);
      }
      .layoutWeight(1)
      .padding({ top: 14, bottom: 14 })
      .backgroundColor('#FFFFFF')
      .borderRadius(18)
      .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 })
      .alignItems(HorizontalAlign.Center);
    }
    .width('100%');
  }

  @Builder
  buildQuickAction() {
    Row({ space: 12 }) {
      Column({ space: 8 }) {
        Stack() {
          Circle().width(58).height(58).fill(THEME.primarySoft);
          Image(CharacterIcon.cinnamoroll).width(42).height(42).borderRadius(21).objectFit(ImageFit.Cover);
        }
        Text('开始专注').fontSize(14).fontColor(THEME.textMain).fontWeight(FontWeight.Medium);
      }
      .layoutWeight(1)
      .padding({ top: 18, bottom: 18 })
      .backgroundColor('#FFFFFF')
      .borderRadius(20)
      .shadow({ radius: 8, color: '#D6E8F7', offsetX: 0, offsetY: 3 })
      .alignItems(HorizontalAlign.Center)
      .onClick(() => this.goToFocus());

      Column({ space: 8 }) {
        Stack() {
          Circle().width(58).height(58).fill(THEME.pinkSoft);
          Image(CharacterIcon.melody).width(42).height(42).borderRadius(21).objectFit(ImageFit.Cover);
        }
        Text('新建任务').fontSize(14).fontColor(THEME.textMain).fontWeight(FontWeight.Medium);
      }
      .layoutWeight(1)
      .padding({ top: 18, bottom: 18 })
      .backgroundColor('#FFFFFF')
      .borderRadius(20)
      .shadow({ radius: 8, color: '#D6E8F7', offsetX: 0, offsetY: 3 })
      .alignItems(HorizontalAlign.Center)
      .onClick(() => this.goToAddTask());
    }
    .width('100%');
  }

  // 长按删除：弹出确认对话框
  askDeleteTask(task: TaskItem): void {
    try {
      promptAction.showDialog({
        title: '删除任务',
        message: `确定要删除「${task.content}」吗？`,
        buttons: [
          { text: '取消', color: THEME.textSub },
          { text: '删除', color: THEME.pinkDeep }
        ]
      }).then((result: DialogResult) => {
        if (result && result.index === 1) {
          this.deleteTask(task.id);
        }
      });
    } catch (e) { /* noop */ }
  }

  // 排序模式下长按：选中任务（用于与另一任务交换）
  selectForReorder(id: number): void {
    if (this.selectedReorderId === id) {
      // 已选中：取消选择
      this.selectedReorderId = -1;
      return;
    }
    if (this.selectedReorderId === -1) {
      // 第一次选择
      this.selectedReorderId = id;
      try { promptAction.showToast({ message: '已选中，长按另一任务可交换位置', duration: 1200 }); } catch (e) { /* noop */ }
      return;
    }
    // 已有选中项：交换
    const list = Array.isArray(this.globalData.taskList) ? this.globalData.taskList : [];
    const i1 = list.findIndex((t: TaskItem) => t.id === this.selectedReorderId);
    const i2 = list.findIndex((t: TaskItem) => t.id === id);
    if (i1 < 0 || i2 < 0) return;
    const arr = list.slice();
    const tmp = arr[i1];
    arr[i1] = arr[i2];
    arr[i2] = tmp;
    const newGlobal = new GlobalData();
    newGlobal.taskList = arr;
    newGlobal.focusRecords = this.globalData.focusRecords;
    newGlobal.focusTotalMin = this.globalData.focusTotalMin;
    newGlobal.userName = this.globalData.userName;
    newGlobal.finishCount = this.globalData.finishCount;
    newGlobal.themeIndex = this.globalData.themeIndex;
    newGlobal.checkInList = this.globalData.checkInList;
    this.globalData = newGlobal;
    this.selectedReorderId = -1;
    this.persist();
    try { promptAction.showToast({ message: '已交换位置 ♡', duration: 1000 }); } catch (e) { /* noop */ }
  }

  // 单条任务项 - 正常模式：长按删除；排序模式：必须长按才能操作（交换或上下移动）
  @Builder
  buildTaskItem(task: TaskItem) {
    Row() {
      // —— 排序模式：左侧上下按钮组 ——
      if (this.reorderMode) {
        Column({ space: 6 }) {
          Column() {
            Image(CharacterIcon.cinnamoroll).width(14).height(14).borderRadius(7).objectFit(ImageFit.Cover);
          }
          .width(26).height(26)
          .backgroundColor(THEME.primarySoft)
          .borderRadius(13)
          .justifyContent(FlexAlign.Center)
          .gesture(
            LongPressGesture({ repeat: false, duration: 300, fingers: 1 })
              .onAction(() => this.moveTaskUp(task.id))
          );

          Column() {
            Image(CharacterIcon.melody).width(14).height(14).borderRadius(7).objectFit(ImageFit.Cover);
          }
          .width(26).height(26)
          .backgroundColor(THEME.pinkSoft)
          .borderRadius(13)
          .justifyContent(FlexAlign.Center)
          .gesture(
            LongPressGesture({ repeat: false, duration: 300, fingers: 1 })
              .onAction(() => this.moveTaskDown(task.id))
          );
        }
        .alignItems(HorizontalAlign.Center)
        .margin({ right: 10 });
      } else {
        // —— 正常模式：左侧完成勾选按钮（短按） ——
        Stack() {
          Circle().width(34).height(34)
            .fill(task.isFinish ? THEME.success : getCharacterColor(task.characterKey) + '40');
          if (task.isFinish) {
            Text('✓').fontSize(16).fontColor('#FFFFFF').fontWeight(FontWeight.Bold);
          }
        }
        .onClick(() => this.toggleTask(task));
      }

      // —— 中间内容（两种模式共用，但样式有区分） ——
      Column({ space: 4 }) {
        Text(task.content)
          .fontSize(15)
          .fontColor(this.reorderMode ? THEME.textMain : (task.isFinish ? THEME.textHint : THEME.textMain))
          .fontWeight(this.reorderMode ? FontWeight.Medium : (task.isFinish ? FontWeight.Regular : FontWeight.Medium))
          .decoration({
            type: (!this.reorderMode && task.isFinish) ? TextDecorationType.LineThrough : TextDecorationType.None
          });
        Row({ space: 6 }) {
          Image(iconByKey(task.characterKey)).width(14).height(14).borderRadius(7).objectFit(ImageFit.Cover);
          Text(`${task.duration || 25}分钟`).fontSize(11).fontColor(THEME.textHint);
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 12 })
      .onClick(() => {
        // 排序模式下短按不响应；正常模式进入任务详情
        if (!this.reorderMode) {
          this.goToTaskDetail(task.id);
        }
      });

      // —— 右侧角色图标 ——
      Stack() {
        Circle().width(40).height(40).fill(colorByKey(task.characterKey));
        Image(iconByKey(task.characterKey)).width(28).height(28).borderRadius(14).objectFit(ImageFit.Cover);
        if (this.reorderMode && this.selectedReorderId === task.id) {
          Circle().width(44).height(44).fill('transparent')
            .border({ width: 2, color: THEME.primaryDeep });
        }
      }
    }
    .width('100%')
    .padding(14)
    .backgroundColor(
      (this.reorderMode && this.selectedReorderId === task.id) ? THEME.primarySoft : '#FFFFFF'
    )
    .border({
      width: (this.reorderMode && this.selectedReorderId === task.id) ? 2 : 0,
      color: THEME.primaryDeep
    })
    .borderRadius(18)
    .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 })
    .animation({ duration: 260, curve: Curve.EaseOut })
    // —— 整行长按：正常模式 = 删除确认；排序模式 = 选中/交换 ——
    .gesture(
      LongPressGesture({ repeat: false, duration: 450, fingers: 1 })
        .onAction(() => {
          if (this.reorderMode) {
            this.selectForReorder(task.id);
          } else {
            this.askDeleteTask(task);
          }
        })
    );
  }

  @Builder
  buildTaskList() {
    Column({ space: 0 }) {
      // 标题 + 计数 + 排序模式提示
      Row() {
        if (this.reorderMode) {
          Row({ space: 8 }) {
            Image(CharacterIcon.pudding).width(22).height(22).borderRadius(11).objectFit(ImageFit.Cover);
            Text('排序模式').fontSize(15).fontWeight(FontWeight.Bold).fontColor(THEME.warning);
            Text('长按任务交换顺序 / 长按 ↕ 微调').fontSize(11).fontColor(THEME.textSub);
          }
          .layoutWeight(1);
          Button('完成排序')
            .width(90).height(34).fontSize(13).fontColor('#FFFFFF')
            .backgroundColor(THEME.primaryDeep).borderRadius(17)
            .onClick(() => this.exitReorderMode());
        } else {
          Text('今日任务').fontSize(16).fontWeight(FontWeight.Bold).fontColor(THEME.textMain).layoutWeight(1);
          Text(`共 ${this.totalTasks} 项`).fontSize(12).fontColor(THEME.textSub).margin({ right: 8 });
          // 排序按钮（点击进入排序模式）
          Row({ space: 4 }) {
            Image(CharacterIcon.kuromi).width(18).height(18).borderRadius(9).objectFit(ImageFit.Cover);
            Text('排序').fontSize(12).fontColor(THEME.textSub).fontWeight(FontWeight.Medium);
          }
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .backgroundColor(THEME.purpleSoft)
          .borderRadius(14)
          .onClick(() => this.enterReorderMode());
        }
      }
      .width('100%')
      .margin({ bottom: 12 });

      // 搜索框
      if (!this.reorderMode) {
        Row({ space: 8 }) {
          Image(CharacterIcon.cinnamoroll).width(20).height(20).borderRadius(10).objectFit(ImageFit.Cover);
          TextInput({ placeholder: '搜索任务', text: this.searchKeyword })
            .placeholderColor(THEME.textHint).fontSize(14).fontColor(THEME.textMain)
            .layoutWeight(1).height(40)
            .backgroundColor(THEME.primaryBg).borderRadius(12).padding({ left: 12, right: 12 })
            .onChange((value: string) => {
              this.searchKeyword = value;
            })
            .onSubmit(() => {
              this.loadTasksFromServer();
            });
          if (this.searchKeyword.length > 0) {
            Image(CharacterIcon.melody).width(20).height(20).borderRadius(10).objectFit(ImageFit.Cover)
              .onClick(() => {
                this.searchKeyword = '';
                this.loadTasksFromServer();
              });
          }
        }
        .width('100%')
        .padding(12)
        .backgroundColor('#FFFFFF')
        .borderRadius(14)
        .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 })
        .margin({ bottom: 10 });

        // 状态筛选
        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
          ForEach(this.filterOptions, (opt: FilterOption) => {
            Row({ space: 4 }) {
              Image(iconByKey(opt.value === 'pending' ? 'melody' : (opt.value === 'finished' ? 'pudding' : 'cinnamoroll')))
                .width(14).height(14).borderRadius(7).objectFit(ImageFit.Cover);
              Text(opt.label)
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.filterStatus === opt.value ? '#FFFFFF' : THEME.textMain);
            }
            .padding({ left: 14, right: 14, top: 8, bottom: 8 })
            .backgroundColor(this.filterStatus === opt.value ? THEME.primaryDeep : THEME.primaryBg)
            .borderRadius(20)
            .margin({ right: 10, bottom: 8 })
            .onClick(() => {
              this.filterStatus = opt.value;
              this.loadTasksFromServer();
            });
          }, (opt: FilterOption) => opt.value);
        }
        .width('100%')
        .margin({ bottom: 10 });
      }

      // 空态
      if (!this.globalData.taskList || this.globalData.taskList.length === 0) {
        Column({ space: 8 }) {
          Stack() {
            Circle().width(110).height(110).fill(THEME.primarySoft);
            Image(CharacterIcon.cinnamoroll).width(80).height(80).borderRadius(40).objectFit(ImageFit.Cover);
          }
          Text('还没有任务，快去添加吧~').fontSize(14).fontColor(THEME.textSub);
          Text('点击 "新建任务" 开启你的治愈小目标').fontSize(11).fontColor(THEME.textHint);
        }
        .width('100%')
        .padding(24)
        .backgroundColor('#FFFFFF')
        .borderRadius(20)
        .alignItems(HorizontalAlign.Center);
      } else {
        Column({ space: 10 }) {
          ForEach(this.globalData.taskList, (task: TaskItem) => {
            this.buildTaskItem(task);
          }, (task: TaskItem) => '' + task.id + (this.reorderMode ? '_r' : '_n'));
        }
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(22)
    .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });
  }

  build() {
    Column() {
      CinnamorollTitle({
        title: 'Pomo小屋',
        subtitle: formatDate(new Date()),
        showIcon: true,
        icon: iconByKey(this.globalData.characterKey),
        characterKey: this.globalData.characterKey
      })
      .margin({ left: 16, right: 16, top: 16 });

      Scroll() {
        Column({ space: 12 }) {
          this.buildRateCard();
          this.buildStatGrid();
          this.buildQuickAction();
          this.buildTaskList();
          Blank().height(12);
        }
        .width('100%')
        .padding(16);
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off);

      BottomBar({ currentPath: $currentPath });
    }
    .width('100%')
    .height('100%')
    .backgroundColor(getThemeBgColor(this.themeBgKey || this.globalData.characterKey))
  }
}
