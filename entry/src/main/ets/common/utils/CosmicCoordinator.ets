import { CosmicConstants } from '../constants/CosmicConstants'
import { MathUtils } from './MathUtils'

/**
 * 宇宙坐标投影器
 * 负责3D宇宙坐标→2D屏幕坐标的透视投影
 * 以及相机平移/缩放/命中检测
 */
export class CosmicCoordinator {
  /** 相机在3D空间中的X位置 */
  cameraX: number = 0
  /** 相机在3D空间中的Y位置 */
  cameraY: number = 0
  /** 相机距离原点的距离（Z轴） */
  cameraZ: number = CosmicConstants.DEFAULT_CAMERA_Z
  /** 视口宽度 */
  viewportWidth: number = 360
  /** 视口高度 */
  viewportHeight: number = 780
  /** 透视焦距 */
  focalLength: number = CosmicConstants.FOCAL_LENGTH

  /**
   * 3D → 2D 透视投影
   * @returns [screenX, screenY, scale] 其中scale是深度缩放因子
   */
  project3Dto2D(worldX: number, worldY: number, worldZ: number): [number, number, number] {
    // 平移到相机空间
    const dx = worldX - this.cameraX
    const dy = worldY - this.cameraY
    // 相机到物体的距离（正数）
    const dist = Math.max(1, this.cameraZ - worldZ)

    // 标准透视投影：scale = focalLength / distance
    const scale = this.focalLength / dist

    const screenX = this.viewportWidth / 2 + dx * scale
    const screenY = this.viewportHeight / 2 + dy * scale

    return [screenX, screenY, scale]
  }

  /**
   * 平移相机（由拖拽手势触发）
   */
  pan(deltaX: number, deltaY: number): void {
    const zoomLevel = this.getZoomLevel()
    // 放大时平移速度降低（因为视野更窄）
    const speed = 1.2 / zoomLevel
    this.cameraX -= deltaX * speed
    this.cameraY -= deltaY * speed
  }

  /**
   * 缩放相机（由双指缩放手势触发）
   */
  zoom(factor: number): void {
    this.cameraZ = MathUtils.clamp(
      this.cameraZ / factor,
      CosmicConstants.MIN_CAMERA_Z,
      CosmicConstants.MAX_CAMERA_Z
    )
  }

  /**
   * 获取当前缩放级别（归一化0~1，1=最大放大）
   */
  getZoomLevel(): number {
    const range = CosmicConstants.MAX_CAMERA_Z - CosmicConstants.MIN_CAMERA_Z
    const position = CosmicConstants.MAX_CAMERA_Z - this.cameraZ
    return MathUtils.clamp(position / range, 0.05, 1.0)
  }

  /**
   * 命中检测：找到离点击位置最近的天体
   * @returns 天体ID和类型，如果没有命中则返回null
   */
  hitTest(
    screenX: number,
    screenY: number,
    entities: HitTestEntity[],
    hitRadius: number = 30
  ): HitTestResult | null {
    let closestId: number = -1
    let closestType: string = ''
    let closestDist: number = hitRadius

    for (const entity of entities) {
      const projected = this.project3Dto2D(
        entity.positionX, entity.positionY, entity.positionZ
      )
      const ex = projected[0]
      const ey = projected[1]
      const sc = projected[2]
      const dist = MathUtils.distance(screenX, screenY, ex, ey)
      const effectiveRadius = entity.size * sc + 10  // 添加10px缓冲区

      if (dist < effectiveRadius && dist < closestDist) {
        closestDist = dist
        closestId = entity.id
        closestType = entity.type
      }
    }

    return closestId >= 0 ? { id: closestId, type: closestType } : null
  }

  /**
   * 重置相机到默认位置
   */
  resetCamera(): void {
    this.cameraX = 0
    this.cameraY = 0
    this.cameraZ = CosmicConstants.DEFAULT_CAMERA_Z
  }

  /**
   * 将相机聚焦到某个坐标
   */
  focusOn(x: number, y: number, targetZ: number = 200): void {
    // 平滑过渡的目标值（由外部动画驱动）
    this.cameraX = x
    this.cameraY = y
    this.cameraZ = targetZ
  }
}

/**
 * 用于命中检测的实体（最简表示）
 */
export interface HitTestEntity {
  id: number
  type: string
  positionX: number
  positionY: number
  positionZ: number
  size: number
}

/**
 * 命中检测结果
 */
export interface HitTestResult {
  id: number
  type: string
}
