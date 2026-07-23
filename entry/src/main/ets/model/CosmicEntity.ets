/**
 * 宇宙实体基础接口
 * 所有宇宙中的天体（星系/恒星/行星）都实现此接口
 */
export interface CosmicEntity {
  id: number
  type: EntityType
  name: string
  /** 3D宇宙坐标 X */
  positionX: number
  /** 3D宇宙坐标 Y */
  positionY: number
  /** 3D宇宙坐标 Z（深度层，0=近，10=远） */
  positionZ: number
  /** 视觉半径 */
  size: number
  /** 天体颜色 */
  color: string
  /** 光晕颜色 */
  glowColor: string
  /** 自转/公转速度（度/秒） */
  rotationSpeed: number
}

/**
 * 宇宙实体类型
 */
export enum EntityType {
  GALAXY = 'GALAXY',
  STAR = 'STAR',
  PLANET = 'PLANET'
}

/**
 * 星系形态
 */
export enum GalaxyShape {
  /** 螺旋星系 — 唐代（宏伟螺旋） */
  SPIRAL = 'SPIRAL',
  /** 椭圆星系 — 宋代（雅致椭圆） */
  ELLIPTICAL = 'ELLIPTICAL',
  /** 不规则星系 — 元代（戏剧化不规则） */
  IRREGULAR = 'IRREGULAR',
  /** 环形星系 — 用户星系 */
  RING = 'RING'
}

/**
 * 恒星类型 — 代表诗人的重要程度和风格
 */
export enum StarType {
  /** 主序星 — 一般诗人 */
  MAIN_SEQUENCE = 'MAIN_SEQUENCE',
  /** 巨星 — 高产诗人（杜甫、白居易） */
  GIANT = 'GIANT',
  /** 超巨星 — 顶流诗人（李白） */
  SUPERGIANT = 'SUPERGIANT',
  /** 中子星 — 短命天才型诗人 */
  NEUTRON = 'NEUTRON',
  /** 星云 — 用户创建的诗人 */
  NEBULA = 'NEBULA'
}

/**
 * 行星类型 — 代表诗歌风格和属性
 */
export enum PlanetType {
  /** 类地行星 — 标准诗歌 */
  TERRESTRIAL = 'TERRESTRIAL',
  /** 气态巨行星 — 长篇叙事诗 */
  GAS_GIANT = 'GAS_GIANT',
  /** 冰世界 — 清丽婉约短诗 */
  ICE_WORLD = 'ICE_WORLD',
  /** 熔岩世界 — 豪迈激烈诗 */
  LAVA_WORLD = 'LAVA_WORLD',
  /** 海洋世界 — 流畅抒情诗 */
  OCEAN_WORLD = 'OCEAN_WORLD',
  /** 用户行星 — 用户创作诗（彩虹光泽） */
  USER_PLANET = 'USER_PLANET'
}
