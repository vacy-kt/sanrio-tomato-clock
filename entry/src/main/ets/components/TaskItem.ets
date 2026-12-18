// 任务项组件：带手势、长按菜单、动画
import { TaskItem, GlobalData, getGlobal, setGlobal, formatDate } from '../store/GlobalStore';
import { THEME, CUTE_EMOJIS } from '../common/ThemeStyles';

@Component
export struct TaskItemCard {
  @Prop task: TaskItem;
  @Prop onTap: () => void = () => {};
  @Prop onDelete: () => void = () => {};
  @Prop onToggle: () => void = () => {};
  @State scaleVal: number = 1;
  @State isPressed: boolean = false;

  @Builder
  menuBuilder() {
    Column() {
      Text('删除任务')
        .fontSize(16)
        .fontColor(THEME.error)
        .width('100%')
        .height(48)
        .textAlign(TextAlign.Center)
        .onClick(() => this.onDelete())
      Divider().color(THEME.divider)
      Text('标记完成')
        .fontSize(16)
        .fontColor(THEME.textMain)
        .width('100%')
        .height(48)
        .textAlign(TextAlign.Center)
        .onClick(() => this.onToggle())
      Divider().color(THEME.divider)
      Text('换个可爱表情')
        .fontSize(16)
        .fontColor(THEME.primaryDeep)
        .width('100%')
        .height(48)
        .textAlign(TextAlign.Center)
        .onClick(() => {
          this.task.emoji = CUTE_EMOJIS[Math.floor(Math.random() * CUTE_EMOJIS.length)];
          const g = getGlobal();
          const idx = g.taskList.findIndex(t => t.id === this.task.id);
          if (idx >= 0) g.taskList[idx] = this.task;
          setGlobal(g);
        })
    }
    .width(160)
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
    .shadow({ radius: 8, color: '#D6E8F7' })
  }

  build() {
    Row() {
      // 彩色小圆点
      Column() {
        Circle({ width: 10, height: 10 }).fill(this.task.color ?? THEME.primary)
          .animation({ duration: 400, curve: Curve.EaseOut })
      }
      .width(24)
      .justifyContent(FlexAlign.Center)

      // 内容区
      Column({ space: 4 }) {
        Text(this.task.content)
          .fontSize(16)
          .fontColor(this.task.isFinish ? THEME.textHint : THEME.textMain)
          .fontWeight(this.task.isFinish ? FontWeight.Normal : FontWeight.Medium)
          .decoration({
            type: this.task.isFinish ? TextDecorationType.LineThrough : TextDecorationType.None,
            color: THEME.textHint
          })
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row({ space: 8 }) {
          Text(this.task.emoji ?? '(≧◡≦)')
            .fontSize(12)
            .fontColor(THEME.primaryDeep)
          Text('·')
            .fontSize(12)
            .fontColor(THEME.textHint)
          Text(this.task.createTime)
            .fontSize(12)
            .fontColor(THEME.textHint)
          if (this.task.duration && this.task.duration > 0) {
            Text('·')
              .fontSize(12)
              .fontColor(THEME.textHint)
            Text('预计 ' + this.task.duration + ' 分钟')
              .fontSize(12)
              .fontColor(THEME.textSub)
          }
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 完成勾选框（圆形）
      Row() {
        if (this.task.isFinish) {
          Text('✓')
            .fontSize(18)
            .fontColor('#FFFFFF')
            .textAlign(TextAlign.Center)
        }
      }
      .width(24)
      .height(24)
      .borderRadius(12)
      .backgroundColor(this.task.isFinish ? THEME.success : '#F0F6FC')
      .border({ width: this.task.isFinish ? 0 : 2, color: THEME.primary })
      .animation({ duration: 400, curve: Curve.EaseOut })
      .onClick(() => this.onToggle())
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .backgroundColor('#FFFFFF')
    .borderRadius(18)
    .margin({ bottom: 10 })
    .shadow({ radius: 6, color: '#E8F1FA', offsetX: 0, offsetY: 2 })
    .scale({ x: this.scaleVal, y: this.scaleVal })
    .animation({ duration: 280, curve: Curve.EaseOut })
    .gesture(
      TapGesture({ count: 1 })
        .onAction(() => {
          this.onTap();
        })
    )
    .bindContextMenu(this.menuBuilder(), ResponseType.LongPress)
    .onTouch((e: TouchEvent) => {
      if (e.type === TouchType.Down) {
        this.scaleVal = 0.96;
      } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
        this.scaleVal = 1;
      }
    })
  }
}
