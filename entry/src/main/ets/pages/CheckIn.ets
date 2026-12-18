import { router, promptAction } from '@kit.ArkUI';
import { THEME, CharacterIcon, getCharacterColor, getCharacterColorSoft, randomCharacterKey, getThemeBgColor } from '../common/ThemeStyles';
import { GlobalData, CheckInItem, getGlobal, setGlobal, formatDate } from '../store/GlobalStore';
import { todayKey, collectCheckDates } from '../common/DateUtils';
import { CinnamorollTitle } from '../components/CinnamorollTitle';
import { BottomBar } from '../components/BottomBar';
import {
  fetchCheckInItems,
  fetchCheckInRecords,
  createCheckInItem,
  doCheckIn,
  deleteCheckInItem as apiDeleteCheckIn,
  checkInItemToLocal
} from '../network/ApiService';
import { HttpResponse } from '../network/HttpUtil';
import { CheckInItem as ApiCheckInItem, CheckInItemCreateRequest, CheckInRecord } from '../model/ApiTypes';

const CHARACTER_KEYS: string[] = ['cinnamoroll', 'melody', 'kuromi', 'pochacco', 'pudding', 'hellokitty'];

interface CalendarDay {
  day: number;
  isChecked: boolean;
  isToday: boolean;
  isOtherMonth: boolean;
}

function iconByKey(key?: string): Resource {
  switch (key) {
    case 'melody': return CharacterIcon.melody;
    case 'kuromi': return CharacterIcon.kuromi;
    case 'pochacco': return CharacterIcon.pochacco;
    case 'pudding': return CharacterIcon.pudding;
    case 'hellokitty': return CharacterIcon.hellokitty;
    case 'cinnamoroll':return CharacterIcon.cinnamoroll;
    default: return CharacterIcon.cinnamoroll;
  }
}

function computeDateRange(days: number): string {
  const now = new Date();
  const end = new Date();
  end.setDate(end.getDate() + days - 1);
  const pad = (n: number): string => (n < 10 ? '0' + n : '' + n);
  return `${now.getFullYear()}/${now.getMonth() + 1}/${now.getDate()} – ${end.getFullYear()}/${end.getMonth() + 1}/${end.getDate()}`;
}

function isCheckedToday(item: CheckInItem): boolean {
  return Array.isArray(item.checkDates) && item.checkDates.indexOf(todayKey()) >= 0;
}

function getRate(item: CheckInItem): number {
  const days = Array.isArray(item.checkDates) ? item.checkDates.length : (item.days || 0);
  const total = item.targetDays || 1;
  return Math.round((days / total) * 100);
}

function getKeepDay(item: CheckInItem): number {
  return Array.isArray(item.checkDates) ? item.checkDates.length : (item.days || 0);
}

@Entry
@Component
struct CheckIn {
  @StorageLink('globalData') globalData: GlobalData = getGlobal();
  @StorageLink('themeBgKey') themeBgKey: string = 'cinnamoroll';
  @State activeTab: number = 0;
  @State showAddModal: boolean = false;
  @State modalOpacity: number = 0;
  @State modalScale: number = 0.8;
  @State newTitle: string = '';
  @State newDays: number = 30;
  @State currentPath: string = 'pages/CheckIn';
  private tabs: string[] = ['全部', '未打卡', '已打卡'];

  @State showCalendar: boolean = false;
  @State currentYear: number = new Date().getFullYear();
  @State currentMonth: number = new Date().getMonth();
  @State calendarDays: CalendarDay[] = [];
  @State continuousDays: number = 0;

  private buildCalendarDays(): void {
    const year = this.currentYear;
    const month = this.currentMonth;
    const firstDay = new Date(year, month, 1);
    const lastDay = new Date(year, month + 1, 0);
    const startWeekDay = firstDay.getDay();
    const daysInMonth = lastDay.getDate();
    const today = new Date();
    const todayDateKey = todayKey();

    const days: CalendarDay[] = [];

    const prevMonthLastDay = new Date(year, month, 0).getDate();
    for (let i = startWeekDay - 1; i >= 0; i--) {
      const day = prevMonthLastDay - i;
      const calendarDay: CalendarDay = { day, isChecked: false, isToday: false, isOtherMonth: true };
      days.push(calendarDay);
    }

    const checkedDates = new Set<string>();
    const checkList = Array.isArray(this.globalData.checkInList) ? this.globalData.checkInList : [];
    for (let i = 0; i < checkList.length; i++) {
      const dates = collectCheckDates(checkList[i].checkDates);
      for (let j = 0; j < dates.length; j++) {
        checkedDates.add(dates[j]);
      }
    }

    for (let i = 1; i <= daysInMonth; i++) {
      const pad = (n: number): string => (n < 10 ? '0' + n : '' + n);
      const dateKey = `${year}-${pad(month + 1)}-${pad(i)}`;
      const isToday = dateKey === todayDateKey;
      const calendarDay: CalendarDay = {
        day: i,
        isChecked: checkedDates.has(dateKey),
        isToday,
        isOtherMonth: false
      };
      days.push(calendarDay);
    }

    const remaining = 42 - days.length;
    for (let i = 1; i <= remaining; i++) {
      const calendarDay: CalendarDay = { day: i, isChecked: false, isToday: false, isOtherMonth: true };
      days.push(calendarDay);
    }

    this.calendarDays = days;
  }

  private getContinuousDays(): number {
    const checkedDates = new Set<string>();
    const checkList = Array.isArray(this.globalData.checkInList) ? this.globalData.checkInList : [];
    for (let i = 0; i < checkList.length; i++) {
      const dates = collectCheckDates(checkList[i].checkDates);
      for (let j = 0; j < dates.length; j++) {
        checkedDates.add(dates[j]);
      }
    }

    let continuous = 0;
    const today = new Date();
    const pad = (n: number): string => (n < 10 ? '0' + n : '' + n);

    for (let i = 0; i < 365; i++) {
      const d = new Date(today);
      d.setDate(d.getDate() - i);
      const dateKey = `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
      if (checkedDates.has(dateKey)) {
        continuous++;
      } else {
        break;
      }
    }
    return continuous;
  }

  private prevMonth(): void {
    if (this.currentMonth === 0) {
      this.currentYear--;
      this.currentMonth = 11;
    } else {
      this.currentMonth--;
    }
    this.buildCalendarDays();
  }

  private nextMonth(): void {
    if (this.currentMonth === 11) {
      this.currentYear++;
      this.currentMonth = 0;
    } else {
      this.currentMonth++;
    }
    this.buildCalendarDays();
  }

  private reload(): void {
    this.globalData = getGlobal();
  }

  private persist(): void {
    setGlobal(this.globalData);
  }

  aboutToAppear(): void {
    this.loadFromServer();
    this.buildCalendarDays();
    this.continuousDays = this.getContinuousDays();
  }

  loadFromServer(): void {
    fetchCheckInItems().then((itemsResp: HttpResponse<ApiCheckInItem[]>) => {
      const itemsApi = itemsResp.response;
      if (itemsApi === undefined || itemsApi.code !== 0) {
        this.reload();
        return;
      }
      fetchCheckInRecords().then((recordsResp: HttpResponse<CheckInRecord[]>) => {
        const recordsApi = recordsResp.response;
        const dateMap: Map<number, string[]> = new Map<number, string[]>();
        if (recordsApi !== undefined && recordsApi.code === 0 && recordsApi.data !== null && Array.isArray(recordsApi.data)) {
          const recs: CheckInRecord[] = recordsApi.data;
          for (let i = 0; i < recs.length; i++) {
            const rec = recs[i];
            let dates = dateMap.get(rec.itemId);
            if (dates === undefined) {
              dates = [];
            }
            dates.push(rec.checkDate);
            dateMap.set(rec.itemId, dates);
          }
        }
        const localList: CheckInItem[] = [];
        const serverItems: ApiCheckInItem[] | null = itemsApi.data;
        if (serverItems !== null && Array.isArray(serverItems)) {
          for (let j = 0; j < serverItems.length; j++) {
            const si = serverItems[j];
            let checkDates: string[] = [];
            const fromMap = dateMap.get(si.id);
            if (fromMap !== undefined) {
              checkDates = fromMap;
            }
            const localItem = checkInItemToLocal(si, checkDates);
            localItem.dateRange = computeDateRange(localItem.targetDays);
            localList.push(localItem);
          }
        }
        this.globalData.checkInList = localList;
        this.persist();
      }).catch(() => {
        this.reload();
      });
    }).catch(() => {
      this.reload();
    });
  }

  checkIn(item: CheckInItem): void {
    if (isCheckedToday(item)) {
      try { promptAction.showToast({ message: '今天已经打过卡啦~', duration: 1200 }); } catch (e) { /* noop */ }
      return;
    }

    doCheckIn(item.id).then((resp: HttpResponse<CheckInRecord>) => {
      const apiResp = resp.response;
      if (apiResp !== undefined && apiResp.code === 0) {
        if (!Array.isArray(item.checkDates)) {
          item.checkDates = [];
        }
        item.checkDates.push(todayKey());
        item.days = item.checkDates.length;
        this.persist();
        try {
          promptAction.showToast({
            message: apiResp.msg || '打卡成功',
            duration: 1500
          });
        } catch (e) { /* noop */ }
      } else {
        const errorMsg = apiResp !== undefined ? apiResp.msg : '打卡失败';
        try { promptAction.showToast({ message: errorMsg, duration: 1500 }); } catch (e) { /* noop */ }
      }
    }).catch((err: Error) => {
      console.error('CheckIn error: ' + err.message);
      try { promptAction.showToast({ message: '网络异常', duration: 1500 }); } catch (e) { /* noop */ }
    });
  }

  getFilteredList(): CheckInItem[] {
    const list = Array.isArray(this.globalData.checkInList) ? this.globalData.checkInList : [];
    if (this.activeTab === 0) return list;
    if (this.activeTab === 1) return list.filter((it: CheckInItem) => !isCheckedToday(it));
    return list.filter((it: CheckInItem) => isCheckedToday(it));
  }

  addNewCheck(): void {
    const title = this.newTitle.trim();
    if (!title) {
      try { promptAction.showToast({ message: '请输入打卡名称~', duration: 1200 }); } catch (e) { /* noop */ }
      return;
    }

    const requestData = new CheckInItemCreateRequest();
    requestData.title = title;
    requestData.targetDays = this.newDays;
    requestData.characterKey = CHARACTER_KEYS[Math.floor(Math.random() * CHARACTER_KEYS.length)];

    createCheckInItem(requestData).then((resp: HttpResponse<ApiCheckInItem>) => {
      const apiResp = resp.response;
      if (apiResp !== undefined && apiResp.code === 0 && apiResp.data !== null) {
        const serverItem = apiResp.data;
        const now = new Date();
        const item: CheckInItem = {
          id: serverItem.id,
          title: serverItem.title,
          days: 0,
          targetDays: serverItem.targetDays,
          characterKey: serverItem.characterKey,
          createTime: formatDate(now),
          dateRange: computeDateRange(serverItem.targetDays),
          checkDates: []
        };
        if (!Array.isArray(this.globalData.checkInList)) this.globalData.checkInList = [];
        this.globalData.checkInList.unshift(item);
        this.persist();
        this.modalOpacity = 0;
        this.modalScale = 0.8;
        setTimeout(() => {
          this.showAddModal = false;
        }, 300);
        this.newTitle = '';
        this.newDays = 30;
        try { promptAction.showToast({ message: apiResp.msg || '创建成功', duration: 1200 }); } catch (e) { /* noop */ }
      } else {
        const errorMsg = apiResp !== undefined ? apiResp.msg : '创建失败';
        try { promptAction.showToast({ message: errorMsg, duration: 1500 }); } catch (e) { /* noop */ }
      }
    }).catch((err: Error) => {
      console.error('Add checkin error: ' + err.message);
      try { promptAction.showToast({ message: '网络异常', duration: 1500 }); } catch (e) { /* noop */ }
    });
  }

  deleteCheck(id: number): void {
    apiDeleteCheckIn(id).then((resp: HttpResponse<ApiCheckInItem>) => {
      const apiResp = resp.response;
      if (apiResp !== undefined && apiResp.code === 0) {
        if (!Array.isArray(this.globalData.checkInList)) return;
        this.globalData.checkInList = this.globalData.checkInList.filter((it: CheckInItem) => it.id !== id);
        this.persist();
        try { promptAction.showToast({ message: '已删除', duration: 1200 }); } catch (e) { /* noop */ }
      } else {
        const errorMsg = apiResp !== undefined ? apiResp.msg : '删除失败';
        try { promptAction.showToast({ message: errorMsg, duration: 1500 }); } catch (e) { /* noop */ }
      }
    }).catch((err: Error) => {
      console.error('Delete checkin error: ' + err.message);
      try { promptAction.showToast({ message: '网络异常', duration: 1500 }); } catch (e) { /* noop */ }
    });
  }

  // 标签页构建器
  @Builder
  buildTabs() {
    Row({ space: 0 }) {
      ForEach(this.tabs, (tab: string, index: number) => {
        Column() {
          Text(tab)
            .fontSize(15)
            .fontColor(this.activeTab === index ? THEME.primaryDeep : THEME.textSub)
            .fontWeight(this.activeTab === index ? FontWeight.Medium : FontWeight.Regular)

          // 选中指示器
          if (this.activeTab === index) {
            Row()
              .width(24)
              .height(3)
              .backgroundColor(THEME.primaryDeep)
              .borderRadius(2)
              .margin({ top: 8 })
          } else {
            Blank().height(11)
          }
        }
        .layoutWeight(1)
        .padding({ top: 14, bottom: 10 })
        .onClick(() => this.activeTab = index)
      }, (tab: string) => tab)
    }
    .width('100%')
    .backgroundColor(THEME.card)
    .borderRadius(14)
    .shadow({
      radius: 4,
      color: 'rgba(184, 204, 224, 0.15)',
      offsetX: 0,
      offsetY: 2
    })
  }

  // 打卡卡片构建器
  @Builder
  buildCheckCard(item: CheckInItem) {
    Column() {
      Row() {
        // 左侧：表情图片和进度
        Column() {
          Image(iconByKey(item.characterKey))
            .width(40)
            .height(40)
            .objectFit(ImageFit.Contain)

          Text(`${getRate(item)}%`)
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(getCharacterColor(item.characterKey))
            .margin({ top: 4 })
        }
        .width(66)
        .height(66)
        .borderRadius(14)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)

        // 中间：信息区域
        Column() {
          Text(item.title)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(THEME.textMain)

          Text(item.dateRange || '')
            .fontSize(11)
            .fontColor(THEME.textHint)
            .margin({ top: 4 })

          Row({ space: 6 }) {
            Row({ space: 3 }) {
              Text(`共 ${item.targetDays} 天`)
                .fontSize(11)
                .fontColor(THEME.textSub)
            }
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .backgroundColor(THEME.divider)
            .borderRadius(8)

            Row({ space: 3 }) {
              Text(`已坚持 ${getKeepDay(item)} 天`)
                .fontSize(11)
                .fontColor(getCharacterColor(item.characterKey))
            }
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .backgroundColor(getCharacterColorSoft(item.characterKey))
            .borderRadius(8)
          }
          .margin({ top: 8 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 12 })

        // 右侧：操作按钮
        Column() {
          if (isCheckedToday(item)) {
            Column() {
              Image(iconByKey('pudding'))
                .width(36)
                .height(36)
                .objectFit(ImageFit.Contain)
              Text('已打卡')
                .fontSize(10)
                .fontColor(THEME.success)
                .margin({ top: 3 })
            }
            .width(48)
            .alignItems(HorizontalAlign.Center)
          } else {
            Button('打卡')
              .width(52)
              .height(52)
              .fontSize(18)
              .fontColor('#FFFFFF')
              .backgroundColor(getCharacterColor(item.characterKey))
              .borderRadius(26)
              .shadow({
                radius: 6,
                color: getCharacterColor(item.characterKey) + '40',
                offsetX: 0,
                offsetY: 3
              })
              .onClick(() => this.checkIn(item))
          }
        }
        .margin({ right: 4 })
      }
      .width('100%')

      // 进度条
      Column() {
        Row() {
          Text('完成进度')
            .fontSize(11)
            .fontColor(THEME.textSub)

          Blank()

          Text(`${getRate(item)}%`)
            .fontSize(11)
            .fontColor(getCharacterColor(item.characterKey))
            .fontWeight(FontWeight.Medium)
        }
        .width('100%')
        .margin({ bottom: 6 })

        Row() {
          Row()
            .width(`${Math.min(100, getRate(item))}%`)
            .height(6)
            .backgroundColor(getCharacterColor(item.characterKey))
            .borderRadius(3)

          Blank()
        }
        .width('100%')
        .height(6)
        .backgroundColor(THEME.divider)
        .borderRadius(3)
      }
      .width('100%')
      .margin({ top: 12 })
    }
    .width('100%')
    .padding(14)
    .backgroundColor(THEME.card)
    .borderRadius(14)
    .margin({ bottom: 12 })
    .shadow({
      radius: 4,
      color: 'rgba(208, 218, 228, 0.2)',
      offsetX: 0,
      offsetY: 2
    })
    .gesture(
      LongPressGesture({ repeat: false })
        .onAction(() => {
          try {
            promptAction.showDialog({
              title: '删除打卡',
              message: `确定要删除「${item.title}」吗？`,
              buttons: [
                { text: '取消', color: THEME.textSub },
                { text: '删除', color: THEME.error }
              ]
            }).then((result) => {
              if (result.index === 1) {
                this.deleteCheck(item.id);
              }
            });
          } catch (e) { /* noop */ }
        })
    )
  }

  @Builder
  buildCalendarDay(d: CalendarDay) {
    Stack({ alignContent: Alignment.Center }) {
      if (d.isChecked) {
        Circle().width(28).height(28).fill(THEME.success);
      }
      if (d.isToday) {
        Circle().width(32).height(32).fill(THEME.primarySoft).border({ width: 2, color: THEME.primaryDeep });
      }
      Text(`${d.day}`)
        .fontSize(d.isOtherMonth ? 10 : 13)
        .fontColor(d.isOtherMonth ? THEME.textHint : (d.isChecked ? '#FFFFFF' : THEME.textMain))
        .fontWeight(d.isToday ? FontWeight.Bold : FontWeight.Medium);
    }
    .width('14.28%')
    .aspectRatio(1);
  }

  // 新建弹窗构建器
  @Builder
  buildAddModal() {
    Column() {
      // 弹窗头部
      Column() {
        Image(iconByKey('pudding'))
          .width(60)
          .height(60)
          .objectFit(ImageFit.Contain)
          .margin({ bottom: 12 })

        Text('新建打卡')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(THEME.textMain)
          .margin({ bottom: 6 })

        Text('设定一个小目标，每天坚持打卡吧~')
          .fontSize(13)
          .fontColor(THEME.textSub)
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      .margin({ bottom: 24 })

      // 打卡名称输入
      Column({ space: 8 }) {
        Text('打卡名称')
          .fontSize(14)
          .fontColor(THEME.textMain)
          .fontWeight(FontWeight.Medium)

        TextInput({ placeholder: '例如：早起打卡', text: this.newTitle })
          .width('100%')
          .height(48)
          .fontSize(15)
          .backgroundColor(THEME.divider)
          .borderRadius(12)
          .padding({ left: 16, right: 16 })
          .placeholderColor(THEME.textHint)
          .onChange((val: string) => this.newTitle = val)
      }
      .width('100%')
      .margin({ bottom: 20 })

      // 打卡天数选择
      Column({ space: 8 }) {
        Text('打卡天数')
          .fontSize(14)
          .fontColor(THEME.textMain)
          .fontWeight(FontWeight.Medium)

        Row({ space: 8 }) {
          ForEach([7, 14, 21, 30, 60, 90], (day: number) => {
            Column() {
              Text(`${day}`)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.newDays === day ? '#FFFFFF' : THEME.textMain)

              Text('天')
                .fontSize(10)
                .fontColor(this.newDays === day ? '#FFFFFF' : THEME.textSub)
                .margin({ top: 2 })
            }
            .width(46)
            .height(52)
            .backgroundColor(this.newDays === day ? THEME.yellow : THEME.divider)
            .borderRadius(12)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .onClick(() => this.newDays = day)
          }, (day: number) => '' + day)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
      }
      .width('100%')
      .margin({ bottom: 24 })

      // 按钮组
      Row({ space: 12 }) {
        Button('取消')
          .layoutWeight(1)
          .height(48)
          .fontSize(16)
          .fontColor(THEME.textSub)
          .backgroundColor(THEME.divider)
          .borderRadius(14)
          .onClick(() => {
            this.modalOpacity = 0;
            this.modalScale = 0.8;
            setTimeout(() => {
              this.showAddModal = false;
              this.newTitle = '';
              this.newDays = 30;
            }, 300);
          })

        Button('创建打卡')
          .layoutWeight(1)
          .height(48)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .backgroundColor(THEME.yellow)
          .borderRadius(14)
          .shadow({
            radius: 6,
            color: 'rgba(105, 178, 252, 0.4)',
            offsetX: 0,
            offsetY: 3
          })
          .onClick(() => this.addNewCheck())
      }
      .width('100%')
    }
    .width('86%')
    .padding(28)
    .backgroundColor(THEME.card)
    .borderRadius(20)
    .shadow({
      radius: 20,
      color: 'rgba(148, 173, 198, 0.25)',
      offsetX: 0,
      offsetY: 8
    })
  }

  build() {
    Stack() {
      // 主内容区
      Column() {
        // 标题
        CinnamorollTitle({ 
          title: '打卡记录', 
          subtitle: '坚持每一天，遇见更好的自己',
          icon: iconByKey(this.globalData.characterKey),
          characterKey: this.globalData.characterKey
        }).margin({ left: 16, right: 16, top: 16 })
        // 日历入口卡片
        Column() {
          Row() {
            Column({ space: 6 }) {
              Row({ space: 8 }) {
                Image(CharacterIcon.pudding).width(24).height(24).borderRadius(12).objectFit(ImageFit.Cover);
                Text('打卡日历').fontSize(15).fontWeight(FontWeight.Bold).fontColor(THEME.textMain);
              }
              Text(`连续打卡 ${this.continuousDays} 天`).fontSize(12).fontColor(THEME.textSub);
            }.layoutWeight(1).alignItems(HorizontalAlign.Start);
            Row({ space: 4 }) {
              Text('查看日历').fontSize(13).fontColor(THEME.primaryDeep);
              Image(CharacterIcon.melody).width(16).height(16).borderRadius(8).objectFit(ImageFit.Cover);
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(18)
          .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 })
          .onClick(() => {
            this.showCalendar = true;
            this.buildCalendarDays();
            this.continuousDays = this.getContinuousDays();
          });
        }
        .padding({ left: 20, right: 20 })
        .margin({ top: 16 })

        // 标签页
        Column() {
          this.buildTabs()
        }
        .padding({ left: 20, right: 20 })
        .margin({ top: 16 })

        // 列表区域
        Scroll() {
          Column() {
            if (this.getFilteredList().length === 0) {
              // 空状态
              Column() {
                Image(iconByKey('cinnamoroll'))
                  .width(140)
                  .height(140)
                  .objectFit(ImageFit.Contain)
                  .margin({ bottom: 16 })

                Text('还没有打卡记录')
                  .fontSize(16)
                  .fontColor(THEME.textSub)
                  .fontWeight(FontWeight.Medium)

                Text('点击右下角 + 创建一个吧~')
                  .fontSize(13)
                  .fontColor(THEME.textHint)
                  .margin({ top: 6 })
              }
              .width('100%')
              .padding(60)
              .alignItems(HorizontalAlign.Center)
            } else {
              ForEach(this.getFilteredList(), (item: CheckInItem) => {
                this.buildCheckCard(item)
              }, (item: CheckInItem) => '' + item.id)
            }

            Blank().height(84)
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 16 })
        }
        .layoutWeight(1)
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)

        // 底部导航
        BottomBar({ currentPath: $currentPath })
      }
      .width('100%')
      .height('100%')

      // 新建弹窗
      if (this.showAddModal) {
        Column() {
          Column() {
            this.buildAddModal()
          }
          .scale({ x: this.modalScale, y: this.modalScale })
          .opacity(this.modalOpacity)
          .animation({ duration: 300, curve: Curve.EaseOut })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor(this.modalOpacity === 1 ? 'rgba(43, 73, 103, 0.45)' : 'rgba(43, 73, 103, 0)')
        .animation({ duration: 300, curve: Curve.EaseOut })
        .onClick(() => {
          this.modalOpacity = 0;
          this.modalScale = 0.8;
          setTimeout(() => {
            this.showAddModal = false;
          }, 300);
        })
      }

      // 日历弹窗
      if (this.showCalendar) {
        Column() {
          Column({ space: 16 }) {
            Row({ space: 12 }) {
              Image(CharacterIcon.melody).width(24).height(24).borderRadius(12).objectFit(ImageFit.Cover);
              Text('打卡日历').fontSize(18).fontWeight(FontWeight.Bold).fontColor(THEME.textMain);
              Blank();
              Image(CharacterIcon.pochacco).width(20).height(20).borderRadius(10).objectFit(ImageFit.Cover)
                .onClick(() => { this.showCalendar = false; });
            }

            Text(`连续打卡 ${this.continuousDays} 天`).fontSize(13).fontColor(THEME.success).fontWeight(FontWeight.Medium);

            Row({ space: 16 }) {
              Image(CharacterIcon.cinnamoroll).width(28).height(28).borderRadius(14).objectFit(ImageFit.Cover)
                .onClick(() => this.prevMonth());
              Text(`${this.currentYear}年 ${this.currentMonth + 1}月`).fontSize(16).fontWeight(FontWeight.Bold).fontColor(THEME.textMain);
              Image(CharacterIcon.cinnamoroll).width(28).height(28).borderRadius(14).objectFit(ImageFit.Cover)
                .onClick(() => this.nextMonth());
            }

            Row() {
              ForEach(['日', '一', '二', '三', '四', '五', '六'], (day: string) => {
                Text(day).fontSize(12).fontColor(THEME.textSub).fontWeight(FontWeight.Medium);
              }, (day: string) => day)
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceAround);

            Column({ space: 4 }) {
              Row() {
                ForEach(this.calendarDays.slice(0, 7), (d: CalendarDay) => {
                  this.buildCalendarDay(d);
                }, (d: CalendarDay) => 'w1-' + d.day);
              }
              .width('100%');

              Row() {
                ForEach(this.calendarDays.slice(7, 14), (d: CalendarDay) => {
                  this.buildCalendarDay(d);
                }, (d: CalendarDay) => 'w2-' + d.day);
              }
              .width('100%');

              Row() {
                ForEach(this.calendarDays.slice(14, 21), (d: CalendarDay) => {
                  this.buildCalendarDay(d);
                }, (d: CalendarDay) => 'w3-' + d.day);
              }
              .width('100%');

              Row() {
                ForEach(this.calendarDays.slice(21, 28), (d: CalendarDay) => {
                  this.buildCalendarDay(d);
                }, (d: CalendarDay) => 'w4-' + d.day);
              }
              .width('100%');

              Row() {
                ForEach(this.calendarDays.slice(28, 35), (d: CalendarDay) => {
                  this.buildCalendarDay(d);
                }, (d: CalendarDay) => 'w5-' + d.day);
              }
              .width('100%');

              Row() {
                ForEach(this.calendarDays.slice(35, 42), (d: CalendarDay) => {
                  this.buildCalendarDay(d);
                }, (d: CalendarDay) => 'w6-' + d.day);
              }
              .width('100%');
            }
          }
          .width('90%')
          .padding(20)
          .backgroundColor('#FFFFFF')
          .borderRadius(20)
          .shadow({ radius: 12, color: 'rgba(148, 173, 198, 0.25)', offsetX: 0, offsetY: 6 });
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor('rgba(43, 73, 103, 0.45)')
        .onClick(() => { this.showCalendar = false; });
      }

      // 浮动添加按钮
      Button() {
        Image(iconByKey('pudding'))
          .width(50)
          .height(50)
          .objectFit(ImageFit.Contain)
      }
      .width(56)
      .height(56)
      .backgroundColor(Color.Transparent)
      .borderRadius(28)
      .shadow({
        radius: 8,
        color: 'rgba(81, 153, 235, 0.5)',
        offsetX: 0,
        offsetY: 4
      })
      .position({ right: 24, bottom: 112 })
      .onClick(() => {
        this.showAddModal = true;
        setTimeout(() => {
          this.modalOpacity = 1;
          this.modalScale = 1;
        }, 10);
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(getThemeBgColor(this.themeBgKey || this.globalData.characterKey))
  }
}