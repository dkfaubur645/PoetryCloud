import { CosmicEntity, EntityType, StarType } from './CosmicEntity'

/**
 * 诗人 — 映射为恒星
 * 一个诗人 = 一颗恒星
 */
@Observed
export class Poet implements CosmicEntity {
  id: number = 0
  type: EntityType = EntityType.STAR
  name: string = ''
  /** 字/号 */
  courtesyName: string = ''
  /** 所属朝代星系ID */
  dynastyId: number = 0
  /** 生平简介 */
  biography: string = ''
  /** 3D坐标（相对于所属星系中心） */
  positionX: number = 0
  positionY: number = 0
  positionZ: number = 0
  /** 恒星视觉半径 */
  size: number = 12
  /** 恒星颜色 */
  color: string = '#FFD700'
  /** 光晕色 */
  glowColor: string = '#FFA500'
  /** 旋转速度 */
  rotationSpeed: number = 0.3
  /** 诗词数量 */
  poemCount: number = 0
  /** 累计获赞 */
  totalLikes: number = 0
  /** 恒星类型 */
  starType: StarType = StarType.MAIN_SEQUENCE

  constructor(data?: Partial<Poet>) {
    if (data) {
      if (data.id !== undefined) this.id = data.id
      if (data.type !== undefined) this.type = data.type
      if (data.name !== undefined) this.name = data.name
      if (data.courtesyName !== undefined) this.courtesyName = data.courtesyName
      if (data.dynastyId !== undefined) this.dynastyId = data.dynastyId
      if (data.biography !== undefined) this.biography = data.biography
      if (data.positionX !== undefined) this.positionX = data.positionX
      if (data.positionY !== undefined) this.positionY = data.positionY
      if (data.positionZ !== undefined) this.positionZ = data.positionZ
      if (data.size !== undefined) this.size = data.size
      if (data.color !== undefined) this.color = data.color
      if (data.glowColor !== undefined) this.glowColor = data.glowColor
      if (data.rotationSpeed !== undefined) this.rotationSpeed = data.rotationSpeed
      if (data.poemCount !== undefined) this.poemCount = data.poemCount
      if (data.totalLikes !== undefined) this.totalLikes = data.totalLikes
      if (data.starType !== undefined) this.starType = data.starType
    }
  }
}
