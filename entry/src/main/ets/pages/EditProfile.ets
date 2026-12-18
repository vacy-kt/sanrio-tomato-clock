import { router, promptAction } from '@kit.ArkUI';
import { THEME, CharacterIcon, getCharacterColor, getCharacterColorSoft, getThemeBgColor } from '../common/ThemeStyles';
import { GlobalData, getGlobal, setGlobal } from '../store/GlobalStore';
import { updateProfile } from '../network/ApiService';
import { UpdateProfileRequest } from '../model/ApiTypes';

interface CharacterOption {
  key: string;
  icon: Resource;
  name: string;
}

function getCharacterOptions(): CharacterOption[] {
  return [
    { key: 'cinnamoroll', icon: CharacterIcon.cinnamoroll, name: '玉桂狗' },
    { key: 'melody', icon: CharacterIcon.melody, name: '美乐蒂' },
    { key: 'kuromi', icon: CharacterIcon.kuromi, name: '库洛米' },
    { key: 'pochacco', icon: CharacterIcon.pochacco, name: '帕恰狗' },
    { key: 'pudding', icon: CharacterIcon.pudding, name: '布丁狗' },
    { key: 'hellokitty', icon: CharacterIcon.hellokitty, name: 'HelloKitty' }
  ];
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
struct EditProfile {
  @StorageLink('globalData') globalData: GlobalData = getGlobal();
  @StorageLink('themeBgKey') themeBgKey: string = 'cinnamoroll';
  @State nickName: string = '';
  @State selectedCharacter: string = 'cinnamoroll';
  @State isSubmitting: boolean = false;

  aboutToAppear(): void {
    const g = getGlobal();
    this.nickName = (g.userName && g.userName.length > 0) ? g.userName : '';
    this.selectedCharacter = g.characterKey || 'cinnamoroll';
  }

  onSave(): void {
    if (!this.nickName || this.nickName.trim().length === 0) {
      try { promptAction.showToast({ message: '请输入昵称', duration: 1500 }); } catch (e) { /* noop */ }
      return;
    }

    if (this.isSubmitting) {
      return;
    }

    this.isSubmitting = true;

    const req: UpdateProfileRequest = {
      nickName: this.nickName.trim(),
      characterKey: this.selectedCharacter
    };

    updateProfile(req).then((resp) => {
      this.isSubmitting = false;
      if (resp.response.code === 0) {
        const newData = new GlobalData();
        newData.taskList = this.globalData.taskList;
        newData.focusRecords = this.globalData.focusRecords;
        newData.focusTotalMin = this.globalData.focusTotalMin;
        newData.userName = this.nickName.trim();
        newData.finishCount = this.globalData.finishCount;
        newData.themeIndex = this.globalData.themeIndex;
        newData.checkInList = this.globalData.checkInList;
        newData.characterKey = this.selectedCharacter;
        newData.themeBgKey = this.globalData.themeBgKey || this.selectedCharacter;
        setGlobal(newData);
        try { promptAction.showToast({ message: '保存成功', duration: 1200 }); } catch (e) { /* noop */ }
        router.back();
      } else {
        try { promptAction.showToast({ message: resp.response.msg || '保存失败', duration: 1500 }); } catch (e) { /* noop */ }
      }
    }).catch(() => {
      this.isSubmitting = false;
      try { promptAction.showToast({ message: '网络异常，保存失败', duration: 1500 }); } catch (e) { /* noop */ }
    });
  }

  @Builder
  buildCharacterGrid() {
    Column({ space: 12 }) {
      Text('选择角色').fontSize(15).fontWeight(FontWeight.Bold).fontColor(THEME.textMain).margin({ bottom: 8 });
      Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
        ForEach(getCharacterOptions(), (item: CharacterOption) => {
          Column({ space: 6 }) {
            Stack() {
              Circle().width(64).height(64).fill(this.selectedCharacter === item.key ? getCharacterColorSoft(item.key) : '#FFFFFF');
              Image(item.icon).width(50).height(50).borderRadius(25).objectFit(ImageFit.Cover);
              if (this.selectedCharacter === item.key) {
                Stack() {
                  Circle().width(20).height(20).fill(getCharacterColor(item.key));
                  Text('✓').fontSize(12).fontColor('#FFFFFF').fontWeight(FontWeight.Bold);
                }.alignSelf(ItemAlign.End).margin({ right: -4, bottom: -4 });
              }
            }.borderWidth(this.selectedCharacter === item.key ? 2 : 0).borderColor(getCharacterColor(item.key));
            Text(item.name).fontSize(12).fontColor(this.selectedCharacter === item.key ? THEME.textMain : THEME.textSub);
          }.width(80).onClick(() => {
            this.selectedCharacter = item.key;
          });
        }, (item: CharacterOption) => item.key);
      }.width('100%');
    }.width('100%');
  }

  build() {
    Column() {
      Row() {
        Image(CharacterIcon.cinnamoroll).width(28).height(28).borderRadius(14).objectFit(ImageFit.Cover).onClick(() => {
          router.back();
        });
        Text('编辑个人资料').fontSize(20).fontWeight(FontWeight.Bold).fontColor(THEME.textMain).layoutWeight(1).textAlign(TextAlign.Center);
        Blank().width(28);
      }.padding({ left: 16, right: 16, top: 16, bottom: 12 });

      Scroll() {
        Column({ space: 16 }) {
          Column({ space: 0 }) {
            Text('昵称').fontSize(15).fontWeight(FontWeight.Bold).fontColor(THEME.textMain).margin({ bottom: 10 });
            Row() {
              TextInput({ placeholder: '请输入昵称', text: this.nickName })
                .width('100%').height(48).backgroundColor('#FFFFFF').borderRadius(16).padding({ left: 16, right: 16 })
                .fontSize(15).fontColor(THEME.textMain)
                .placeholderColor(THEME.textHint)
                .onChange((value: string) => {
                  this.nickName = value;
                });
            }.shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });
          }.width('100%');

          Column({ space: 0 }) {
            this.buildCharacterGrid();
          }.width('100%').backgroundColor('#FFFFFF').borderRadius(20).padding(16)
           .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });

          Row() {
            Image(iconByKey(this.selectedCharacter)).width(40).height(40).borderRadius(20).objectFit(ImageFit.Cover);
            Column({ space: 4 }) {
              Text(this.nickName || '请输入昵称').fontSize(16).fontWeight(FontWeight.Bold).fontColor(THEME.textMain);
              Text('当前选择：' + getCharacterOptions().find((o) => o.key === this.selectedCharacter)?.name || '玉桂狗')
                .fontSize(12).fontColor(THEME.textSub);
            }.margin({ left: 12 });
          }.width('100%').backgroundColor(getCharacterColorSoft(this.selectedCharacter)).borderRadius(16).padding(14)
           .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 });

          Blank().height(20);
        }.width('100%').padding(16);
      }.layoutWeight(1).scrollBar(BarState.Off);

      Row() {
        Button('保存').width('100%').height(52).backgroundColor(getCharacterColor(this.selectedCharacter))
          .fontSize(16).fontWeight(FontWeight.Bold).fontColor('#FFFFFF').borderRadius(20)
          .shadow({ radius: 4, color: getCharacterColor(this.selectedCharacter) + '66', offsetX: 0, offsetY: 3 })
          .enabled(!this.isSubmitting)
          .onClick(() => {
            this.onSave();
          });
      }.padding({ left: 16, right: 16, bottom: 20 });
    }
    .width('100%').height('100%').backgroundColor(getThemeBgColor(this.themeBgKey || this.globalData.characterKey))
  }
}