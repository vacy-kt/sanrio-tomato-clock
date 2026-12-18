export interface AnimationOptions {
  duration?: number;
  curve?: Curve;
  delay?: number;
  iterations?: number;
  playMode?: PlayMode;
  onFinish?: () => void;
}

export const ANIM_DURATION = {
  FAST: 200,
  NORMAL: 300,
  SLOW: 500,
  LARGE: 800,
  XLARGE: 1000
};

export const ANIM_CURVE = {
  EASE_OUT: Curve.EaseOut,
  EASE_IN: Curve.EaseIn,
  EASE_IN_OUT: Curve.EaseInOut,
  LINEAR: Curve.Linear,
  SPRING: Curve.Spring(0.5, 0.3),
  BOUNCE: Curve.Bounce
};

export function createDefaultOptions(options?: Partial<AnimationOptions>): AnimationOptions {
  return {
    duration: options?.duration ?? ANIM_DURATION.NORMAL,
    curve: options?.curve ?? ANIM_CURVE.EASE_OUT,
    delay: options?.delay ?? 0,
    iterations: options?.iterations ?? 1,
    playMode: options?.playMode ?? PlayMode.Normal,
    onFinish: options?.onFinish ?? undefined
  };
}

export function staggeredDelay(index: number, baseDelay: number = 100): number {
  return index * baseDelay;
}

export function easeOutCubic(t: number): number {
  return 1 - Math.pow(1 - t, 3);
}

export function easeInOutCubic(t: number): number {
  return t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2;
}