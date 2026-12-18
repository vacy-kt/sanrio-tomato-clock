// 新建任务页
// 状态管理：@State（本地输入） + @StorageLink（保存到全局）
import { router, promptAction } from '@kit.ArkUI';
import { GlobalData, TaskItem, getGlobal, setGlobal, formatDate } from '../store/GlobalStore';
import { THEME, CharacterIcon, getCharacterColor, getCharacterColorDeep, getCharacterColorSoft, getThemeBgColor } from '../common/ThemeStyles';
import { createTask, taskToItem } from '../network/ApiService';
import { HttpResponse } from '../network/HttpUtil';
import { Task, TaskCreateRequest } from '../model/ApiTypes';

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
struct AddTask {
  @State taskContent: string = '';
  @State taskDuration: number = 25;
  @State taskColor: string = THEME.primaryDeep;
  @State selectedChar: string = 'cinnamoroll'; // 角色键
  @State inFade: boolean = false;

  @StorageLink('globalData') globalData: GlobalData = getGlobal();
  @StorageLink('themeBgKey') themeBgKey: string = 'cinnamoroll';

  aboutToAppear(): void {
    this.selectedChar = this.globalData.characterKey || 'cinnamoroll';
    setTimeout(() => { this.inFade = true; }, 60);
  }

  saveAndExit(): void {
    const content = this.taskContent.trim();
    if (!content) {
      try { promptAction.showToast({ message: '任务内容不能为空哦~', duration: 1500 }); } catch (e) { /* noop */ }
      return;
    }

    const requestData = new TaskCreateRequest();
    requestData.content = content;
    requestData.duration = this.taskDuration;
    requestData.characterKey = this.selectedChar;

    createTask(requestData).then((resp: HttpResponse<Task>) => {
      const apiResp = resp.response;
      if (apiResp !== undefined && apiResp.code === 0) {
        try { promptAction.showToast({ message: apiResp.msg || '创建成功', duration: 1500 }); } catch (e) { /* noop */ }
        setTimeout(() => { try { router.back(); } catch (e) { /* noop */ } }, 500);
      } else {
        const errorMsg = apiResp !== undefined ? apiResp.msg : '任务创建失败';
        try { promptAction.showToast({ message: errorMsg, duration: 1500 }); } catch (e) { /* noop */ }
      }
    }).catch((err: Error) => {
      console.error('AddTask error: ' + err.message);
      try { promptAction.showToast({ message: '网络异常，请检查网络连接', duration: 1500 }); } catch (e) { /* noop */ }
    });
  }

  // 根据角色名返回对应资源
  iconByKey(key: string): Resource {
    switch (key) {
      case 'melody': return CharacterIcon.melody;
      case 'kuromi': return CharacterIcon.kuromi;
      case 'pochacco': return CharacterIcon.pochacco;
      case 'pudding': return CharacterIcon.pudding;
      case 'hellokitty': return CharacterIcon.hellokitty;
      default: return CharacterIcon.cinnamoroll;
    }
  }

  colorByKey(key: string): string {
    return getCharacterColor(key);
  }

  build() {
    Column() {
      // 顶部
      Row() {
        Stack() {
          Circle().width(40).height(40).fill('#FFFFFF').shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });
          Image(iconByKey(this.globalData.characterKey)).width(26).height(26).borderRadius(13).objectFit(ImageFit.Cover);
        }
        .onClick(() => { try { router.back(); } catch (e) { /* noop */ } });
        Blank();
        Text('新任务').fontSize(18).fontWeight(FontWeight.Bold).fontColor(THEME.textMain);
        Blank();
        Row().width(40).height(40);
      }
      .width('100%').padding({ left: 12, right: 12 }).margin({ top: 12 });

      Scroll() {
        Column({ space: 12 }) {
          // 头部装饰
          Row() {
            Column({ space: 4 }) {
              Text('写下你的小目标').fontSize(22).fontWeight(FontWeight.Bold).fontColor(THEME.textMain);
              Text('一步一步，治愈生活 ♡').fontSize(13).fontColor(THEME.textSub);
            }
            .alignItems(HorizontalAlign.Start).layoutWeight(1);
            Stack() {
              Circle().width(86).height(86).fill(getCharacterColorSoft(this.globalData.characterKey));
              Image(this.iconByKey(this.globalData.characterKey)).width(66).height(66).borderRadius(33).objectFit(ImageFit.Cover);
            }
          }
          .width('100%').padding(18)
          .backgroundColor('#FFFFFF').borderRadius(22)
          .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });

          // 任务内容
          Column({ space: 10 }) {
            Row({ space: 8 }) {
              Image(CharacterIcon.cinnamoroll).width(22).height(22).borderRadius(11).objectFit(ImageFit.Cover);
              Text('任务内容').fontSize(14).fontColor(THEME.textMain).fontWeight(FontWeight.Medium);
            }
            TextArea({ placeholder: '今天想完成什么任务？写下它吧~', text: this.taskContent })
              .width('100%').height(110)
              .fontSize(15).fontColor(THEME.textMain)
              .placeholderColor(THEME.textHint)
              .backgroundColor(THEME.primaryBg).borderRadius(14).padding(12)
              .onChange((val: string) => { this.taskContent = val; });
          }
          .width('100%').padding(16)
          .backgroundColor('#FFFFFF').borderRadius(22)
          .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });

          // 专注时长
          Column({ space: 10 }) {
            Row({ space: 8 }) {
              Image(CharacterIcon.pochacco).width(22).height(22).borderRadius(11).objectFit(ImageFit.Cover);
              Text('预计专注时长（分钟）').fontSize(14).fontColor(THEME.textMain).fontWeight(FontWeight.Medium);
            }
            Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
              ForEach([15, 25, 30, 45, 60, 90], (v: number) => {
                Text(v + '').fontSize(16).fontWeight(FontWeight.Bold)
                  .fontColor(this.taskDuration === v ? '#FFFFFF' : THEME.textMain)
                  .padding({ left: 18, right: 18, top: 10, bottom: 10 })
                  .backgroundColor(this.taskDuration === v ? THEME.primaryDeep : THEME.primarySoft)
                  .borderRadius(14).margin({ right: 8, bottom: 8 })
                  .animation({ duration: 280, curve: Curve.EaseOut })
                  .onClick(() => { this.taskDuration = v; });
              }, (v: number) => '' + v);
            }
          }
          .width('100%').padding(16)
          .backgroundColor('#FFFFFF').borderRadius(22)
          .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });

          // 角色配色
          Column({ space: 10 }) {
            Row({ space: 8 }) {
              Image(CharacterIcon.melody).width(22).height(22).borderRadius(11).objectFit(ImageFit.Cover);
              Text('角色配色').fontSize(14).fontColor(THEME.textMain).fontWeight(FontWeight.Medium);
            }
            Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
              ForEach(['cinnamoroll', 'melody', 'kuromi', 'pochacco', 'pudding', 'hellokitty'], (key: string) => {
                Stack() {
                    Circle().width(48).height(48)
                      .fill(this.selectedChar === key ? getCharacterColorSoft(key) : '#FFFFFF');
                    Image(this.iconByKey(key)).width(34).height(34).borderRadius(17).objectFit(ImageFit.Cover);
                    if (this.selectedChar === key) {
                      Circle().width(52).height(52).fill('transparent')
                        .border({ width: 2, color: getCharacterColorDeep(key) });
                    }
                  }
                .margin({ right: 12, bottom: 12 })
                .animation({ duration: 280, curve: Curve.EaseOut })
                .onClick(() => { this.selectedChar = key; this.taskColor = getCharacterColorDeep(key); });
              }, (key: string) => key);
            }
          }
          .width('100%').padding(16)
          .backgroundColor('#FFFFFF').borderRadius(22)
          .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });

          // 提交按钮
          Row({ space: 8 }) {
            Image(this.iconByKey(this.selectedChar)).width(28).height(28).borderRadius(14).objectFit(ImageFit.Cover);
            Text('创建任务').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#FFFFFF');
          }
          .width('100%').height(54).justifyContent(FlexAlign.Center)
          .backgroundColor(getCharacterColorDeep(this.selectedChar))
          .borderRadius(27)
          .shadow({ radius: 10, color: getCharacterColorDeep(this.selectedChar) + '66', offsetX: 0, offsetY: 4 })
          .onClick(() => this.saveAndExit());

          Blank().height(16);
        }
        .width('100%').padding(16);
      }
      .layoutWeight(1).scrollBar(BarState.Off);
    }
    .width('100%').height('100%').backgroundColor(getThemeBgColor(this.themeBgKey || this.globalData.characterKey))
    .opacity(this.inFade ? 1 : 0.4)
    .animation({ duration: 500, curve: Curve.EaseOut })
  }
}
