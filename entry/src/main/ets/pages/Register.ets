import { router, promptAction } from '@kit.ArkUI';
import { THEME, CUTE_EMOJIS, CharacterIcon, getCharacterColorSoft, getCharacterColorDeep } from '../common/ThemeStyles';
import { GlobalData, getGlobal, setGlobal, setThemeBgKey } from '../store/GlobalStore';
import { httpPost, HttpResponse } from '../network/HttpUtil';
import { UserInfo, UserRegisterRequest } from '../model/ApiTypes';

const CHARACTER_KEYS: string[] = ['cinnamoroll', 'melody', 'kuromi', 'pochacco', 'pudding', 'hellokitty'];

function iconByKey(key: string): Resource {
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
struct Register {
  @State nickName: string = '';
  @State password: string = '';
  @State selectedChar: string = 'cinnamoroll';
  @State fadeIn: boolean = false;
  @State btnScale: boolean = false;

  aboutToAppear(): void {
    this.fadeIn = false;
    this.btnScale = false;
    setTimeout(() => { this.fadeIn = true; }, 100);
    setTimeout(() => { this.btnScale = true; }, 500);
  }


  onRegister(): void {
    const name = this.nickName.trim();
    if (!name) {
      try {
        promptAction.showToast({ message: '请输入你的昵称哦 (｡･ω･｡)', duration: 1500 });
      } catch (e) { /* noop */ }
      return;
    }
    if (!this.password) {
      try {
        promptAction.showToast({ message: '请设置密码哦 (๑•̀ㅂ•́)و✧', duration: 1500 });
      } catch (e) { /* noop */ }
      return;
    }
    if (this.password.length < 6) {
      try {
        promptAction.showToast({ message: '密码至少需要6位字符哦~', duration: 1500 });
      } catch (e) { /* noop */ }
      return;
    }

    const registerReq = new UserRegisterRequest();
    registerReq.nickName = name;
    registerReq.password = this.password;
    registerReq.characterKey = this.selectedChar;

    httpPost<UserInfo>('/api/user/register', JSON.stringify(registerReq)).then((resp: HttpResponse<UserInfo>) => {
      const apiResp = resp.response;
      if (apiResp.code === 0) {
        const g: GlobalData = getGlobal();
        g.characterKey = this.selectedChar;
        g.themeBgKey = this.selectedChar;
        setGlobal(g);
        setThemeBgKey(g.themeBgKey, g);
        try {
          promptAction.showToast({ message: '注册成功！请点击下方去登录', duration: 2000 });
        } catch (e) { /* noop */ }
        this.nickName = '';
        this.password = '';
      } else {
        const errorMsg = apiResp.msg || '注册失败';
        try {
          promptAction.showToast({ message: errorMsg, duration: 2000 });
        } catch (e) { /* noop */ }
      }
    }).catch((err: Error) => {
      console.error('Register error: ' + err.message);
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
      // 顶部装饰
      Column() {
        // 彩色圆点
        Row() {
          Row().width(8).height(8).borderRadius(4).backgroundColor(THEME.pink).margin({ right: 6 })
          Row().width(8).height(8).borderRadius(4).backgroundColor(THEME.primaryDeep).margin({ right: 6 })
          Row().width(8).height(8).borderRadius(4).backgroundColor(THEME.yellow)
        }
        .margin({ top: 12, bottom: 12 })

        // 选中角色图片
        Image(iconByKey(this.selectedChar))
          .width(90)
          .height(90)
          .borderRadius(45)
          .objectFit(ImageFit.Cover)
          .shadow({ radius: 16, color: getCharacterColorSoft(this.selectedChar), offsetX: 0, offsetY: 6 })
          .opacity(this.fadeIn ? 1 : 0)
          .scale(this.fadeIn ? { x: 1, y: 1 } : { x: 0.5, y: 0.5 })
          .animation({ duration: 800, curve: Curve.EaseOut })
          .margin({ bottom: 12 })

        Text('加入我们')
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor(THEME.textMain)
          .opacity(this.fadeIn ? 1 : 0)
          .animation({ duration: 800, curve: Curve.EaseOut, delay: 200 })

        Text('(｡･ω･｡)ﾉ♡  创建一个属于你的治愈小窝')
          .fontSize(13)
          .fontColor(THEME.textSub)
          .margin({ top: 6 })
          .opacity(this.fadeIn ? 1 : 0)
          .animation({ duration: 800, curve: Curve.EaseOut, delay: 300 })
      }
      .width('100%')
      .margin({ top: 16, bottom: 16 })

      // 注册表单容器
      Column({ space: 12 }) {
        this.inputField('你的昵称', '给自己取个可爱的名字吧~', false, this.nickName, (val: string) => {
          this.nickName = val;
        })

        this.inputField('设置密码', '至少6位字符哦', true, this.password, (val: string) => {
          this.password = val;
        })

        // 角色选择
        Column({ space: 8 }) {
          Text('选择你的伙伴')
            .fontSize(14)
            .fontColor(THEME.textMain)
            .fontWeight(FontWeight.Medium)

          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
            ForEach(CHARACTER_KEYS, (key: string) => {
              Stack() {
                Circle().width(48).height(48)
                  .fill(this.selectedChar === key ? getCharacterColorSoft(key) : '#FFFFFF')
                Image(iconByKey(key)).width(34).height(34).borderRadius(17).objectFit(ImageFit.Cover)
                if (this.selectedChar === key) {
                  Circle().width(52).height(52).fill('transparent')
                    .border({ width: 2, color: getCharacterColorDeep(key) })
                }
              }
              .margin({ right: 12, bottom: 12 })
              .animation({ duration: 280, curve: Curve.EaseOut })
              .onClick(() => { this.selectedChar = key; })
            }, (key: string) => key)
          }
        }
        .width('100%')



        // 注册按钮
        Button('注册')
          .width('100%')
          .height(48)
          .backgroundColor(getCharacterColorDeep(this.selectedChar))
          .fontColor('#FFFFFF')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .borderRadius(24)
          .margin({ top: 12 })
          .shadow({ radius: 8, color: getCharacterColorSoft(this.selectedChar), offsetX: 0, offsetY: 4 })
          .scale(this.btnScale ? { x: 1, y: 1 } : { x: 0.8, y: 0.8 })
          .opacity(this.btnScale ? 1 : 0)
          .animation({ duration: 600, curve: Curve.EaseOut, delay: 100 })
          .onClick(() => this.onRegister())

        // 已有账号，去登录
        Row() {
          Text('已有账号？')
            .fontSize(13)
            .fontColor(THEME.textSub)

          Text('去登录 >')
            .fontSize(13)
            .fontColor(THEME.primaryDeep)
            .fontWeight(FontWeight.Medium)
            .onClick(() => {
              router.replaceUrl({ url: 'pages/Login' });
            })
        }
        .margin({ top: 8, bottom: 12 })
        .justifyContent(FlexAlign.Center)
      }
      .width('88%')
      .padding(24)
      .backgroundColor('#FFFFFF')
      .borderRadius(28)
      .shadow({ radius: 16, color: '#D6E8F7', offsetX: 0, offsetY: 8 })
      .opacity(this.fadeIn ? 1 : 0)
      .animation({ duration: 600, curve: Curve.EaseOut, delay: 200 })

      // 底部装饰
      Column() {
        Text('©Pomo专注小屋 · 用爱治愈每一天')
          .fontSize(11)
          .fontColor(THEME.textHint)
          .margin({ bottom: 16 })
      }
      .width('100%')
      .margin({ top: 100 })
    }
    .width('100%')
    .height('100%')
    .backgroundImage($r("app.media.login_background"))
    .backgroundImageSize(ImageSize.Cover)
    .backgroundImagePosition(Alignment.TopStart)
    .opacity(this.fadeIn ? 1 : 0)
    .animation({ duration: 600, curve: Curve.EaseOut })
  }
}
