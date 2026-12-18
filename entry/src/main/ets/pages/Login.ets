import { router, promptAction } from '@kit.ArkUI';
import { THEME, CUTE_EMOJIS, CharacterIcon, getCharacterColorSoft } from '../common/ThemeStyles';
import { GlobalData, getGlobal, setGlobal, setThemeBgKey, switchToUser } from '../store/GlobalStore';
import { httpPost, setToken, clearToken, HttpResponse } from '../network/HttpUtil';
import { UserInfo, UserLoginRequest } from '../model/ApiTypes';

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
struct Login {
  @State userName: string = '';
  @State password: string = '';
  @State fadeIn: boolean = false;
  @State btnScale: boolean = false;
  @StorageLink('globalData') globalData: GlobalData = getGlobal();

  aboutToAppear(): void {
    this.fadeIn = false;
    this.btnScale = false;
    setTimeout(() => { this.fadeIn = true; }, 100);
    setTimeout(() => { this.btnScale = true; }, 500);
  }

  onLogin(): void {
    const name = this.userName.trim();
    if (!name) {
      try {
        promptAction.showToast({ message: '请输入你的昵称哦 (｡･ω･｡)', duration: 1500 });
      } catch (e) { /* noop */ }
      return;
    }
    if (!this.password) {
      try {
        promptAction.showToast({ message: '请输入密码哦 (｡･ω･｡)', duration: 1500 });
      } catch (e) { /* noop */ }
      return;
    }

    const loginReq = new UserLoginRequest();
    loginReq.nickName = name;
    loginReq.password = this.password;

    httpPost<UserInfo>('/api/user/login', JSON.stringify(loginReq)).then((resp: HttpResponse<UserInfo>) => {
      const apiResp = resp.response;
      if (apiResp.code === 0 && apiResp.data) {
        const userData = apiResp.data;
        setToken(userData.token || '');
        // 切换到该用户的数据存储
        const userGlobalData = switchToUser(userData.id);
        userGlobalData.userName = userData.nickName || name;
        userGlobalData.characterKey = userData.characterKey || 'cinnamoroll';
        if (!userGlobalData.themeBgKey) {
          userGlobalData.themeBgKey = userGlobalData.characterKey;
        }
        setGlobal(userGlobalData);
        if (!userGlobalData.themeBgKey) {
          setThemeBgKey(userGlobalData.characterKey, userGlobalData);
        }
        try {
          promptAction.showToast({ message: apiResp.msg || '登录成功', duration: 1500 });
        } catch (e) { /* noop */ }
        setTimeout(() => {
          router.replaceUrl({ url: 'pages/Index' });
        }, 600);
      } else {
        const errorMsg = apiResp.msg || '登录失败，请检查昵称和密码';
        try {
          promptAction.showToast({ message: errorMsg, duration: 1500 });
        } catch (e) { /* noop */ }
      }
    }).catch((err: Error) => {
      console.error('Login error: ' + err.message);
      try {
        promptAction.showToast({ message: '网络异常，请检查网络连接', duration: 1500 });
      } catch (e) { /* noop */ }
    });
  }


  @Builder
  inputField(title: string, placeholder: string, isPassword: boolean, value: string, onChange: (val: string) => void) {
    Column({ space: 6 }) {
      Text(title)
        .fontSize(14)
        .fontColor(THEME.textMain)
        .fontWeight(FontWeight.Medium)

      Row() {
        TextInput({ placeholder: placeholder, text: value })
          .layoutWeight(1)
          .height(48)
          .fontSize(15)
          .fontColor(THEME.textMain)
          .backgroundColor(Color.Transparent)
          .placeholderColor(THEME.textHint)
          .type(isPassword ? InputType.Password : InputType.Normal)
          .margin({ left: 8 })
          .onChange((val: string) => onChange(val))
      }
      .width('100%')
      .height(56)
      .backgroundColor('#FFFFFF')
      .borderRadius(20)
      .shadow({ radius: 4, color: '#A7D8FF', offsetX: 0, offsetY: 2 })
    }
    .width('100%')
  }

  build() {
    Column() {
      // 顶部装饰：彩色圆点 + 玉桂狗图片
      Column() {
        Row() {
          Row().width(8).height(8).borderRadius(4).backgroundColor(THEME.pink).margin({ right: 6 })
          Row().width(8).height(8).borderRadius(4).backgroundColor(THEME.primaryDeep).margin({ right: 6 })
          Row().width(8).height(8).borderRadius(4).backgroundColor(THEME.yellow)
        }
        .margin({ top: 12, bottom: 12 }) // 调整：上边距减小

        // 用户角色图片
        Image(iconByKey(this.globalData.characterKey))
          .width(100)
          .height(100)
          .borderRadius(50)
          .objectFit(ImageFit.Cover)
          .shadow({ radius: 16, color: getCharacterColorSoft(this.globalData.characterKey), offsetX: 0, offsetY: 6 })
          .opacity(this.fadeIn ? 1 : 0)
          .scale(this.fadeIn ? { x: 1, y: 1 } : { x: 0.5, y: 0.5 })
          .animation({ duration: 800, curve: Curve.EaseOut })
          .margin({ bottom: 12 })

        Text('欢迎回来')
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor(THEME.textMain)
          .opacity(this.fadeIn ? 1 : 0)
          .animation({ duration: 800, curve: Curve.EaseOut, delay: 200 })

        Text('(｡･ω･｡)ﾉ♡  输入昵称开始你的治愈之旅')
          .fontSize(13)
          .fontColor(THEME.textSub)
          .margin({ top: 6 })
          .opacity(this.fadeIn ? 1 : 0)
          .animation({ duration: 800, curve: Curve.EaseOut, delay: 300 })
      }
      .width('100%')
      .margin({ top: 20, bottom: 16 }) // 调整：整体向上移动

      // 登录表单容器
      Column({ space: 18 }) {
        this.inputField('你的昵称', '例如：玉桂狗爱好者', false, this.userName, (val: string) => {
          this.userName = val;
        })

        this.inputField('设置密码','请输入密码', true, this.password, (val: string) => {
          this.password = val;
        })

        // 登录按钮
        Button('开始治愈之旅')
          .width('100%')
          .height(52)
          .backgroundColor(THEME.primary)
          .fontColor('#FFFFFF')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .borderRadius(26)
          .margin({ top: 20 })
          .shadow({ radius: 8, color: '#A7D8FF', offsetX: 0, offsetY: 4 })
          .scale(this.btnScale ? { x: 1, y: 1 } : { x: 0.8, y: 0.8 })
          .opacity(this.btnScale ? 1 : 0)
          .animation({ duration: 600, curve: Curve.EaseOut, delay: 100 })
          .onClick(() => {
            this.onLogin();
          })

        Text('未注册，立即注册 >')
          .fontSize(13)
          .fontColor(THEME.textSub)
          .margin({ top: 8, bottom: 16 })
          .onClick(() => {
            // 跳转到注册页面
            router.pushUrl({ url: 'pages/Register' });
          })

      }
      .width('88%')
      .height('50%')
      .padding(24)
      .backgroundColor('#FFFFFF')
      .borderRadius(28)
      .shadow({ radius: 16, color: '#D6E8F7', offsetX: 0, offsetY: 8 })
      .opacity(this.fadeIn ? 1 : 0)
      .animation({ duration: 600, curve: Curve.EaseOut, delay: 200 })

      // 底部装饰
      Column() {
        // 版权信息
        Text('©Pomo专注小屋 · 用爱治愈每一天')
          .fontSize(11)
          .fontColor(THEME.textHint)
      }
      .width('100%')
      .margin({ top: 100 })
    }
    .width('100%')
    .height('100%')
    .backgroundImage($r("app.media.login_background"))
    .backgroundImageSize(ImageSize.Cover)
    .backgroundImagePosition(Alignment.TopStart)
    // .opacity(this.fadeIn ? 1 : 0)
    .opacity(0.95)
    .animation({ duration: 600, curve: Curve.EaseOut })
  }
}