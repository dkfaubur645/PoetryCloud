import { CosmicConstants } from '../common/constants/CosmicConstants'

/**
 * 宇宙空间布局引擎
 * 负责将抽象数据映射到3D宇宙空间坐标
 */
export class CosmicLayoutEngine {

  /**
   * 根据文件名获取星系在宇宙空间中的布局
   */
  getGalaxyLayout(fileName: string): GalaxyLayoutResult {
    const layouts: Record<string, GalaxyLayoutResult> = {
      'dynasties_tang.json': {
        x: -500, y: -300, z: 2,
        color: '#E8A87C', glowColor: '#F4C7A8',
        shape: 'SPIRAL'
      },
      'dynasties_song.json': {
        x: 200, y: -150, z: 4,
        color: '#88B8D0', glowColor: '#B8D8E8',
        shape: 'ELLIPTICAL'
      },
      'dynasties_yuan.json': {
        x: -200, y: 300, z: 6,
        color: '#C08060', glowColor: '#D8A880',
        shape: 'IRREGULAR'
      },
      'dynasties_ming.json': {
        x: 500, y: 200, z: 3,
        color: '#90A0B0', glowColor: '#B0C0D0',
        shape: 'SPIRAL'
      },
      'dynasties_qing.json': {
        x: -450, y: 400, z: 5,
        color: '#A0A888', glowColor: '#C0C8A8',
        shape: 'ELLIPTICAL'
      }
    }

    return layouts[fileName] || {
      x: Math.random() * 800 - 400,
      y: Math.random() * 800 - 400,
      z: 3,
      color: '#888888',
      glowColor: '#AAAAAA',
      shape: 'IRREGULAR'
    }
  }

  /**
   * 计算恒星在星系中的位置
   * 使用斐波那契球分布使恒星均匀分布在星系范围内
   */
  getStarInGalaxyPosition(
    index: number,
    total: number,
    galaxyCenterX: number,
    galaxyCenterY: number,
    galaxySize: number
  ): Position3D {
    // 斐波那契球面分布
    const phi = Math.acos(1 - 2 * (index + 0.5) / total)
    const theta = Math.PI * (1 + Math.sqrt(5)) * index

    // 将球面映射到2D平面（星系盘），添加随机扰动
    const radius = galaxySize * (0.15 + 0.85 * Math.sin(phi))
    const angle = theta

    const x = galaxyCenterX + Math.cos(angle) * radius + (Math.random() - 0.5) * galaxySize * 0.15
    const y = galaxyCenterY + Math.sin(angle) * radius * 0.6 + (Math.random() - 0.5) * galaxySize * 0.1
    const z = 2 + (index % 5) * 0.5  // 浅层深度变化

    return { x, y, z }
  }

  /**
   * 计算行星在恒星系中的位置
   * 行星在恒星周围的圆形轨道上
   */
  getPlanetAroundStarPosition(
    index: number,
    total: number,
    starX: number,
    starY: number
  ): Position3D {
    // 轨道半径：越远的行星轨道越大
    const baseRadius = CosmicConstants.PLANET_ORBIT_MIN + index * 5
    const maxRadius = Math.min(baseRadius, CosmicConstants.PLANET_ORBIT_MAX)

    // 轨道角度
    const angle = (index / total) * Math.PI * 2 + Math.random() * 0.5

    const x = starX + Math.cos(angle) * maxRadius
    const y = starY + Math.sin(angle) * maxRadius
    const z = 1 + (index % 3) * 0.3

    return { x, y, z }
  }

  /**
   * 为用户星系计算布局
   */
  getUserGalaxyLayout(): GalaxyLayoutResult {
    return {
      x: CosmicConstants.USER_GALAXY_X,
      y: CosmicConstants.USER_GALAXY_Y,
      z: 1,
      color: '#FF6B9D',
      glowColor: '#FF9BBC',
      shape: 'RING'
    }
  }
}

/**
 * 星系布局结果
 */
export interface GalaxyLayoutResult {
  x: number
  y: number
  z: number
  color: string
  glowColor: string
  shape: string
}

/**
 * 3D位置
 */
export interface Position3D {
  x: number
  y: number
  z: number
}
