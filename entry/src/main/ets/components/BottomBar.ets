// 底部导航栏：三丽鸥角色图标 + 文字
// 状态管理：@Link currentPath 与父组件双向同步
import router from '@ohos.router';
import { THEME, CharacterIcon } from '../common/ThemeStyles';

interface MenuItem {
  name: string;
  icon: Resource;
  path: string;
}

@Component
export struct BottomBar {
  @Link currentPath: string;

  private menuItems: Array<MenuItem> = [
    { name: '首页', icon: CharacterIcon.cinnamoroll, path: 'pages/Index' },
    { name: '打卡', icon: CharacterIcon.pochacco, path: 'pages/CheckIn' },
    { name: '专注', icon: CharacterIcon.kuromi, path: 'pages/Focus' },
    { name: '统计', icon: CharacterIcon.melody, path: 'pages/Statistic' },
    { name: '我的', icon: CharacterIcon.hellokitty, path: 'pages/Mine' }
  ];

  build() {
    Row({ space: 0 }) {
      ForEach(this.menuItems, (item: MenuItem, index: number) => {
        Column({ space: 2 }) {
          Stack() {
            if (item.path === this.currentPath) {
              Circle()
                .width(44)
                .height(44)
                .fill(THEME.primarySoft);
            }
            Image(item.icon)
              .width(item.path === this.currentPath ? 30 : 26)
              .height(item.path === this.currentPath ? 30 : 26)
              .borderRadius(item.path === this.currentPath ? 15 : 13)
              .objectFit(ImageFit.Cover);
          }

          Text(item.name)
            .fontSize(11)
            .fontWeight(item.path === this.currentPath ? FontWeight.Bold : FontWeight.Regular)
            .fontColor(item.path === this.currentPath ? THEME.primaryDeep : THEME.textSub);
        }
        .layoutWeight(1)
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .animation({ duration: 280, curve: Curve.EaseOut })
        .onClick(() => {
          if (item.path !== this.currentPath) {
            this.currentPath = item.path;
            router.replaceUrl({ url: item.path });
          }
        })
      })
    }
    .width('100%')
    .height(72)
    .padding({ top: 6, bottom: 8 })
    .backgroundColor('#FFFFFF')
    .borderRadius({ topLeft: 24, topRight: 24 })
    .shadow({ radius: 12, color: '#D6E8F7', offsetX: 0, offsetY: -6 })
  }
}
