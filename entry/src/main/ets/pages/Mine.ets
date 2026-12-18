// 个人中心页
// 状态管理：@State 本地缓存 + aboutToAppear 主动刷新，避免 @StorageLink 的 JSON 对象字段缺失问题
import { router, promptAction } from '@kit.ArkUI';
import { THEME, CharacterIcon, randomCute, getCharacterColorSoft, getThemeBgColor } from '../common/ThemeStyles';
import { BottomBar } from '../components/BottomBar';
import { GlobalData, TaskItem, CheckInItem, getGlobal, clearGlobal, initGlobal, saveGlobal, clearUserData } from '../store/GlobalStore';
import { clearToken } from '../network/HttpUtil';
import { resetUserData } from '../network/ApiService';
import { LocalUtil } from '../store/LocalUtil';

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

// 菜单项：明确类型
interface MenuRow {
  name: string;
  icon: Resource;
  color: string;
  action: () => void;
}

// showDialog 返回对象结构
interface DialogResult {
  index: number;
}

// 给 @State 菜单数组的初始对象用显式类型
function makeEmptyMenu(): MenuRow[] {
  return [];
}

@Entry
@Component
struct Mine {
  @StorageLink('globalData') globalData: GlobalData = getGlobal();
  @StorageLink('themeBgKey') themeBgKey: string = 'cinnamoroll';
  @State currentPath: string = 'pages/Mine';
  @State accountMenu: MenuRow[] = makeEmptyMenu();
  @State appMenu: MenuRow[] = makeEmptyMenu();
  @State dataMenu: MenuRow[] = makeEmptyMenu();

  @State totalTasks: number = 0;
  @State doneTasks: number = 0;
  @State totalCheckIn: number = 0;
  @State totalFocusMin: number = 0;
  @State userName: string = '玉桂狗爱好者';

  private refreshNumbers(): void {
    const g = getGlobal();
    const tasks = Array.isArray(g.taskList) ? g.taskList : [];
    this.totalTasks = tasks.length;
    this.doneTasks = tasks.filter((t: TaskItem) => t && t.isFinish).length;
    this.totalCheckIn = Array.isArray(g.checkInList) ? g.checkInList.length : 0;
    this.totalFocusMin = typeof g.focusTotalMin === 'number' ? g.focusTotalMin : 0;
    this.userName = (g.userName && g.userName.length > 0) ? g.userName : '玉桂狗爱好者';
  }

  aboutToAppear(): void {
    this.refreshNumbers();
    this.accountMenu = [
      { name: '编辑个人资料', icon: CharacterIcon.a, color: THEME.pink,
        action: (): void => { router.pushUrl({ url: 'pages/EditProfile' }); } },
      { name: '修改密码', icon: CharacterIcon.kuromi, color: THEME.purpleSoft,
        action: (): void => { router.pushUrl({ url: 'pages/ChangePassword' }); } }
    ];
    this.appMenu = [
      { name: '主题颜色', icon: CharacterIcon.pochacco, color: THEME.green + '33',
        action: (): void => { router.pushUrl({ url: 'pages/ThemeColor' }); } },
      { name: '关于我们', icon: CharacterIcon.melody, color: THEME.pinkSoft,
        action: (): void => { try { promptAction.showToast({ message: 'v1.0.0 专注与你同行', duration: 1500 }); } catch (e) { /* noop */ } } }
    ];
    this.dataMenu = [
      { name: '备份我的数据', icon: CharacterIcon.kuromi, color: THEME.purpleSoft,
        action: (): void => { saveGlobal(); try { promptAction.showToast({ message: '已备份 ♡', duration: 1200 }); } catch (e) { /* noop */ } } },
      { name: '清空所有数据', icon: CharacterIcon.pochacco, color: THEME.yellowSoft + '22',
        action: (): void => { this.onClearAll(); } }
    ];
  }

  onClearAll(): void {
    try {
      promptAction.showDialog({
        title: '清空所有数据',
        message: '确定要清空任务、专注记录与打卡吗？此操作不可恢复。',
        buttons: [
          { text: '取消', color: THEME.textSub },
          { text: '确定', color: THEME.pinkDeep }
        ]
      }).then((result: DialogResult) => {
        if (result && result.index === 1) {
          resetUserData().then((resp) => {
            if (resp.response.code === 0) {
              clearUserData();
              this.refreshNumbers();
              try { promptAction.showToast({ message: randomCute() + ' 已重置', duration: 1200 }); } catch (e) { /* noop */ }
            } else {
              try { promptAction.showToast({ message: '重置失败：' + resp.response.msg, duration: 1500 }); } catch (e) { /* noop */ }
            }
          }).catch(() => {
            try { promptAction.showToast({ message: '网络异常，重置失败', duration: 1500 }); } catch (e) { /* noop */ }
          });
        }
      });
    } catch (e) { /* noop */ }
  }

  onLogout(): void {
    // 只清除 token，数据保留在用户独立的存储中
    clearToken();
    LocalUtil.clearCurrentUserId();
    clearGlobal();
    router.replaceUrl({ url: 'pages/Login' });
  }

  @Builder
  buildProfile() {
    Row() {
      Stack() {
        Circle().width(92).height(92).fill('#FFFFFF').shadow({ radius: 10, color: getCharacterColorSoft(this.globalData.characterKey), offsetX: 0, offsetY: 3 });
        Image(iconByKey(this.globalData.characterKey)).width(74).height(74).borderRadius(37).objectFit(ImageFit.Cover);
      }.margin({ right: 14 });

      Column({ space: 4 }) {
        Row({ space: 6 }) {
          Text(this.userName).fontSize(20).fontWeight(FontWeight.Bold).fontColor(THEME.textMain).layoutWeight(1);
        }.width('100%');

        Text('今天也要开心地做事情呀~').fontSize(12).fontColor(THEME.textSub);

        Row({ space: 6 }) {
          Image(CharacterIcon.melody).width(18).height(18).borderRadius(9).objectFit(ImageFit.Cover);
          Image(CharacterIcon.kuromi).width(18).height(18).borderRadius(9).objectFit(ImageFit.Cover);
          Image(CharacterIcon.pochacco).width(18).height(18).borderRadius(9).objectFit(ImageFit.Cover);
          Image(CharacterIcon.pudding).width(18).height(18).borderRadius(9).objectFit(ImageFit.Cover);
          Image(CharacterIcon.hellokitty).width(18).height(18).borderRadius(9).objectFit(ImageFit.Cover);
          // Text('三丽鸥家族').fontSize(11).fontColor(THEME.textHint).margin({ left: 4 });
        }.margin({ top: 6 });
      }.layoutWeight(1).alignItems(HorizontalAlign.Start);
    }
    .width('100%').padding(20).backgroundColor('#FFFFFF').borderRadius(22)
    .shadow({ radius: 6, color: '#FFE4F1', offsetX: 0, offsetY: 3 });
  }

  @Builder
  buildStatsRow() {
    Row({ space: 10 }) {
      Column({ space: 4 }) {
        Stack() {
          // Circle().width(38).height(38).fill(getCharacterColorSoft(this.globalData.characterKey));
          Circle().width(38).height(38).fill(THEME.primarySoft);
          // Image(iconByKey(this.globalData.characterKey)).width(24).height(24).borderRadius(12).objectFit(ImageFit.Cover);
          Image(CharacterIcon.cinnamoroll).width(24).height(24).borderRadius(12).objectFit(ImageFit.Cover);
        }
        Text(`${this.totalTasks}`).fontSize(22).fontWeight(FontWeight.Bold).fontColor(THEME.primaryDeep).margin({ top: 2 });
        Text('总任务').fontSize(11).fontColor(THEME.textSub);
      }.layoutWeight(1).padding({ top: 16, bottom: 16 }).backgroundColor('#FFFFFF').borderRadius(18)
       .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 }).alignItems(HorizontalAlign.Center);

      Column({ space: 4 }) {
        Stack() {
          Circle().width(38).height(38).fill(THEME.pinkSoft);
          Image(CharacterIcon.melody).width(24).height(24).borderRadius(12).objectFit(ImageFit.Cover);
        }
        Text(`${this.doneTasks}`).fontSize(22).fontWeight(FontWeight.Bold).fontColor(THEME.pinkDeep).margin({ top: 2 });
        Text('已完成').fontSize(11).fontColor(THEME.textSub);
      }.layoutWeight(1).padding({ top: 16, bottom: 16 }).backgroundColor('#FFFFFF').borderRadius(18)
       .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 }).alignItems(HorizontalAlign.Center);

      Column({ space: 4 }) {
        Stack() {
          Circle().width(38).height(38).fill(THEME.purpleSoft);
          Image(CharacterIcon.kuromi).width(24).height(24).borderRadius(12).objectFit(ImageFit.Cover);
        }
        Text(`${this.totalCheckIn}`).fontSize(22).fontWeight(FontWeight.Bold).fontColor(THEME.textMain).margin({ top: 2 });
        Text('打卡项').fontSize(11).fontColor(THEME.textSub);
      }.layoutWeight(1).padding({ top: 16, bottom: 16 }).backgroundColor('#FFFFFF').borderRadius(18)
       .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 }).alignItems(HorizontalAlign.Center);

      Column({ space: 4 }) {
        Stack() {
          Circle().width(38).height(38).fill(THEME.yellow + '44');
          Image(CharacterIcon.pudding).width(24).height(24).borderRadius(12).objectFit(ImageFit.Cover);
        }
        Text(`${this.totalFocusMin}`).fontSize(22).fontWeight(FontWeight.Bold).fontColor(THEME.warning).margin({ top: 2 });
        Text('专注分').fontSize(11).fontColor(THEME.textSub);
      }.layoutWeight(1).padding({ top: 16, bottom: 16 }).backgroundColor('#FFFFFF').borderRadius(18)
       .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 }).alignItems(HorizontalAlign.Center);
    }.width('100%');
  }

  @Builder
  buildMenuGroup(title: string, items: MenuRow[]) {
    Column({ space: 0 }) {
      Row() { Text(title).fontSize(13).fontColor(THEME.textSub).margin({ bottom: 8 }); }.width('100%');

      Column({ space: 0 }) {
        ForEach(items, (it: MenuRow, idx: number) => {
          Row() {
            Stack() {
              Circle().width(38).height(38).fill('#FFFFFF');
              Image(it.icon).width(26).height(26).borderRadius(13).objectFit(ImageFit.Cover);
            }.margin({ right: 12 });
            Text(it.name).fontSize(15).fontColor(THEME.textMain).layoutWeight(1);
            Image(CharacterIcon.melody).width(14).height(14).borderRadius(7).objectFit(ImageFit.Cover);
          }
          .width('100%').padding({ left: 14, right: 14, top: 12, bottom: 12 })
          .onClick(() => { it.action(); });

          if (idx < items.length - 1) {
            Row().width('100%').height(0.8).backgroundColor(THEME.primarySoft).margin({ left: 64 });
          }
        }, (it: MenuRow) => it.name);
      }
      .width('100%').backgroundColor('#FFFFFF').borderRadius(20)
      .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });
    }
  }

  @Builder
  buildBigButton(text: string, bg: string, fg: string, icon: Resource, action: () => void) {
    Row() {
      Image(icon).width(22).height(22).borderRadius(11).objectFit(ImageFit.Cover);
      Text(text).fontSize(15).fontWeight(FontWeight.Bold).fontColor(fg).margin({ left: 6 });
    }
    .width('100%').height(50).justifyContent(FlexAlign.Center).backgroundColor(bg).borderRadius(20)
    .shadow({ radius: 4, color: '#FFE4F1', offsetX: 0, offsetY: 2 })
    .onClick(() => { action(); });
  }

  build() {
    Column() {
      // 标题
      Row() {
        Column({ space: 2 }) {
          Text('个人中心').fontSize(22).fontWeight(FontWeight.Bold).fontColor(THEME.textMain);
          Text('管理你的账户和偏好').fontSize(12).fontColor(THEME.textSub);
        }.layoutWeight(1).alignItems(HorizontalAlign.Start);

        Stack() {
          Circle().width(44).height(44).fill(THEME.pinkSoft);
          Image(CharacterIcon.melody).width(34).height(34).borderRadius(17).objectFit(ImageFit.Cover);
        }
      }.margin({ left: 16, right: 16, top: 16 });

      Scroll() {
        Column({ space: 12 }) {
          this.buildProfile();
          this.buildStatsRow();

          this.buildMenuGroup('账户管理', this.accountMenu);

          this.buildMenuGroup('应用设置', this.appMenu);

          this.buildMenuGroup('数据操作', this.dataMenu);

          this.buildBigButton('退出登录', THEME.primarySoft, THEME.primaryDeep, CharacterIcon.cinnamoroll, () => { this.onLogout(); });

          // 底部装饰
          Column({ space: 6 }) {
            Row({ space: 10 }) {
              Image(CharacterIcon.cinnamoroll).width(40).height(40).borderRadius(20).objectFit(ImageFit.Cover);
              Image(CharacterIcon.melody).width(40).height(40).borderRadius(20).objectFit(ImageFit.Cover);
              Image(CharacterIcon.kuromi).width(40).height(40).borderRadius(20).objectFit(ImageFit.Cover);
              Image(CharacterIcon.pochacco).width(40).height(40).borderRadius(20).objectFit(ImageFit.Cover);
              Image(CharacterIcon.pudding).width(40).height(40).borderRadius(20).objectFit(ImageFit.Cover);
              Image(CharacterIcon.hellokitty).width(40).height(40).borderRadius(20).objectFit(ImageFit.Cover);
            }
            Text('Cinnamoroll & Friends').fontSize(11).fontColor(THEME.textHint).margin({ top: 4 });
            Text('v1.0.0 专注与你同行').fontSize(11).fontColor(THEME.textHint);
          }
          .width('100%').padding({ top: 16, bottom: 20 }).alignItems(HorizontalAlign.Center);

          Blank().height(10);
        }.width('100%').padding(16);
      }.layoutWeight(1).scrollBar(BarState.Off);

      BottomBar({ currentPath: $currentPath });
    }
    .width('100%').height('100%').backgroundColor(getThemeBgColor(this.themeBgKey || this.globalData.characterKey))
  }
}
