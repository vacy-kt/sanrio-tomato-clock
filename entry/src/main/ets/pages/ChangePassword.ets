// 修改密码页
import { router, promptAction } from '@kit.ArkUI';
import { THEME, CharacterIcon, getCharacterColorDeep, getCharacterColorSoft, getThemeBgColor } from '../common/ThemeStyles';
import { GlobalData, getGlobal } from '../store/GlobalStore';
import { HttpResponse } from '../network/HttpUtil';
import { changePassword } from '../network/ApiService';
import { ChangePasswordRequest } from '../model/ApiTypes';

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
struct ChangePassword {
  @StorageLink('globalData') globalData: GlobalData = getGlobal();
  @StorageLink('themeBgKey') themeBgKey: string = 'cinnamoroll';

  @State oldPassword: string = '';
  @State newPassword: string = '';
  @State confirmPassword: string = '';
  @State fadeIn: boolean = false;
  @State btnScale: boolean = false;

  aboutToAppear(): void {
    this.fadeIn = false;
    this.btnScale = false;
    setTimeout(() => { this.fadeIn = true; }, 100);
    setTimeout(() => { this.btnScale = true; }, 500);
  }

  onChangePassword(): void {
    const oldPwd = this.oldPassword.trim();
    const newPwd = this.newPassword.trim();
    const confirmPwd = this.confirmPassword.trim();

    if (!oldPwd) {
      try { promptAction.showToast({ message: '请输入原密码哦~', duration: 1500 }); } catch (e) { /* noop */ }
      return;
    }

    if (!newPwd) {
      try { promptAction.showToast({ message: '请输入新密码哦~', duration: 1500 }); } catch (e) { /* noop */ }
      return;
    }

    if (newPwd.length < 6) {
      try { promptAction.showToast({ message: '新密码至少需要6位字符哦~', duration: 1500 }); } catch (e) { /* noop */ }
      return;
    }

    if (newPwd !== confirmPwd) {
      try { promptAction.showToast({ message: '两次输入的新密码不一致哦~', duration: 1500 }); } catch (e) { /* noop */ }
      return;
    }

    const req = new ChangePasswordRequest();
    req.oldPassword = oldPwd;
    req.newPassword = newPwd;

    changePassword(req).then((resp: HttpResponse<string>) => {
      const apiResp = resp.response;
      if (apiResp.code === 0) {
        try { promptAction.showToast({ message: '密码修改成功！', duration: 1500 }); } catch (e) { /* noop */ }
        setTimeout(() => {
          router.back();
        }, 600);
      } else {
        const errorMsg = apiResp.msg || '密码修改失败，请检查原密码是否正确';
        try { promptAction.showToast({ message: errorMsg, duration: 1500 }); } catch (e) { /* noop */ }
      }
    }).catch((err: Error) => {
      console.error('ChangePassword error: ' + err.message);
      try { promptAction.showToast({ message: '网络异常，请检查网络连接', duration: 1500 }); } catch (e) { /* noop */ }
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
      Row() {
        Stack() {
          Circle().width(40).height(40).fill(THEME.primarySoft);
          Image(CharacterIcon.cinnamoroll).width(30).height(30).borderRadius(15).objectFit(ImageFit.Cover);
        }.onClick(() => { router.back(); });

        Column({ space: 2 }) {
          Text('修改密码').fontSize(20).fontWeight(FontWeight.Bold).fontColor(THEME.textMain);
          Text('设置新的登录密码').fontSize(12).fontColor(THEME.textSub);
        }.layoutWeight(1).alignItems(HorizontalAlign.Center);

        Blank().width(40);
      }.width('100%').padding({ left: 16, right: 16, top: 16 });

      Column() {
        Stack() {
          Circle().width(80).height(80).fill(getCharacterColorSoft(this.globalData.characterKey));
          Image(iconByKey(this.globalData.characterKey)).width(60).height(60).borderRadius(30).objectFit(ImageFit.Cover);
        }
        .margin({ top: 16, bottom: 16 })
        .opacity(this.fadeIn ? 1 : 0)
        .scale(this.fadeIn ? { x: 1, y: 1 } : { x: 0.5, y: 0.5 })
        .animation({ duration: 800, curve: Curve.EaseOut });

        Text('请输入密码信息')
          .fontSize(14)
          .fontColor(THEME.textSub)
          .margin({ bottom: 20 });

        Column({ space: 18 }) {
          this.inputField('原密码', '请输入当前密码', true, this.oldPassword, (val: string) => {
            this.oldPassword = val;
          })

          this.inputField('新密码', '请设置新密码（至少6位）', true, this.newPassword, (val: string) => {
            this.newPassword = val;
          })

          this.inputField('确认新密码', '请再次输入新密码', true, this.confirmPassword, (val: string) => {
            this.confirmPassword = val;
          })

          Button('确认修改')
            .width('100%')
            .height(52)
            .backgroundColor(getCharacterColorDeep(this.globalData.characterKey))
            .fontColor('#FFFFFF')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .borderRadius(26)
            .margin({ top: 12 })
            .shadow({ radius: 8, color: getCharacterColorSoft(this.globalData.characterKey), offsetX: 0, offsetY: 4 })
            .scale(this.btnScale ? { x: 1, y: 1 } : { x: 0.8, y: 0.8 })
            .opacity(this.btnScale ? 1 : 0)
            .animation({ duration: 600, curve: Curve.EaseOut, delay: 100 })
            .onClick(() => {
              this.onChangePassword();
            })
        }
        .width('88%')
        .opacity(this.fadeIn ? 1 : 0)
        .animation({ duration: 600, curve: Curve.EaseOut, delay: 200 });
      }
      .width('100%')
      .flexGrow(1)
      .alignItems(HorizontalAlign.Center);

      Blank().height(20);
    }
    .width('100%')
    .height('100%')
    .backgroundColor(getThemeBgColor(this.themeBgKey || this.globalData.characterKey))
  }
}