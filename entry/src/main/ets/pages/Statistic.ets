// 数据统计页 - 统计任务 / 打卡 / 专注三类数据
import { router } from '@kit.ArkUI';
import { THEME, CharacterIcon, getCharacterColor, getThemeBgColor } from '../common/ThemeStyles';
import { GlobalData, TaskItem, FocusRecord, CheckInItem, getGlobal, setGlobal } from '../store/GlobalStore';
import { BottomBar } from '../components/BottomBar';
import { CinnamorollTitle } from '../components/CinnamorollTitle';
import { fetchStatistics, fetchFocusRecords, focusRecordToLocal } from '../network/ApiService';
import { HttpResponse } from '../network/HttpUtil';
import { Statistics, FocusRecord as ApiFocusRecord } from '../model/ApiTypes';
import { todayKey, collectCheckDates } from '../common/DateUtils';

interface WeekBar {
  label: string;
  value: number;
  color: string;
}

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
struct Statistic {
  @State currentPath: string = 'pages/Statistic';
  @StorageLink('globalData') globalData: GlobalData = getGlobal();
  @StorageLink('themeBgKey') themeBgKey: string = 'cinnamoroll';

  // —— 任务 ——
  @State totalTasks: number = 0;
  @State doneTasks: number = 0;
  @State pendingTasks: number = 0;
  @State taskRate: string = '0%';

  // —— 打卡 ——
  @State totalCheckIns: number = 0;
  @State totalCheckDays: number = 0;
  @State todayCheckIns: number = 0;

  // —— 专注 ——
  @State focusTotalMin: number = 0;
  @State focusCount: number = 0;
  @State focusWeekMin: number = 0;

  // —— 周柱状图 ——
  @State weekBars: WeekBar[] = [];

  private refreshNumbers(): void {
    const g = getGlobal();
    this.globalData = g;

    // —— 任务统计 ——
    const tasks: TaskItem[] = Array.isArray(g.taskList) ? g.taskList : [];
    this.totalTasks = tasks.length;
    this.doneTasks = tasks.filter((t: TaskItem) => t && t.isFinish).length;
    this.pendingTasks = this.totalTasks - this.doneTasks;
    this.taskRate = this.totalTasks > 0 ? Math.floor((this.doneTasks / this.totalTasks) * 100) + '%' : '0%';

    // —— 打卡统计 ——
    const checks: CheckInItem[] = Array.isArray(g.checkInList) ? g.checkInList : [];
    this.totalCheckIns = checks.length;
    const allDateSet: Set<string> = new Set();
    const tKey = todayKey();
    this.todayCheckIns = 0;
    for (let i = 0; i < checks.length; i++) {
      const it = checks[i];
      if (!it) continue;
      const dates = collectCheckDates(it.checkDates);
      if (dates.length > 0) {
        for (let k = 0; k < dates.length; k++) allDateSet.add(dates[k]);
        if (dates.indexOf(tKey) >= 0) this.todayCheckIns++;
      } else if (typeof it.days === 'number') {
        // 向后兼容：只有 days 总数，无法知道日期
        // 把这些天数都累加到累计天数，但不影响“今日打卡数”
      }
    }
    // 累计打卡天数 = 所有打卡项的独立去重日期数 + 老数据的 days 总和（去重数据不足时兜底）
    let legacyDays = 0;
    for (let i = 0; i < checks.length; i++) {
      const it = checks[i];
      if (!it) continue;
      const dates = collectCheckDates(it.checkDates);
      if (dates.length === 0 && typeof it.days === 'number' && it.days > 0) legacyDays += it.days;
    }
    this.totalCheckDays = allDateSet.size + legacyDays;

    // —— 专注统计 ——
    const recs: FocusRecord[] = Array.isArray(g.focusRecords) ? g.focusRecords : [];
    this.focusCount = recs.length;
    let totalMin = 0;
    for (let i = 0; i < recs.length; i++) {
      totalMin += typeof recs[i].durationMin === 'number' ? recs[i].durationMin : 0;
    }
    this.focusTotalMin = totalMin;

    // 柱状图数据（最近 7 天每日专注分钟数 + 最近 7 天每日打卡次数）
    const bars: WeekBar[] = [];
    const colors: string[] = [THEME.primary, THEME.pink, THEME.yellow, THEME.green, THEME.purple, THEME.warning, THEME.success];
    let weekMin = 0;
    for (let i = 6; i >= 0; i--) {
      const d = new Date();
      d.setDate(d.getDate() - i);
      const label = (d.getMonth() + 1) + '/' + d.getDate();
      const pad = (n: number): string => (n < 10 ? '0' + n : '' + n);
      const dayKey = d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate());
      let min = 0;
      for (let j = 0; j < recs.length; j++) {
        if (recs[j] && recs[j].startTime && recs[j].startTime.indexOf(dayKey) === 0) {
          min += typeof recs[j].durationMin === 'number' ? recs[j].durationMin : 0;
        }
      }
      weekMin += min;
      bars.push({ label: label, value: min, color: colors[6 - i] || THEME.primary });
    }
    this.focusWeekMin = weekMin;
    this.weekBars = bars;
  }

  aboutToAppear(): void {
    this.refreshNumbers();
    this.loadStatisticsFromServer();
  }

  loadStatisticsFromServer(): void {
    fetchStatistics().then((resp: HttpResponse<Statistics>) => {
      const apiResp = resp.response;
      if (apiResp !== undefined && apiResp.code === 0 && apiResp.data !== null) {
        const stats = apiResp.data as Statistics;
        this.totalTasks = stats.totalTasks;
        this.doneTasks = stats.finishedTasks;
        this.pendingTasks = this.totalTasks - this.doneTasks;
        this.taskRate = this.totalTasks > 0
          ? Math.floor(stats.completionRate) + '%'
          : '0%';
        this.focusWeekMin = stats.weeklyFocusMinutes;
      }
    }).catch(() => { /* noop */ });

    fetchFocusRecords().then((resp: HttpResponse<ApiFocusRecord[]>) => {
      const apiResp = resp.response;
      if (apiResp !== undefined && apiResp.code === 0 && apiResp.data !== null) {
        const records = apiResp.data as ApiFocusRecord[];
        if (records.length > 0) {
          const localRecords: FocusRecord[] = [];
          for (let i = 0; i < records.length; i++) {
            localRecords.push(focusRecordToLocal(records[i]));
          }
          this.globalData.focusRecords = localRecords.reverse();
          setGlobal(this.globalData);
          this.refreshNumbers();
        }
      }
    }).catch(() => { /* noop */ });
  }

  private getMaxValue(): number {
    let m = 1;
    for (let i = 0; i < this.weekBars.length; i++) {
      if (this.weekBars[i].value > m) m = this.weekBars[i].value;
    }
    return m;
  }

  build() {
    Column() {
      // 标题栏
      CinnamorollTitle({ 
        title: '数据统计', 
        subtitle: '记录你的每一次进步', 
        showIcon: true, 
        icon: iconByKey(this.globalData.characterKey),
        characterKey: this.globalData.characterKey
      })
        .margin({ left: 16, right: 16, top: 16 });

      Scroll() {
        Column({ space: 12 }) {

          // —— 专注区域 ——
          Column({ space: 10 }) {
            Row() {
              Image(CharacterIcon.cinnamoroll).width(22).height(22).borderRadius(11).objectFit(ImageFit.Cover);
              Text('专注').fontSize(15).fontColor(THEME.textMain).fontWeight(FontWeight.Bold).margin({ left: 8 }).layoutWeight(1);
              Text(`本周 ${this.focusWeekMin} 分钟`).fontSize(11).fontColor(THEME.textHint);
            }

            Row({ space: 10 }) {
              Column({ space: 4 }) {
                Stack() {
                  Circle().width(38).height(38).fill(THEME.primarySoft);
                  Image(CharacterIcon.cinnamoroll).width(24).height(24).borderRadius(12).objectFit(ImageFit.Cover);
                }
                Text(`${this.focusTotalMin}`).fontSize(22).fontWeight(FontWeight.Bold).fontColor(THEME.primaryDeep).margin({ top: 4 });
                Text('累计分钟').fontSize(11).fontColor(THEME.textSub);
              }
              .layoutWeight(1).padding({ top: 14, bottom: 14 })
              .backgroundColor('#FFFFFF').borderRadius(18)
              .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 })
              .alignItems(HorizontalAlign.Center);

              Column({ space: 4 }) {
                Stack() {
                  Circle().width(38).height(38).fill(THEME.pinkSoft);
                  Image(CharacterIcon.kuromi).width(24).height(24).borderRadius(12).objectFit(ImageFit.Cover);
                }
                Text(`${this.focusCount}`).fontSize(22).fontWeight(FontWeight.Bold).fontColor(THEME.pinkDeep).margin({ top: 4 });
                Text('专注次数').fontSize(11).fontColor(THEME.textSub);
              }
              .layoutWeight(1).padding({ top: 14, bottom: 14 })
              .backgroundColor('#FFFFFF').borderRadius(18)
              .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 })
              .alignItems(HorizontalAlign.Center);

              Column({ space: 4 }) {
                Stack() {
                  Circle().width(38).height(38).fill(THEME.green + '33');
                  Image(CharacterIcon.pudding).width(24).height(24).borderRadius(12).objectFit(ImageFit.Cover);
                }
                Text(`${this.focusWeekMin}`).fontSize(22).fontWeight(FontWeight.Bold).fontColor(THEME.success).margin({ top: 4 });
                Text('本周分钟').fontSize(11).fontColor(THEME.textSub);
              }
              .layoutWeight(1).padding({ top: 14, bottom: 14 })
              .backgroundColor('#FFFFFF').borderRadius(18)
              .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 })
              .alignItems(HorizontalAlign.Center);
            }

            // 本周柱状图
            Column({ space: 10 }) {
              Row() {
                Image(CharacterIcon.cinnamoroll).width(20).height(20).borderRadius(10).objectFit(ImageFit.Cover);
                Text('本周每日专注时长').fontSize(13).fontColor(THEME.textMain).fontWeight(FontWeight.Medium).margin({ left: 8 }).layoutWeight(1);
                Text('（分钟）').fontSize(11).fontColor(THEME.textHint);
              }
              Row({ space: 6 }) {
                ForEach(this.weekBars, (b: WeekBar, index: number) => {
                  Column({ space: 6 }) {
                    Text(b.value + '').fontSize(11).fontColor(THEME.textSub);
                    Column() {
                      Blank();
                      Row()
                        .width(24).height(Math.max(8, (b.value / this.getMaxValue()) * 110))
                        .backgroundColor(b.color).borderRadius({ topLeft: 12, topRight: 12, bottomLeft: 4, bottomRight: 4 })
                        .animation({ duration: 800, curve: Curve.EaseOut });
                    }
                    .layoutWeight(1).width('100%').alignItems(HorizontalAlign.Center);
                    Text(b.label).fontSize(11).fontColor(THEME.textHint);
                  }
                  .layoutWeight(1).alignItems(HorizontalAlign.Center);
                }, (b: WeekBar, index: number) => b.label + index);
              }
              .width('100%').height(180);
            }
            .width('100%').padding(12)
            .backgroundColor('#FFFFFF').borderRadius(18)
            .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });
          }
          .width('100%').padding(14)
          .backgroundColor('#FFFFFF').borderRadius(22)
          .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });

          // —— 任务区域 ——
          Column({ space: 10 }) {
            Row() {
              Image(CharacterIcon.d).width(22).height(22).borderRadius(11).objectFit(ImageFit.Cover);
              Text('任务').fontSize(15).fontColor(THEME.textMain).fontWeight(FontWeight.Bold).margin({ left: 8 }).layoutWeight(1);
              Text(`完成率 ${this.taskRate}`).fontSize(11).fontColor(THEME.textHint);
            }

            Row({ space: 10 }) {
              Column({ space: 4 }) {
                Stack() {
                  Circle().width(38).height(38).fill(THEME.greenSoft);
                  Image(CharacterIcon.pochacco).width(24).height(24).borderRadius(12).objectFit(ImageFit.Cover);
                }
                Text(`${this.totalTasks}`).fontSize(22).fontWeight(FontWeight.Bold).fontColor(THEME.textMain).margin({ top: 4 });
                Text('总任务').fontSize(11).fontColor(THEME.textSub);
              }
              .layoutWeight(1).padding({ top: 14, bottom: 14 })
              .backgroundColor('#FFFFFF').borderRadius(18)
              .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 })
              .alignItems(HorizontalAlign.Center);

              Column({ space: 4 }) {
                Stack() {
                  Circle().width(38).height(38).fill(THEME.green + '33');
                  Image(CharacterIcon.pudding).width(24).height(24).borderRadius(12).objectFit(ImageFit.Cover);
                }
                Text(`${this.doneTasks}`).fontSize(22).fontWeight(FontWeight.Bold).fontColor(THEME.success).margin({ top: 4 });
                Text('已完成').fontSize(11).fontColor(THEME.textSub);
              }
              .layoutWeight(1).padding({ top: 14, bottom: 14 })
              .backgroundColor('#FFFFFF').borderRadius(18)
              .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 })
              .alignItems(HorizontalAlign.Center);

              Column({ space: 4 }) {
                Stack() {
                  Circle().width(38).height(38).fill(THEME.pinkSoft);
                  Image(CharacterIcon.melody).width(24).height(24).borderRadius(12).objectFit(ImageFit.Cover);
                }
                Text(`${this.pendingTasks}`).fontSize(22).fontWeight(FontWeight.Bold).fontColor(THEME.pinkDeep).margin({ top: 4 });
                Text('未完成').fontSize(11).fontColor(THEME.textSub);
              }
              .layoutWeight(1).padding({ top: 14, bottom: 14 })
              .backgroundColor('#FFFFFF').borderRadius(18)
              .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 })
              .alignItems(HorizontalAlign.Center);
            }
          }
          .width('100%').padding(14)
          .backgroundColor('#FFFFFF').borderRadius(22)
          .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });

          // —— 打卡区域 ——
          Column({ space: 10 }) {
            Row() {
              Image(CharacterIcon.hellokitty).width(22).height(22).borderRadius(11).objectFit(ImageFit.Cover);
              Text('打卡').fontSize(15).fontColor(THEME.textMain).fontWeight(FontWeight.Bold).margin({ left: 8 }).layoutWeight(1);
              Text(`今日 ${this.todayCheckIns} 项`).fontSize(11).fontColor(THEME.textHint);
            }

            Row({ space: 10 }) {
              Column({ space: 4 }) {
                Stack() {
                  Circle().width(38).height(38).fill(THEME.primarySoft);
                  Image(CharacterIcon.cinnamoroll).width(24).height(24).borderRadius(12).objectFit(ImageFit.Cover);
                }
                Text(`${this.totalCheckIns}`).fontSize(22).fontWeight(FontWeight.Bold).fontColor(THEME.primaryDeep).margin({ top: 4 });
                Text('打卡项目').fontSize(11).fontColor(THEME.textSub);
              }
              .layoutWeight(1).padding({ top: 14, bottom: 14 })
              .backgroundColor('#FFFFFF').borderRadius(18)
              .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 })
              .alignItems(HorizontalAlign.Center);

              Column({ space: 4 }) {
                Stack() {
                  Circle().width(38).height(38).fill(THEME.green + '33');
                  Image(CharacterIcon.pudding).width(24).height(24).borderRadius(12).objectFit(ImageFit.Cover);
                }
                Text(`${this.totalCheckDays}`).fontSize(22).fontWeight(FontWeight.Bold).fontColor(THEME.success).margin({ top: 4 });
                Text('累计天数').fontSize(11).fontColor(THEME.textSub);
              }
              .layoutWeight(1).padding({ top: 14, bottom: 14 })
              .backgroundColor('#FFFFFF').borderRadius(18)
              .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 })
              .alignItems(HorizontalAlign.Center);

              Column({ space: 4 }) {
                Stack() {
                  Circle().width(38).height(38).fill(THEME.pinkSoft);
                  Image(CharacterIcon.melody).width(24).height(24).borderRadius(12).objectFit(ImageFit.Cover);
                }
                Text(`${this.todayCheckIns}`).fontSize(22).fontWeight(FontWeight.Bold).fontColor(THEME.pinkDeep).margin({ top: 4 });
                Text('今日打卡').fontSize(11).fontColor(THEME.textSub);
              }
              .layoutWeight(1).padding({ top: 14, bottom: 14 })
              .backgroundColor('#FFFFFF').borderRadius(18)
              .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 })
              .alignItems(HorizontalAlign.Center);
            }
          }
          .width('100%').padding(14)
          .backgroundColor('#FFFFFF').borderRadius(22)
          .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });

          // —— 最近专注记录 ——
          Column({ space: 10 }) {
            Row() {
              Image(CharacterIcon.kuromi).width(22).height(22).borderRadius(11).objectFit(ImageFit.Cover);
              Text('最近专注记录').fontSize(14).fontColor(THEME.textMain).fontWeight(FontWeight.Medium).margin({ left: 8 }).layoutWeight(1);
              Image(CharacterIcon.hellokitty).width(22).height(22).borderRadius(11).objectFit(ImageFit.Cover);
            }
            if (!this.globalData.focusRecords || this.globalData.focusRecords.length === 0) {
              Column({ space: 8 }) {
                Stack() {
                  Circle().width(80).height(80).fill(THEME.primarySoft);
                  Image(CharacterIcon.cinnamoroll).width(58).height(58).borderRadius(29).objectFit(ImageFit.Cover);
                }
                Text('还没有专注记录哦~').fontSize(13).fontColor(THEME.textSub);
                Text('去专注页开始吧 ♡').fontSize(11).fontColor(THEME.textHint);
              }
              .width('100%').padding(20).alignItems(HorizontalAlign.Center);
            } else {
              Column({ space: 8 }) {
                ForEach(this.globalData.focusRecords.slice(0, 6), (r: FocusRecord) => {
                  Row() {
                    Column({ space: 2 }) {
                      Text(r.durationMin + '').fontSize(22).fontWeight(FontWeight.Bold).fontColor(THEME.primaryDeep);
                      Text('分钟').fontSize(10).fontColor(THEME.textSub);
                    }
                    .width(60).alignItems(HorizontalAlign.Center);

                    Column({ space: 2 }) {
                      Text(r.taskName || '自由专注').fontSize(14).fontColor(THEME.textMain).fontWeight(FontWeight.Medium).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis });
                      Text(r.startTime).fontSize(11).fontColor(THEME.textHint);
                    }
                    .layoutWeight(1).alignItems(HorizontalAlign.Start).margin({ left: 8 });

                    Stack() {
                      Circle().width(32).height(32).fill(THEME.primarySoft);
                      Image(CharacterIcon.melody).width(22).height(22).borderRadius(11).objectFit(ImageFit.Cover);
                    }
                  }
                  .width('100%').padding(12)
                  .backgroundColor(THEME.pinkSoft).borderRadius(16);
                }, (r: FocusRecord) => '' + r.id);
              }
            }
          }
          .width('100%').padding(16)
          .backgroundColor('#FFFFFF').borderRadius(22)
          .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });

          Blank().height(16);
        }
        .width('100%').padding(16);
      }
      .layoutWeight(1).scrollBar(BarState.Off);

      BottomBar({ currentPath: $currentPath });
    }
    .width('100%').height('100%').backgroundColor(getThemeBgColor(this.themeBgKey || this.globalData.characterKey))
  }
}
