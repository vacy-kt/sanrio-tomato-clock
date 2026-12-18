import { router, promptAction } from '@kit.ArkUI';
import { THEME, CharacterIcon, getCharacterColorSoft, getThemeBgColor } from '../common/ThemeStyles';
import { GlobalData, getGlobal, setThemeBgKey } from '../store/GlobalStore';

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

interface ThemeItem {
  key: string;
  name: string;
}

const themeList: ThemeItem[] = [
  { key: 'cinnamoroll', name: '玉桂狗' },
  { key: 'melody', name: '美乐蒂' },
  { key: 'kuromi', name: '库洛米' },
  { key: 'pochacco', name: '帕恰狗' },
  { key: 'pudding', name: '布丁狗' },
  { key: 'hellokitty', name: 'HelloKitty' }
];

@Entry
@Component
struct ThemeColor {
  @State currentKey: string = 'cinnamoroll';
  @StorageLink('globalData') globalData: GlobalData = getGlobal();
  @StorageLink('themeBgKey') themeBgKey: string = 'cinnamoroll';

  aboutToAppear(): void {
    this.currentKey = this.globalData.themeBgKey || this.globalData.characterKey || 'cinnamoroll';
  }

  selectTheme(key: string): void {
    this.currentKey = key;
    setThemeBgKey(key);
    try {
      promptAction.showToast({ message: '主题已切换', duration: 1200 });
    } catch (e) { /* noop */ }
  }

  goBack(): void {
    router.back();
  }

  build() {
    Column() {
      Row() {
          Button('返回')
            .fontSize(14)
            .fontColor(THEME.primaryDeep)
            .backgroundColor(Color.Transparent)
            .onClick(() => this.goBack())

          Text('主题颜色')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(THEME.textMain)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          Blank().width(50)
        }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })

      Column() {
        Text('选择你喜欢的主题颜色')
          .fontSize(15)
          .fontColor(THEME.textSub)
          .margin({ bottom: 24 })

        Column({ space: 16 }) {
          ForEach(themeList, (item: ThemeItem) => {
            Column() {
              Stack() {
                Circle().width(80).height(80).fill(getThemeBgColor(item.key));
                Circle().width(68).height(68).fill('#FFFFFF');
                Image(iconByKey(item.key)).width(52).height(52).borderRadius(26).objectFit(ImageFit.Cover);
              }

              Text(item.name)
                .fontSize(13)
                .fontColor(THEME.textMain)
                .margin({ top: 8 })

              if (this.currentKey === item.key) {
                Row() {
                  Row().width(4).height(4).borderRadius(2).backgroundColor(THEME.primaryDeep)
                  Row().width(4).height(4).borderRadius(2).backgroundColor(THEME.primaryDeep).margin({ left: 4 })
                }
                .margin({ top: 6 })
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor(this.currentKey === item.key ? getCharacterColorSoft(item.key) : '#FFFFFF')
            .borderRadius(20)
            .shadow({ radius: 4, color: '#E8F0F8', offsetX: 0, offsetY: 2 })
            .onClick(() => this.selectTheme(item.key))
          }, (item: ThemeItem) => item.key)
        }
        .width('100%')
      }
      .width('88%')
      .padding(24)
      .backgroundColor('#FFFFFF')
      .borderRadius(24)
      .shadow({ radius: 10, color: '#D6E8F7', offsetX: 0, offsetY: 4 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(getThemeBgColor(this.themeBgKey || this.globalData.characterKey))
  }
}