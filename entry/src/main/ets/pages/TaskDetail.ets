// 任务详情页
import { router, promptAction } from '@kit.ArkUI';
import { THEME, CharacterIcon, getCharacterColor, getCharacterColorDeep, getThemeBgColor } from '../common/ThemeStyles';
import { GlobalData, TaskItem, getGlobal, setGlobal } from '../store/GlobalStore';
import { toggleTask as apiToggleTask, deleteTask as apiDeleteTask, taskToItem } from '../network/ApiService';
import { HttpResponse } from '../network/HttpUtil';
import { Task } from '../model/ApiTypes';

// 路由参数类型
interface TaskDetailParams {
  id: number;
}

@Entry
@Component
struct TaskDetail {
  @State taskId: number = -1;
  @State task: TaskItem | null = null;
  @StorageLink('globalData') globalData: GlobalData = getGlobal();
  @StorageLink('themeBgKey') themeBgKey: string = 'cinnamoroll';

  iconByKey(key?: string): Resource {
    switch (key) {
      case 'melody': return CharacterIcon.melody;
      case 'kuromi': return CharacterIcon.kuromi;
      case 'pochacco': return CharacterIcon.pochacco;
      case 'pudding': return CharacterIcon.pudding;
      case 'hellokitty': return CharacterIcon.hellokitty;
      default: return CharacterIcon.cinnamoroll;
    }
  }

  colorByKey(key?: string): string {
    return getCharacterColor(key);
  }

  aboutToAppear(): void {
    const params = router.getParams() as TaskDetailParams;
    if (params && params.id !== undefined) {
      this.taskId = Number(params.id);
    }
    const list = this.globalData.taskList || [];
    for (let i = 0; i < list.length; i++) {
      if (list[i].id === this.taskId) {
        this.task = list[i];
        break;
      }
    }
  }

  toggleFinish(): void {
    if (!this.task) {
      return;
    }
    const taskId = this.task.id;
    const currentFinish = this.task.isFinish;
    apiToggleTask(taskId).then((resp: HttpResponse<Task>) => {
      const apiResp = resp.response;
      if (apiResp !== undefined && apiResp.code === 0) {
        let finalIsFinish: boolean = !currentFinish;
        if (apiResp.data !== null) {
          finalIsFinish = apiResp.data.isFinish;
        }
        // 同步更新 globalData.taskList
        const list = this.globalData.taskList || [];
        const newList: TaskItem[] = [];
        for (let i = 0; i < list.length; i++) {
          const t = list[i];
          if (t.id === taskId) {
            const updated: TaskItem = {
              id: t.id,
              content: t.content,
              isFinish: finalIsFinish,
              createTime: t.createTime,
              emoji: t.emoji,
              color: t.color,
              duration: t.duration,
              characterKey: t.characterKey
            };
            newList.push(updated);
          } else {
            newList.push(t);
          }
        }
        const newGlobal = new GlobalData();
        newGlobal.taskList = newList;
        newGlobal.focusRecords = this.globalData.focusRecords;
        newGlobal.focusTotalMin = this.globalData.focusTotalMin;
        newGlobal.userName = this.globalData.userName;
        newGlobal.finishCount = this.globalData.finishCount;
        newGlobal.themeIndex = this.globalData.themeIndex;
        newGlobal.checkInList = this.globalData.checkInList;
        this.globalData = newGlobal;
        setGlobal(this.globalData);
        // 用新对象替换 this.task，触发 @State UI 刷新
        for (let i = 0; i < newList.length; i++) {
          if (newList[i].id === taskId) {
            this.task = newList[i];
            break;
          }
        }
        try {
          promptAction.showToast({ message: finalIsFinish ? '完成啦 ♡' : '已取消完成', duration: 1500 });
        } catch (e) { /* noop */ }
      }
    }).catch(() => { /* noop */ });
  }

  deleteTask(): void {
    if (!this.task) {
      return;
    }
    apiDeleteTask(this.task.id).then((resp: HttpResponse<Task>) => {
      const apiResp = resp.response;
      if (apiResp !== undefined && apiResp.code === 0) {
        const newGlobal = new GlobalData();
        newGlobal.taskList = (this.globalData.taskList || []).filter((t: TaskItem) => t.id !== this.task!.id);
        newGlobal.focusRecords = this.globalData.focusRecords;
        newGlobal.focusTotalMin = this.globalData.focusTotalMin;
        newGlobal.userName = this.globalData.userName;
        newGlobal.finishCount = this.globalData.finishCount;
        newGlobal.themeIndex = this.globalData.themeIndex;
        newGlobal.checkInList = this.globalData.checkInList;
        this.globalData = newGlobal;
        setGlobal(this.globalData);
        try { promptAction.showToast({ message: '任务已删除', duration: 1200 }); } catch (e) { /* noop */ }
        setTimeout(() => { try { router.back(); } catch (e) { /* noop */ } }, 400);
      }
    }).catch(() => { /* noop */ });
  }

  goFocus(): void {
    router.pushUrl({ url: 'pages/Focus' });
  }

  build() {
    Column() {
      // 顶部
      Row() {
        Stack() {
          Circle().width(40).height(40).fill('#FFFFFF').shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });
          Image(CharacterIcon.cinnamoroll).width(26).height(26).borderRadius(13).objectFit(ImageFit.Cover);
        }
        .onClick(() => { try { router.back(); } catch (e) { /* noop */ } });
        Blank();
        Text('任务详情').fontSize(18).fontWeight(FontWeight.Bold).fontColor(THEME.textMain);
        Blank();
        Stack() {
          Circle().width(40).height(40).fill('#FFFFFF').shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });
          Image(CharacterIcon.melody).width(26).height(26).borderRadius(13).objectFit(ImageFit.Cover);
        }
        .onClick(() => this.deleteTask());
      }
      .width('100%').padding({ left: 12, right: 12 }).margin({ top: 12 });

      Scroll() {
        Column({ space: 12 }) {
          if (this.task) {
            // 主图卡
            Column({ space: 8 }) {
              Stack() {
                Circle().width(130).height(130).fill(this.colorByKey(this.task!.characterKey) + '33');
                Circle().width(110).height(110).fill('#FFFFFF');
                Image(this.iconByKey(this.task!.characterKey)).width(90).height(90).borderRadius(45).objectFit(ImageFit.Cover);
              }
              Text(this.task!.content).fontSize(22).fontWeight(FontWeight.Bold).fontColor(THEME.textMain).margin({ top: 8 }).textAlign(TextAlign.Center);
              Row({ space: 8 }) {
                Image(this.iconByKey(this.task!.characterKey)).width(14).height(14).borderRadius(7).objectFit(ImageFit.Cover);
                Text(`${this.task!.duration || 25} 分钟`).fontSize(12).fontColor(THEME.textSub);
              }
              .padding({ left: 14, right: 14, top: 8, bottom: 8 })
              .backgroundColor(this.colorByKey(this.task!.characterKey) + '22')
              .borderRadius(18);
            }
            .width('100%').padding(20).alignItems(HorizontalAlign.Center)
            .backgroundColor('#FFFFFF').borderRadius(22)
            .shadow({ radius: 6, color: '#E8F0F8', offsetX: 0, offsetY: 3 });

            // 状态卡
            Row() {
              Column({ space: 4 }) {
                Text('当前状态').fontSize(12).fontColor(THEME.textSub);
                Text(this.task!.isFinish ? '已完成' : '进行中').fontSize(20).fontWeight(FontWeight.Bold).fontColor(this.task!.isFinish ? THEME.success : getCharacterColorDeep(this.task!.characterKey));
              }
              .layoutWeight(1).alignItems(HorizontalAlign.Start);
              Stack() {
                Circle().width(54).height(54).fill(this.task!.isFinish ? '#D4F0DC' : this.colorByKey(this.task!.characterKey) + '44');
                Image(this.task!.isFinish ? CharacterIcon.pudding : this.iconByKey(this.task!.characterKey)).width(36).height(36).borderRadius(18).objectFit(ImageFit.Cover);
              }
            }
            .width('100%').padding(16)
            .backgroundColor('#FFFFFF').borderRadius(22)
            .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });

            // 创建时间
            Column({ space: 10 }) {
              Row({ space: 8 }) {
                Image(CharacterIcon.pochacco).width(22).height(22).borderRadius(11).objectFit(ImageFit.Cover);
                Text('任务信息').fontSize(14).fontColor(THEME.textMain).fontWeight(FontWeight.Medium);
              }
              Row({ space: 6 }) {
                Text('创建时间：').fontSize(13).fontColor(THEME.textSub);
                Text(this.task!.createTime).fontSize(13).fontColor(THEME.textMain);
              }
              Row({ space: 6 }) {
                Text('预计专注：').fontSize(13).fontColor(THEME.textSub);
                Text(`${this.task!.duration || 25} 分钟`).fontSize(13).fontColor(THEME.textMain);
              }
            }
            .width('100%').padding(16).alignItems(HorizontalAlign.Start)
            .backgroundColor('#FFFFFF').borderRadius(22)
            .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });

            // 操作按钮
            Row({ space: 10 }) {
              Row({ space: 6 }) {
                Image(CharacterIcon.cinnamoroll).width(22).height(22).borderRadius(11).objectFit(ImageFit.Cover);
                Text(this.task!.isFinish ? '标记未完成' : '标记完成').fontSize(15).fontWeight(FontWeight.Bold).fontColor('#FFFFFF');
              }
              .layoutWeight(1).height(52).justifyContent(FlexAlign.Center)
              .backgroundColor(this.task!.isFinish ? THEME.warning : THEME.success).borderRadius(26)
              .shadow({ radius: 6, color: '#A7D8FF', offsetX: 0, offsetY: 3 })
              .onClick(() => this.toggleFinish());

              if (!this.task!.isFinish) {
                Row({ space: 6 }) {
                  Image(CharacterIcon.kuromi).width(22).height(22).borderRadius(11).objectFit(ImageFit.Cover);
                  Text('开始专注').fontSize(15).fontWeight(FontWeight.Bold).fontColor('#e6c2e9ff');
                }
                .layoutWeight(1).height(52).justifyContent(FlexAlign.Center)
                .backgroundColor(THEME.purpleDeep).borderRadius(26)
                .shadow({ radius: 6, color: '#C9B5E8', offsetX: 0, offsetY: 3 })
                .onClick(() => this.goFocus());
              }
            }

            Blank().height(16);
          } else {
            Column({ space: 8 }) {
              Stack() {
                Circle().width(110).height(110).fill(THEME.primarySoft);
                Image(CharacterIcon.cinnamoroll).width(78).height(78).borderRadius(39).objectFit(ImageFit.Cover);
              }
              Text('找不到这个任务了~').fontSize(14).fontColor(THEME.textSub);
              Text('点击返回').fontSize(12).fontColor(THEME.textHint);
            }
            .width('100%').padding(32).alignItems(HorizontalAlign.Center)
            .backgroundColor('#FFFFFF').borderRadius(22);
          }
        }
        .width('100%').padding(16);
      }
      .layoutWeight(1).scrollBar(BarState.Off);
    }
    .width('100%').height('100%').backgroundColor(getThemeBgColor(this.themeBgKey || this.globalData.characterKey))
  }
}
