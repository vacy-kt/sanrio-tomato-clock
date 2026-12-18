import router from '@ohos.router';

export function pushWithAnimation(url: string, params?: Record<string, Object>): void {
  const options: router.RouterOptions = {
    url: url,
    params: params || {},
    routeType: router.RouteType.Push,
    mode: router.RouterMode.Standard,
    animType: router.AnimType.RightSlide
  };
  try {
    router.pushUrl(options);
  } catch (e) {
    console.error('Router push error: ' + (e as Error).message);
  }
}

export function replaceWithAnimation(url: string, params?: Record<string, Object>): void {
  const options: router.RouterOptions = {
    url: url,
    params: params || {},
    routeType: router.RouteType.Replace,
    mode: router.RouterMode.Standard,
    animType: router.AnimType.RightSlide
  };
  try {
    router.replaceUrl(options);
  } catch (e) {
    console.error('Router replace error: ' + (e as Error).message);
  }
}

export function goBack(): void {
  try {
    router.back();
  } catch (e) {
    console.error('Router back error: ' + (e as Error).message);
  }
}