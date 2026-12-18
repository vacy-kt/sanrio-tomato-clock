// 标题组件：三丽鸥风格 - 左侧角色头像 + 标题/副标题 + 右侧装饰
// 状态管理：@Prop  父组件传入的只读属性
import { THEME, CharacterIcon, getCharacterColorSoft } from '../common/ThemeStyles';

@Builder
function DecoDots() {
  Row({ space: 5 }) {
    Row().width(6).height(6).borderRadius(3).backgroundColor(THEME.pink)
    Row().width(6).height(6).borderRadius(3).backgroundColor(THEME.primaryDeep)
    Row().width(6).height(6).borderRadius(3).backgroundColor(THEME.yellow)
  }
}

@Component
export struct CinnamorollTitle {
  @Prop title: string = '玉桂狗小屋';
  @Prop subtitle: string = '';
  @Prop showIcon: boolean = true;
  @Prop icon: Resource = CharacterIcon.cinnamoroll; // 可自定义角色头像
  @Prop characterKey: string = 'cinnamoroll'; // 角色key，用于设置背景色

  build() {
    Row() {
      if (this.showIcon) {
        Stack() {
          Circle()
            .width(46).height(46)
            .fill(getCharacterColorSoft(this.characterKey));
          Image(this.icon)
            .width(38).height(38)
            .borderRadius(19)
            .objectFit(ImageFit.Cover);
        }
        .margin({ right: 12 });
      } else {
        Column({ space: 4 }) {
          Row().width(6).height(6).borderRadius(3).backgroundColor(THEME.pink)
          Row().width(6).height(6).borderRadius(3).backgroundColor(THEME.primaryDeep)
          Row().width(6).height(6).borderRadius(3).backgroundColor(THEME.yellow)
        }
        .margin({ right: 12 });
      }

      Column({ space: 2 }) {
        Text(this.title)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(THEME.textMain);
        if (this.subtitle.length > 0) {
          Text(this.subtitle)
            .fontSize(12)
            .fontColor(THEME.textSub);
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      DecoDots();
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor('#FFFFFF')
    .borderRadius(20)
    .shadow({ radius: 8, color: '#D6E8F7', offsetX: 0, offsetY: 2 });
  }
}
