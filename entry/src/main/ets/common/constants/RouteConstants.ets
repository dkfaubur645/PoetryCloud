/**
 * 路由路径常量
 */
export class RouteConstants {
  static readonly COSMOS_MAIN = 'cosmos_main'
  static readonly GALAXY_DETAIL = 'galaxy_detail'
  static readonly STAR_DETAIL = 'star_detail'
  static readonly PLANET_DETAIL = 'planet_detail'
  static readonly POEM_CREATION = 'poem_creation'
  static readonly USER_GALAXY = 'user_galaxy'
  static readonly CATEGORY_RANKING = 'category_ranking'
}

/**
 * 页面导航参数类型
 */
export interface GalaxyParams {
  galaxyId: number
}

export interface StarParams {
  starId: number
  galaxyId: number
}

export interface PlanetParams {
  planetId: number
  starId: number
}
