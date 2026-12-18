// 三丽鸥可爱治愈主题 - 统一颜色、表情、角色图片资源出口
// 被所有页面与组件引用：THEME.xxx / CUTE_EMOJIS / CharacterIcon.*

export interface ThemeColors {
  primary: string;
  primaryDeep: string;
  primarySoft: string;
  primaryBg: string;
  pink: string;
  pinkDeep: string;
  pinkSoft: string;
  yellow: string;
  yellowSoft: string;
  green: string;
  greenDeep: string;
  greenSoft: string;
  success: string;
  purple: string;
  purpleDeep: string;
  purpleSoft: string;
  pinkDeepSoft: string;
  textMain: string;
  textSub: string;
  textHint: string;
  card: string;
  divider: string;
  warning: string;
  error: string;
  mibai:string;
}

export const THEME: ThemeColors = {
  // 蓝色系（主色 / 玉桂狗）
  primary: '#A7D8FF',
  primaryDeep: '#69B3FF',
  primarySoft: '#E8F4FF',
  primaryBg: '#F7FBFF',
  // 粉色系（美乐蒂）
  pink: '#FFB8D0',
  pinkDeep: '#FF8EAF',
  pinkSoft: '#FFE4EC',
  // 黄色系（布丁狗）
  yellow: '#FFE89E',
  yellowSoft: '#FFF6D9',
  // 绿色系（帕恰狗 / 完成色）
  green: '#B5E8C8',
  greenDeep: '#7BC79B',
  greenSoft: '#E8F8ED',
  success: '#7BC79B',
  // 紫色系（库洛米）
  purple: '#C9B5E8',
  purpleDeep: '#9B7ECC',
  purpleSoft: '#F1EAFF',
  // 深粉色系（HelloKitty）
  pinkDeepSoft: '#FFE8EF',
  //米白
  mibai:'FAF0E6',
  // 文本颜色
  textMain: '#4A6A8A',
  textSub: '#8AA3BD',
  textHint: '#B8C8D8',
  // 卡片与分隔线
  card: '#FFFFFF',
  divider: '#E8F0F8',
  // 状态
  warning: '#FFB870',
  error: '#FF9DB0'
};

// 三丽鸥角色图片资源（resources/base/media 下对应的 .png / .jpg）
// 注意：必须与 resources/base/media 下的真实文件名一致（不带扩展名）
export class CharacterIcon {
  static get cinnamoroll(): Resource { return $r('app.media.cinnamoroll'); } // 玉桂狗（蓝）
  static get melody(): Resource { return $r('app.media.melody'); }          // 美乐蒂（粉）
  static get kuromi(): Resource { return $r('app.media.kuromi'); }          // 库洛米（紫）
  static get pochacco(): Resource { return $r('app.media.pochacco'); }      // 帕恰狗（绿/黄）
  static get pudding(): Resource { return $r('app.media.pudding'); }        // 布丁狗（黄）
  static get hellokitty(): Resource { return $r('app.media.hellokitty'); }  // HelloKitty（粉白）
  static get d(): Resource { return $r('app.media.d'); } //黄白
  static get b(): Resource { return $r('app.media.b'); } //粉白
  static get k(): Resource { return $r('app.media.k'); } //紫
  static get f(): Resource { return $r('app.media.f'); } //
  static get g(): Resource { return $r('app.media.g'); } //
  static get a(): Resource { return $r('app.media.a'); } //
}

// 角色-颜色映射（用于卡片底色 / 圆点装饰）
export interface CharacterColorMap {
  cinnamoroll: string;
  melody: string;
  kuromi: string;
  pochacco: string;
  pudding: string;
  hellokitty: string;
}

export interface ThemeBgColorMap {
  cinnamoroll: string;
  melody: string;
  kuromi: string;
  pochacco: string;
  pudding: string;
  hellokitty: string;
}

export const CharacterColor: CharacterColorMap = {
  cinnamoroll: THEME.primary,
  melody: THEME.pink,
  kuromi: THEME.purple,
  pochacco: THEME.green,
  pudding: THEME.yellow,
  hellokitty: THEME.pinkDeep
};

// 通过角色 key 安全获取颜色的工具函数（浅色：底色/软底）
export function getCharacterColor(key?: string): string {
  if (!key) return THEME.primary;
  switch (key) {
    case 'melody': return THEME.pink;
    case 'kuromi': return THEME.purple;
    case 'pochacco': return THEME.green;
    case 'pudding': return THEME.yellow;
    case 'hellokitty': return THEME.pinkDeep;
    case 'cinnamoroll':
    default: return THEME.primary;
  }
}

// 通过角色 key 获取对应深色（用于按钮背景/选中描边/强对比元素）
export function getCharacterColorDeep(key?: string): string {
  if (!key) return THEME.primaryDeep;
  switch (key) {
    case 'melody': return THEME.pinkDeep;
    case 'kuromi': return '#9B7ECC';
    case 'pochacco': return THEME.greenDeep;
    case 'pudding': return THEME.warning;
    case 'hellokitty': return '#E87A9A';
    case 'cinnamoroll':
    default: return THEME.primaryDeep;
  }
}

// 通过角色 key 获取对应低饱和度颜色（用于选中背景等柔和元素）
export function getCharacterColorSoft(key?: string): string {
  if (!key) return THEME.primarySoft;
  switch (key) {
    case 'melody': return THEME.pinkSoft;
    case 'kuromi': return THEME.purpleSoft;
    case 'pochacco': return THEME.greenSoft;
    case 'pudding': return THEME.yellowSoft;
    case 'hellokitty': return THEME.pinkDeepSoft;
    case 'cinnamoroll':
    default: return THEME.primarySoft;
  }
}

// 可爱表情符号集合（用于 toast 文案，不是 UI 装饰图片）
export const CUTE_EMOJIS: string[] = [
  '(≧◡≦)',
  '(๑•̀ㅂ•́)و✧',
  '(｡･ω･｡)ﾉ♡',
  '(づ｡◕‿‿◕｡)づ',
  '(●´ω｀●)',
  '(・ω・)',
  '(≧∇≦)ﾉ',
  '(⁄ ⁄•⁄ω⁄•⁄ ⁄)'
];

export function randomCute(): string {
  return CUTE_EMOJIS[Math.floor(Math.random() * CUTE_EMOJIS.length)];
}

// 随机返回一个角色图标资源（用于任务卡片的装饰头像）
export function randomCharacterIcon(): Resource {
  const pool: Resource[] = [
    CharacterIcon.cinnamoroll,
    CharacterIcon.melody,
    CharacterIcon.kuromi,
    CharacterIcon.pochacco,
    CharacterIcon.pudding,
    CharacterIcon.hellokitty
  ];
  return pool[Math.floor(Math.random() * pool.length)];
}

export function randomCharacterKey(): string {
  const pool: string[] = ['cinnamoroll', 'melody', 'kuromi', 'pochacco', 'pudding', 'hellokitty'];
  return pool[Math.floor(Math.random() * pool.length)];
}

export const ThemeBgColors: ThemeBgColorMap = {
  cinnamoroll: '#F7FBFF',
  melody: '#FFF7FB',
  kuromi: '#FAF7FF',
  pochacco: '#F6FFFB',
  pudding: '#FFFBF0',
  hellokitty: '#FFF7FA'
};

export function getThemeBgColor(key?: string): string {
  if (!key) return ThemeBgColors.cinnamoroll;
  switch (key) {
    case 'melody': return ThemeBgColors.melody;
    case 'kuromi': return ThemeBgColors.kuromi;
    case 'pochacco': return ThemeBgColors.pochacco;
    case 'pudding': return ThemeBgColors.pudding;
    case 'hellokitty': return ThemeBgColors.hellokitty;
    case 'cinnamoroll':
    default: return ThemeBgColors.cinnamoroll;
  }
}
