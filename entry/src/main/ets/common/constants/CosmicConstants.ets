/**
 * 宇宙物理和视觉常量
 */
export class CosmicConstants {
  // ========== 宇宙空间尺寸 ==========
  /** 宇宙空间总宽度 */
  static readonly COSMOS_WIDTH: number = 2000
  /** 宇宙空间总高度 */
  static readonly COSMOS_HEIGHT: number = 2000
  /** 宇宙深度范围 */
  static readonly COSMOS_DEPTH_MIN: number = 0
  static readonly COSMOS_DEPTH_MAX: number = 10

  // ========== 相机默认值 ==========
  /** 默认相机Z位置 */
  static readonly DEFAULT_CAMERA_Z: number = 500
  /** 透视焦距（越小透视感越强） */
  static readonly FOCAL_LENGTH: number = 350
  /** 最小相机距离（最大放大） */
  static readonly MIN_CAMERA_Z: number = 80
  /** 最大相机距离（最大缩小） */
  static readonly MAX_CAMERA_Z: number = 2000

  // ========== 缩放阈值（LOD） ==========
  /** 低于此值只渲染星系 */
  static readonly LOD_GALAXY_ONLY: number = 0.25
  /** 高于此值渲染恒星 */
  static readonly LOD_STARS_VISIBLE: number = 0.35
  /** 高于此值渲染行星 */
  static readonly LOD_PLANETS_VISIBLE: number = 0.7
  /** 高于此值显示标签 */
  static readonly LOD_LABELS_VISIBLE: number = 0.4

  // ========== 星系布局 ==========
  /** 星系间距（在宇宙空间中） */
  static readonly GALAXY_SPACING: number = 400
  /** 星系默认半径 */
  static readonly GALAXY_DEFAULT_SIZE: number = 80
  /** 用户星系位置 X */
  static readonly USER_GALAXY_X: number = 700
  /** 用户星系位置 Y */
  static readonly USER_GALAXY_Y: number = -500
  /** 星系中心X偏移（从-800开始排列） */
  static readonly GALAXY_LAYOUT_START_X: number = -600

  // ========== 恒星星系内布局 ==========
  /** 恒星轨道半径范围（相对于星系中心） */
  static readonly STAR_ORBIT_MIN: number = 20
  static readonly STAR_ORBIT_MAX: number = 150
  /** 恒星默认半径 */
  static readonly STAR_DEFAULT_SIZE: number = 10
  /** 超巨星半径 */
  static readonly STAR_SUPERGIANT_SIZE: number = 18
  /** 巨星半径 */
  static readonly STAR_GIANT_SIZE: number = 14
  /** 中子星半径 */
  static readonly STAR_NEUTRON_SIZE: number = 6

  // ========== 行星布局 ==========
  /** 行星轨道半径范围（相对于恒星） */
  static readonly PLANET_ORBIT_MIN: number = 15
  static readonly PLANET_ORBIT_MAX: number = 60
  /** 行星默认半径 */
  static readonly PLANET_DEFAULT_SIZE: number = 5

  // ========== 渲染质量 ==========
  /** 背景星星数量 */
  static readonly BACKGROUND_STAR_COUNT: number = 400
  /** 星系粒子数量 */
  static readonly GALAXY_PARTICLE_COUNT: number = 200
  /** 星云粒子数量 */
  static readonly NEBULA_PARTICLE_COUNT: number = 150
  /** 渲染帧间隔（毫秒） */
  static readonly FRAME_INTERVAL: number = 16
  /** 最大同时显示标签数 */
  static readonly MAX_LABELS: number = 8

  // ========== 动画 ==========
  /** 星云漂移速度 */
  static readonly NEBULA_DRIFT_SPEED: number = 0.02
  /** 粒子闪烁频率 */
  static readonly PARTICLE_TWINKLE_RATE: number = 0.003
  /** 超巨星脉冲频率 */
  static readonly SUPERGIANT_PULSE_RATE: number = 0.004

  // ========== 星系类型颜色映射 ==========
  static readonly GALAXY_COLORS: Record<string, { color: string, glowColor: string }> = {
    '唐代': { color: '#E8A87C', glowColor: '#F4C7A8' },
    '宋代': { color: '#88B8D0', glowColor: '#B8D8E8' },
    '元代': { color: '#C08060', glowColor: '#D8A880' },
    '明代': { color: '#90A0B0', glowColor: '#B0C0D0' },
    '清代': { color: '#A0A888', glowColor: '#C0C8A8' },
    '当代': { color: '#FF6B9D', glowColor: '#FF9BBC' }
  }

  // ========== 行星类型颜色映射 ==========
  static readonly PLANET_COLORS: Record<string, { color: string, glowColor: string }> = {
    'TERRESTRIAL': { color: '#8B7355', glowColor: '#A08060' },
    'GAS_GIANT': { color: '#C8A86E', glowColor: '#E0C080' },
    'ICE_WORLD': { color: '#88CCEE', glowColor: '#AAEEFF' },
    'LAVA_WORLD': { color: '#E04444', glowColor: '#FF6644' },
    'OCEAN_WORLD': { color: '#4488CC', glowColor: '#66AAEE' },
    'USER_PLANET': { color: '#CC66AA', glowColor: '#EE88CC' }
  }

  // ========== 恒星类型颜色映射 ==========
  static readonly STAR_COLORS: Record<string, { color: string, glowColor: string }> = {
    'MAIN_SEQUENCE': { color: '#FFE8A0', glowColor: '#FFD700' },
    'GIANT': { color: '#FFCC66', glowColor: '#FF9900' },
    'SUPERGIANT': { color: '#FFD700', glowColor: '#FF8800' },
    'NEUTRON': { color: '#CCDDFF', glowColor: '#88AAFF' },
    'NEBULA': { color: '#FF88CC', glowColor: '#FF44AA' }
  }
}
