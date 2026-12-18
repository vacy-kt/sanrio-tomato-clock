import { router } from '@kit.ArkUI';
import { THEME, getThemeBgColor } from '../common/ThemeStyles';
import { getThemeBgKey } from '../store/GlobalStore';

@Entry
@Component
struct Welcome {
  @State fadeIn: boolean = false;
  @State scaleIn: boolean = false;
  @State showTip: boolean = false;
  @State themeKey: string = 'cinnamoroll';

  aboutToAppear(): void {
    this.fadeIn = false;
    this.scaleIn = false;
    this.showTip = false;
    this.themeKey = getThemeBgKey();
    setTimeout(() => { this.fadeIn = true; }, 100);
    setTimeout(() => { this.scaleIn = true; }, 400);
    setTimeout(() => { this.showTip = true; }, 800);
    setTimeout(() => {
      router.replaceUrl({ url: 'pages/Login' });
    }, 2000);
  }

  build() {
    Column() {
      // 顶部装饰：三颗彩色圆点（保持不变）
      Row() {
        Row().width(12).height(12).borderRadius(6).backgroundColor(THEME.pink).margin({ right: 8 })
          .scale(this.scaleIn ? { x: 1, y: 1 } : { x: 0, y: 0 })
          .animation({ duration: 500, curve: Curve.EaseOut })
        Row().width(12).height(12).borderRadius(6).backgroundColor(THEME.primaryDeep).margin({ right: 8 })
          .scale(this.scaleIn ? { x: 1, y: 1 } : { x: 0, y: 0 })
          .animation({ duration: 500, curve: Curve.EaseOut, delay: 100 })
        Row().width(12).height(12).borderRadius(6).backgroundColor(THEME.yellow)
          .scale(this.scaleIn ? { x: 1, y: 1 } : { x: 0, y: 0 })
          .animation({ duration: 500, curve: Curve.EaseOut, delay: 200 })
      }
      .width('100%').height(40).justifyContent(FlexAlign.Center).margin({ top: 60 })

      // 主图片区域：welcome 图片（修改后）
      Column() {
        Image($r('app.media.welcome'))
          .width('100%')       // 宽度适配父容器
          .height('auto')      // 高度自动（保持比例）
          .objectFit(ImageFit.Contain)  // 完整显示图片（不裁剪）
          .shadow({ radius: 20, color: '#A7D8FF', offsetX: 0, offsetY: 8 })
          .opacity(this.fadeIn ? 1 : 0)
          .scale(this.scaleIn ? { x: 1, y: 1 } : { x: 0.6, y: 0.6 })
          .animation({ duration: 1000, curve: Curve.EaseOut })
          .margin({ top: 20 })
      }
      .width('100%')
      .layoutWeight(1)  // 占据剩余垂直空间
      .justifyContent(FlexAlign.Center)  // 垂直居中

      // 底部文字区域（保持不变）
      Column({ space: 8 }) {
        Text('PomoDork')
          .fontSize(28).fontWeight(FontWeight.Bold).fontColor(THEME.textMain)
          .opacity(this.fadeIn ? 1 : 0)
          .animation({ duration: 800, curve: Curve.EaseOut, delay: 300 })

        Text('(づ｡◕‿‿◕｡)づ治愈每一天')
          .fontSize(14).fontColor(THEME.textSub)
          .opacity(this.fadeIn ? 1 : 0)
          .animation({ duration: 800, curve: Curve.EaseOut, delay: 500 })
          .margin({ top: 4 })

        Row() {
          Row().width(6).height(6).borderRadius(3).backgroundColor(THEME.primaryDeep).margin({ right: 6 })
          Text('正在进入小屋...')
            .fontSize(12).fontColor(THEME.textHint)
        }
        .width('auto').margin({ top: 30, bottom: 80 })
        .padding({ left: 16, right: 16, top: 10, bottom: 10 })
        .backgroundColor('#FFFFFF').borderRadius(20)
        .opacity(this.showTip ? 1 : 0)
        .animation({ duration: 600, curve: Curve.EaseOut })
      }
      .width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
    }
    .width('100%').height('100%')
    .backgroundColor(getThemeBgColor(this.themeKey))
    .opacity(this.fadeIn ? 1 : 0)
    .animation({ duration: 600, curve: Curve.EaseOut })
  }
}