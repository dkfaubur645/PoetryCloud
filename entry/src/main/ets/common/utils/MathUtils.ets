/**
 * 数学工具函数
 */

export class MathUtils {
  /**
   * 将角度值转换为弧度
   */
  static toRadians(degrees: number): number {
    return degrees * (Math.PI / 180)
  }

  /**
   * 将弧度值转换为角度
   */
  static toDegrees(radians: number): number {
    return radians * (180 / Math.PI)
  }

  /**
   * 线性插值
   */
  static lerp(a: number, b: number, t: number): number {
    return a + (b - a) * t
  }

  /**
   * 将值限制在 [min, max] 范围内
   */
  static clamp(value: number, min: number, max: number): number {
    return Math.max(min, Math.min(max, value))
  }

  /**
   * 将值从一个范围映射到另一个范围
   */
  static map(value: number, inMin: number, inMax: number, outMin: number, outMax: number): number {
    return outMin + (outMax - outMin) * ((value - inMin) / (inMax - inMin))
  }

  /**
   * 计算两点之间的距离
   */
  static distance(x1: number, y1: number, x2: number, y2: number): number {
    const dx = x2 - x1
    const dy = y2 - y1
    return Math.sqrt(dx * dx + dy * dy)
  }

  /**
   * 计算伪随机数（基于种子的确定性随机）
   * 用于保证星系形态在每帧渲染中保持一致
   */
  static seededRandom(seed: number): () => number {
    let s = seed
    return () => {
      s = (s * 16807 + 0) % 2147483647
      return (s - 1) / 2147483646
    }
  }

  /**
   * 平滑缓动函数（ease-in-out）
   */
  static easeInOut(t: number): number {
    return t < 0.5 ? 2 * t * t : -1 + (4 - 2 * t) * t
  }

  /**
   * 平滑缓动（ease-out）
   */
  static easeOut(t: number): number {
    return 1 - Math.pow(1 - t, 3)
  }

  /**
   * 圆形缓动
   */
  static easeOutCirc(t: number): number {
    return Math.sqrt(1 - Math.pow(t - 1, 2))
  }
}
