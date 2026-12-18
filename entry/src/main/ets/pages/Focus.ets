// 专注页 - 番茄钟
// 状态管理：@State（本地计时状态） + @StorageLink（同步到全局 focusRecords）
import { router, promptAction } from '@kit.ArkUI';
import { THEME, randomCute, CharacterIcon, getCharacterColorSoft, getThemeBgColor } from '../common/ThemeStyles';
import { GlobalData, FocusRecord, getGlobal, setGlobal, formatDate } from '../store/GlobalStore';
import { BottomBar } from '../components/BottomBar';
import { createFocusRecord, focusRecordToLocal, toggleTask } from '../network/ApiService';
import { HttpResponse } from '../network/HttpUtil';
import { FocusRecord as ApiFocusRecord, FocusRecordCreateRequest, Task } from '../model/ApiTypes';
import { TaskItem } from '../store/GlobalStore';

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

@Entry
@Component
struct Focus {
  @State isCountdown: boolean = true;
  @State selectedDuration: number = 0;
  @State customDurationText: string = '';
  @State timeText: string = '--:--';
  @State selectedTask: string = '';
  @State isRunning: boolean = false;
  @State isPaused: boolean = false;
  @State currentPath: string = 'pages/Focus';
  @State todayFocusTime: number = 0;

  @State selectedTaskId: number = 0;
  @State showTaskSelector: boolean = false;

  @StorageLink('globalData') globalData: GlobalData = getGlobal();
  @StorageLink('themeBgKey') themeBgKey: string = 'cinnamoroll';

  private timerId: number = -1;
  private remainSec: number = 0;
  private elapsedSec: number = 0;

  private readonly PRESETS: number[] = [15, 25, 30, 45, 60, 90];

  @Builder
  buildCheckIcon() {
    Text('✓').fontSize(14).fontColor('#FFFFFF').fontWeight(FontWeight.Bold);
  }

  // 为 setInterval 返回值提供显式类型（避免 as any）
  private startTimer(callback: () => void): number {
    return setInterval(callback, 1000);
  }

  private stopTimer(): void {
    if (this.timerId >= 0) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
  }

  aboutToAppear(): void {
    const dateStr: string = formatDate(new Date());
    const todayStr: string = dateStr.substring(0, 10);
    let total = 0;
    const records = this.globalData.focusRecords || [];
    for (let i = 0; i < records.length; i++) {
      if (records[i].startTime && records[i].startTime.indexOf(todayStr) === 0) {
        total += records[i].durationMin;
      }
    }
    this.todayFocusTime = total;
    this.updateDisplay();
  }

  aboutToDisappear(): void {
    this.stopTimerSilent();
  }

  private pad(n: number): string {
    return n < 10 ? '0' + n : '' + n;
  }

  private updateDisplay(): void {
    if (this.isCountdown) {
      if (this.selectedDuration <= 0 && !this.isRunning && !this.isPaused) {
        this.timeText = '--:--';
        return;
      }
      let total = this.remainSec;
      if (!this.isRunning && !this.isPaused) total = this.selectedDuration * 60;
      const m = Math.floor(total / 60);
      const s = total % 60;
      this.timeText = this.pad(m) + ':' + this.pad(s);
    } else {
      const total = this.elapsedSec;
      const m = Math.floor(total / 60);
      const s = total % 60;
      this.timeText = this.pad(m) + ':' + this.pad(s);
    }
  }

  private pickCustomDuration(): void {
    const raw = (this.customDurationText || '').trim();
    if (!raw) return;
    const v = parseInt(raw, 10);
    if (isNaN(v) || v <= 0) {
      try { promptAction.showToast({ message: '请输入大于 0 的分钟数~', duration: 1200 }); } catch (e) { /* noop */ }
      return;
    }
    if (v > 600) {
      try { promptAction.showToast({ message: '单次专注最多 600 分钟哦~', duration: 1200 }); } catch (e) { /* noop */ }
      return;
    }
    this.selectedDuration = v;
    this.updateDisplay();
  }

  private stopTimerSilent(): void {
    this.stopTimer();
  }

  private saveRecord(minutes: number): void {
    const requestData = new FocusRecordCreateRequest();
    requestData.durationMin = minutes;
    requestData.taskName = this.selectedTask || '自由专注';
    requestData.startTime = formatDate(new Date());

    createFocusRecord(requestData).then((resp: HttpResponse<ApiFocusRecord>) => {
      const apiResp = resp.response;
      if (apiResp !== undefined && apiResp.code === 0) {
        const record = apiResp.data as ApiFocusRecord;
        if (record) {
          const localRecord = focusRecordToLocal(record);
          if (!this.globalData.focusRecords) {
            this.globalData.focusRecords = [];
          }
          this.globalData.focusRecords.unshift(localRecord);
        }
        this.globalData.focusTotalMin = (this.globalData.focusTotalMin || 0) + minutes;
        setGlobal(this.globalData);
        this.todayFocusTime += minutes;

        if (this.selectedTaskId > 0) {
          this.completeTask(this.selectedTaskId);
        }
      } else {
        const errorMsg = apiResp !== undefined ? apiResp.msg : 'unknown';
        console.error('Save focus record failed: ' + errorMsg);
      }
    }).catch((err: Error) => {
      console.error('Save focus record error: ' + err.message);
    });
  }

  private completeTask(taskId: number): void {
    toggleTask(taskId).then((resp: HttpResponse<Task>) => {
      const apiResp = resp.response;
      if (apiResp !== undefined && apiResp.code === 0) {
        const newList = this.globalData.taskList.map((t: TaskItem): TaskItem => {
          if (t.id === taskId) {
            const updatedTask: TaskItem = {
              id: t.id,
              content: t.content,
              isFinish: true,
              createTime: t.createTime,
              emoji: t.emoji,
              color: t.color,
              duration: t.duration,
              characterKey: t.characterKey
            };
            return updatedTask;
          }
          return t;
        });
        this.globalData.taskList = newList;
        setGlobal(this.globalData);
        try { promptAction.showToast({ message: '关联任务已标记完成！', duration: 1500 }); } catch (e) { /* noop */ }
      }
    }).catch((err: Error) => {
      console.error('Complete task error: ' + err.message);
    });
  }

  toggleMode(): void {
    if (this.isRunning || this.isPaused) return;
    this.isCountdown = !this.isCountdown;
    this.updateDisplay();
  }

  startFocus(): void {
    if (this.isRunning) return;
    if (this.isCountdown && this.selectedDuration <= 0) {
      try { promptAction.showToast({ message: '先选择或输入一个专注时长吧~', duration: 1200 }); } catch (e) { /* noop */ }
      return;
    }
    if (!this.isPaused) {
      if (this.isCountdown) this.remainSec = this.selectedDuration * 60;
      else this.elapsedSec = 0;
    }
    this.isRunning = true;
    this.isPaused = false;
    this.updateDisplay();
    try { promptAction.showToast({ message: randomCute() + ' 专注开始啦~', duration: 1000 }); } catch (e) { /* noop */ }
    this.timerId = this.startTimer((): void => {
      if (this.isCountdown) {
        this.remainSec -= 1;
        if (this.remainSec <= 0) {
          this.remainSec = 0;
          this.updateDisplay();
          this.stopTimerSilent();
          this.isRunning = false;
          this.isPaused = false;
          this.saveRecord(this.selectedDuration);
          try { promptAction.showToast({ message: '(≧◡≦) 恭喜完成 ' + this.selectedDuration + ' 分钟专注！', duration: 2000 }); } catch (e) { /* noop */ }
          return;
        }
      } else {
        this.elapsedSec += 1;
      }
      this.updateDisplay();
    });
  }

  pauseFocus(): void {
    if (!this.isRunning) return;
    this.isRunning = false;
    this.isPaused = true;
    this.stopTimerSilent();
    try { promptAction.showToast({ message: '已暂停，休息一下~', duration: 1000 }); } catch (e) { /* noop */ }
  }

  stopFocus(): void {
    this.stopTimerSilent();
    if (this.isRunning || this.isPaused) {
      if (this.isCountdown) {
        const done = Math.floor((this.selectedDuration * 60 - this.remainSec) / 60);
        if (done > 0) this.saveRecord(done);
      } else {
        const done = Math.floor(this.elapsedSec / 60);
        if (done > 0) this.saveRecord(done);
      }
    }
    this.isRunning = false;
    this.isPaused = false;
    this.remainSec = 0;
    this.elapsedSec = 0;
    this.updateDisplay();
  }

  pickDuration(v: number): void {
    if (this.isRunning || this.isPaused) return;
    if (this.selectedDuration === v) {
      // 再次点击同一个预设 → 取消选中
      this.selectedDuration = 0;
    } else {
      this.selectedDuration = v;
    }
    this.customDurationText = '';
    this.updateDisplay();
  }

  private getPendingTasks(): TaskItem[] {
    return Array.isArray(this.globalData.taskList)
      ? this.globalData.taskList.filter((t: TaskItem) => !t.isFinish)
      : [];
  }

  build() {
    Stack() {
      Column() {
        Row() {
          Stack() {
            Circle().width(38).height(38).fill(getCharacterColorSoft(this.globalData.characterKey));
            Image(iconByKey(this.globalData.characterKey)).width(26).height(26).borderRadius(13).objectFit(ImageFit.Cover);
          }
          .onClick(() => { try { router.back(); } catch (e) { /* noop */ } });
          Blank();
          Text('专注时刻').fontSize(18).fontWeight(FontWeight.Bold).fontColor(THEME.textMain);
          Blank();
          Stack() {
            Circle().width(38).height(38).fill(getCharacterColorSoft(this.globalData.characterKey));
            Image(iconByKey(this.globalData.characterKey)).width(26).height(26).borderRadius(13).objectFit(ImageFit.Cover);
          }
          .onClick(() => { router.pushUrl({ url: 'pages/Statistic' }); });
        }
        .width('100%')
        .padding({ left: 12, right: 12 })
        .margin({ top: 12 });

        Scroll() {
          Column({ space: 12 }) {
            Row({ space: 8 }) {
              Row({ space: 6 }) {
                Image(CharacterIcon.k).width(18).height(18).borderRadius(9).objectFit(ImageFit.Cover);
                Text('倒计时').fontSize(13).fontColor(this.isCountdown ? THEME.textSub : THEME.textMain);
              }
              .padding({ left: 16, right: 16, top: 8, bottom: 8 })
              .backgroundColor(this.isCountdown ? THEME.primarySoft : '#FFFFFF')
              .borderRadius(20)
              .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 })
              .onClick(() => this.toggleMode());

              Row({ space: 6 }) {
                Image(CharacterIcon.cinnamoroll).width(18).height(18).borderRadius(9).objectFit(ImageFit.Cover);
                Text('正计时').fontSize(13).fontColor(this.isCountdown ? THEME.textMain : THEME.textSub);
              }
              .padding({ left: 16, right: 16, top: 8, bottom: 8 })
              .backgroundColor(this.isCountdown ? '#FFFFFF' : THEME.primarySoft)
              .borderRadius(20)
              .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 })
              .onClick(() => this.toggleMode());
            }
            .width('100%');

            Stack() {
              Circle().width(260).height(260).fill(THEME.primarySoft);
              Circle().width(236).height(236).fill('#FFFFFF').shadow({ radius: 12, color: '#A7D8FF', offsetX: 0, offsetY: 4 });
              Column({ space: 8 }) {
                Image(CharacterIcon.b).width(100).height(90).borderRadius(45).objectFit(ImageFit.Cover);
                Text(this.timeText).fontSize(34).fontWeight(FontWeight.Bold).fontColor(THEME.primaryDeep).letterSpacing(3);
                Text(this.isRunning ? '专注中，放下杂念吧' : (this.isPaused ? '已暂停，点击继续' : '准备好就开始吧~')).fontSize(12).fontColor(THEME.textSub);
              }
              .alignItems(HorizontalAlign.Center);
            }
            .width('100%')
            .height(300)
            .backgroundColor('#FFFFFF')
            .borderRadius(22)
            .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });

            Column({ space: 8 }) {
              Row({ space: 6 }) {
                Image(CharacterIcon.melody).width(20).height(20).borderRadius(10).objectFit(ImageFit.Cover);
                Text('本次任务').fontSize(13).fontColor(THEME.textMain).fontWeight(FontWeight.Medium);
              }
              TextInput({ placeholder: '输入任务', text: this.selectedTask })
                .placeholderColor(THEME.textHint).fontSize(14).fontColor(THEME.textMain)
                .width('100%').height(44)
                .backgroundColor(THEME.primaryBg).borderRadius(14).padding({ left: 14, right: 14 })
                .onChange((value: string) => { this.selectedTask = value; });

              Row({ space: 8 }) {
                Image(CharacterIcon.kuromi).width(18).height(18).borderRadius(9).objectFit(ImageFit.Cover);
                Text('选择关联任务').fontSize(12).fontColor(THEME.primaryDeep).fontWeight(FontWeight.Medium);
                Image(CharacterIcon.cinnamoroll).width(16).height(16).borderRadius(8).objectFit(ImageFit.Cover);
              }
              .width('100%')
              .padding({ left: 14, right: 14, top: 10, bottom: 10 })
              .backgroundColor(THEME.purpleSoft)
              .borderRadius(12)
              .onClick(() => {
                if (!this.isRunning && !this.isPaused) {
                  this.showTaskSelector = true;
                }
              });

              if (this.selectedTaskId > 0) {
                Row({ space: 8 }) {
                  Image(CharacterIcon.pudding).width(18).height(18).borderRadius(9).objectFit(ImageFit.Cover);
                  Text(`已关联任务: ${this.selectedTask}`).fontSize(12).fontColor(THEME.success).fontWeight(FontWeight.Medium);
                  Image(CharacterIcon.melody).width(16).height(16).borderRadius(8).objectFit(ImageFit.Cover)
                    .onClick(() => {
                      this.selectedTaskId = 0;
                      this.selectedTask = '';
                    });
                }
                .width('100%')
                .padding({ left: 14, right: 14, top: 8, bottom: 8 })
                .backgroundColor(THEME.greenSoft)
                .borderRadius(10);
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(22)
            .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });

            Column({ space: 10 }) {
              Row({ space: 6 }) {
                Image(CharacterIcon.pochacco).width(20).height(20).borderRadius(10).objectFit(ImageFit.Cover);
                Text('专注时长（分钟）').fontSize(13).fontColor(THEME.textMain).fontWeight(FontWeight.Medium);
              }
              Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
                ForEach(this.PRESETS, (v: number) => {
                  Text(v + '').fontSize(15).fontWeight(FontWeight.Bold)
                    .fontColor(this.selectedDuration === v ? '#FFFFFF' : THEME.textMain)
                    .padding({ left: 12, right: 12, top: 10, bottom: 10 })
                    .backgroundColor(this.selectedDuration === v ? THEME.primaryDeep : THEME.primarySoft)
                    .borderRadius(14)
                    .margin({ bottom: 8 })
                    .animation({ duration: 280, curve: Curve.EaseOut })
                    .onClick(() => this.pickDuration(v));
                }, (v: number) => '' + v);
              }

              Row({ space: 8 }) {
                TextInput({ placeholder: '自定义时长（1-600 分钟）', text: this.customDurationText })
                  .placeholderColor(THEME.textHint).fontSize(14).fontColor(THEME.textMain)
                  .layoutWeight(1).height(44)
                  .backgroundColor(THEME.primaryBg).borderRadius(14).padding({ left: 14, right: 14 })
                  .type(InputType.Number)
                  .onChange((value: string) => { this.customDurationText = value; });

                Row({ space: 6 }) {
                  Image(CharacterIcon.cinnamoroll).width(18).height(18).borderRadius(9).objectFit(ImageFit.Cover);
                  Text('使用').fontSize(14).fontWeight(FontWeight.Bold).fontColor('#FFFFFF');
                }
                .padding({ left: 14, right: 14 }).height(44)
                .backgroundColor(THEME.primaryDeep).borderRadius(14)
                .onClick(() => this.pickCustomDuration());
              }
              .width('100%');

              if (this.selectedDuration > 0 && this.PRESETS.indexOf(this.selectedDuration) < 0) {
                Row() {
                  Image(CharacterIcon.kuromi).width(14).height(14).borderRadius(7).objectFit(ImageFit.Cover);
                  Text(`已选择自定义时长 ${this.selectedDuration} 分钟`).fontSize(11).fontColor(THEME.pinkDeep).margin({ left: 4 });
                }
                .width('100%');
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(22)
            .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });

            Row() {
              Column({ space: 4 }) {
                Text('今日已专注').fontSize(12).fontColor(THEME.textSub);
                Row({ space: 6 }) {
                  Text(`${this.todayFocusTime}`).fontSize(28).fontWeight(FontWeight.Bold).fontColor(THEME.primaryDeep);
                  Text('分钟').fontSize(13).fontColor(THEME.textSub).margin({ bottom: 2 });
                }
              }
              .layoutWeight(1).alignItems(HorizontalAlign.Start);
              Stack() {
                Circle().width(70).height(70).fill(THEME.primarySoft);
                Image(CharacterIcon.melody).width(46).height(46).borderRadius(23).objectFit(ImageFit.Cover);
              }
            }
            .width('100%').padding(16)
            .backgroundColor('#FFFFFF').borderRadius(22)
            .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });

            if (!this.isRunning && !this.isPaused) {
              if (this.selectedDuration <= 0 && this.isCountdown) {
                Row({ space: 8 }) {
                  Image(CharacterIcon.cinnamoroll).width(26).height(26).borderRadius(13).objectFit(ImageFit.Cover);
                  Text('请先选择专注时长').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#FFFFFF');
                }
                .width('100%').height(54).justifyContent(FlexAlign.Center)
                .backgroundColor('#B8D4F0').borderRadius(27);
              } else {
                Row({ space: 8 }) {
                  Image(CharacterIcon.cinnamoroll).width(26).height(26).borderRadius(13).objectFit(ImageFit.Cover);
                  Text(`开始 ${this.selectedDuration} 分钟专注`).fontSize(16).fontWeight(FontWeight.Bold).fontColor('#FFFFFF');
                }
                .width('100%').height(54).justifyContent(FlexAlign.Center)
                .backgroundColor(THEME.primaryDeep).borderRadius(27)
                .shadow({ radius: 10, color: '#A7D8FF', offsetX: 0, offsetY: 4 })
                .onClick(() => this.startFocus());
              }
            } else if (this.isRunning) {
              Row({ space: 10 }) {
                Button('暂停').layoutWeight(1).height(52)
                  .backgroundColor(THEME.warning).fontColor('#FFFFFF').fontSize(15).fontWeight(FontWeight.Bold).borderRadius(26)
                  .onClick(() => this.pauseFocus());
                Button('结束').layoutWeight(1).height(52)
                  .backgroundColor(THEME.pinkDeep).fontColor('#FFFFFF').fontSize(15).fontWeight(FontWeight.Bold).borderRadius(26)
                  .onClick(() => this.stopFocus());
              }
            } else {
              Row({ space: 10 }) {
                Button('继续专注').layoutWeight(1).height(52)
                  .backgroundColor(THEME.success).fontColor('#FFFFFF').fontSize(15).fontWeight(FontWeight.Bold).borderRadius(26)
                  .onClick(() => this.startFocus());
                Button('放弃').layoutWeight(1).height(52)
                  .backgroundColor('#FFF0F4').fontColor(THEME.pinkDeep).fontSize(15).fontWeight(FontWeight.Bold).borderRadius(26)
                  .onClick(() => this.stopFocus());
              }
            }

            Blank().height(16);
          }
          .width('100%').padding(16);
        }
        .layoutWeight(1).scrollBar(BarState.Off);

        BottomBar({ currentPath: $currentPath });
      }
      .width('100%').height('100%').backgroundColor(getThemeBgColor(this.themeBgKey || this.globalData.characterKey));

      if (this.showTaskSelector) {
        Column() {
          Column({ space: 12 }) {
            Row({ space: 8 }) {
              Image(CharacterIcon.kuromi).width(24).height(24).borderRadius(12).objectFit(ImageFit.Cover);
              Text('选择关联任务').fontSize(18).fontWeight(FontWeight.Bold).fontColor(THEME.textMain);
              Blank();
              Image(CharacterIcon.pochacco).width(20).height(20).borderRadius(10).objectFit(ImageFit.Cover)
                .onClick(() => { this.showTaskSelector = false; });
            }

            Scroll() {
              Column({ space: 8 }) {
                ForEach(this.getPendingTasks(), (task: TaskItem) => {
                  Row({ space: 12 }) {
                    Stack() {
                      Circle().width(32).height(32).fill(getCharacterColorSoft(task.characterKey));
                      Image(iconByKey(task.characterKey)).width(22).height(22).borderRadius(11).objectFit(ImageFit.Cover);
                    }
                    Text(task.content).fontSize(14).fontColor(THEME.textMain).fontWeight(FontWeight.Medium).layoutWeight(1);
                    Text(`${task.duration || 25}分钟`).fontSize(12).fontColor(THEME.textSub);
                    if (this.selectedTaskId === task.id) {
                      Circle().width(24).height(24).fill(THEME.success)
                        .overlay(this.buildCheckIcon);
                    }
                  }
                  .width('100%')
                  .padding({ left: 14, right: 14, top: 12, bottom: 12 })
                  .backgroundColor(this.selectedTaskId === task.id ? THEME.greenSoft : THEME.primaryBg)
                  .borderRadius(14)
                  .onClick(() => {
                    this.selectedTaskId = task.id;
                    this.selectedTask = task.content;
                    this.showTaskSelector = false;
                    try { promptAction.showToast({ message: '已关联任务', duration: 1200 }); } catch (e) { /* noop */ }
                  });
                }, (task: TaskItem) => '' + task.id);

                if (this.getPendingTasks().length === 0) {
                  Column({ space: 8 }) {
                    Image(CharacterIcon.cinnamoroll).width(60).height(60).borderRadius(30).objectFit(ImageFit.Cover);
                    Text('暂无待完成任务').fontSize(13).fontColor(THEME.textSub);
                  }
                  .width('100%')
                  .padding(24)
                  .alignItems(HorizontalAlign.Center);
                }
              }
              .width('100%')
              .padding(8);
            }
            .layoutWeight(1)
            .scrollBar(BarState.Off);
          }
          .width('86%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(20)
          .shadow({ radius: 12, color: 'rgba(148, 173, 198, 0.25)', offsetX: 0, offsetY: 6 });
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor('rgba(43, 73, 103, 0.45)')
        .onClick(() => { this.showTaskSelector = false; });
      }
    }
  }
}
