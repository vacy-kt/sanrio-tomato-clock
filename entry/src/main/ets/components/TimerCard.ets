// 番茄钟卡片组件 - 使用 Progress 实现环形进度条
import { THEME } from '../common/ThemeStyles';

@Component
export struct TimerCard {
  @Prop totalSec: number = 1500;
  @Prop remainSec: number = 1500;
  @Prop running: boolean = false;
  @Prop title: string = '专注时间';
  @Prop subTitle: string = '';
  @Prop onStart: () => void = () => {};
  @Prop onPause: () => void = () => {};
  @Prop onReset: () => void = () => {};

  @State rotateAngle: number = 0;
  @State scaleVal: number = 1;

  private format(sec: number): string {
    const m = Math.floor(sec / 60);
    const s = sec % 60;
    return (m < 10 ? '0' + m : '' + m) + ':' + (s < 10 ? '0' + s : '' + s);
  }

  private percent(): number {
    if (this.totalSec <= 0) return 1;
    return this.remainSec / this.totalSec;
  }

  build() {
    Column() {
      Text(this.title)
        .fontSize(16)
        .fontColor(THEME.textMain)
        .fontWeight(FontWeight.Medium)
        .margin({ bottom: 6 })

      Stack() {
        Progress({ value: 100, total: 100, type: ProgressType.Ring })
          .width(220)
          .height(220)
          .color(THEME.primarySoft)
          .backgroundColor(Color.Transparent)
          .style({ strokeWidth: 14, scaleCount: 0 })

        Progress({
          value: this.percent() * 100,
          total: 100,
          type: ProgressType.Ring
        })
          .width(220)
          .height(220)
          .color(THEME.primaryDeep)
          .backgroundColor(Color.Transparent)
          .style({ strokeWidth: 14, scaleCount: 0 })
          .animation({ duration: 600, curve: Curve.EaseOut })

        Column() {
          Text(this.format(this.remainSec))
            .fontSize(44)
            .fontWeight(FontWeight.Bold)
            .fontColor(THEME.primaryDeep)
            .margin({ bottom: 8 })
          Text(this.subTitle)
            .fontSize(14)
            .fontColor(THEME.textSub)
        }
        .width(220)
        .height(220)
        .justifyContent(FlexAlign.Center)

        Column() {
          Row() {
            Text('✿')
              .fontSize(18)
              .fontColor(THEME.pink)
              .margin({ left: 8 })
          }
          .width(220)
          .height(220)
          .justifyContent(FlexAlign.Start)
        }
        .width(220)
        .height(220)
        .rotate({ angle: this.rotateAngle })
        .animation({ duration: 400, curve: Curve.Linear })
      }
      .width(220)
      .height(220)
      .margin({ top: 14, bottom: 20 })
      .scale({ x: this.scaleVal, y: this.scaleVal })
      .animation({ duration: 400, curve: Curve.EaseOut })

      Row({ space: 12 }) {
        if (!this.running) {
          Button('开始专注')
            .layoutWeight(1)
            .height(46)
            .backgroundColor(THEME.primaryDeep)
            .fontColor('#FFFFFF')
            .borderRadius(23)
            .fontSize(16)
            .onClick(() => {
              this.scaleVal = 0.96;
              setTimeout(() => { this.scaleVal = 1; }, 200);
              this.onStart();
            })
        } else {
          Button('暂停一下')
            .layoutWeight(1)
            .height(46)
            .backgroundColor(THEME.yellow)
            .fontColor(THEME.textMain)
            .borderRadius(23)
            .fontSize(16)
            .onClick(() => this.onPause())
        }

        Button('重置')
          .width(90)
          .height(46)
          .backgroundColor(THEME.primarySoft)
          .fontColor(THEME.textMain)
          .borderRadius(23)
          .fontSize(14)
          .onClick(() => this.onReset())
      }
      .width('100%')
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 24, bottom: 24 })
    .backgroundColor('#FFFFFF')
    .borderRadius(24)
    .shadow({ radius: 10, color: '#D6E8F7', offsetX: 0, offsetY: 4 })
  }
}
