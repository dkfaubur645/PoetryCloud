import { CosmicEntity, EntityType, GalaxyShape } from './CosmicEntity'

/**
 * 朝代/分类 — 映射为星系
 * 一个朝代 = 一片星系
 */
@Observed
export class Dynasty implements CosmicEntity {
  id: number = 0
  type: EntityType = EntityType.GALAXY
  name: string = ''
  /** 朝代名称 */
  dynastyName: string = ''
  /** 起始年份 */
  periodStart: number = 0
  /** 终止年份 */
  periodEnd: number = 0
  /** 朝代简介 */
  description: string = ''
  /** 3D坐标 */
  positionX: number = 0
  positionY: number = 0
  positionZ: number = 0
  /** 星系视觉半径 */
  size: number = 60
  /** 星系主色 */
  color: string = '#4A90D9'
  /** 光晕色 */
  glowColor: string = '#7AB8FF'
  /** 旋转速度 */
  rotationSpeed: number = 0.05
  /** 包含的诗人数量 */
  starCount: number = 0
  /** 包含的诗词总量 */
  poemCount: number = 0
  /** 星系形态 */
  galaxyShape: GalaxyShape = GalaxyShape.SPIRAL

  constructor(data?: Partial<Dynasty>) {
    if (data) {
      Object.assign(this, data)
    }
  }
}
