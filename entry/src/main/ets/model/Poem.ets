import { CosmicEntity, EntityType, PlanetType } from './CosmicEntity'

/**
 * 诗词 — 映射为行星
 * 一首诗 = 一颗行星
 */
@Observed
export class Poem implements CosmicEntity {
  id: number = 0
  type: EntityType = EntityType.PLANET
  /** 诗名 */
  title: string = ''
  /** 所属诗人ID */
  poetId: number = 0
  /** 所属朝代ID（反范式化，方便查询） */
  dynastyId: number = 0
  /** 诗词正文 */
  content: string = ''
  /** 标签（逗号分隔：思乡,月,五言绝句） */
  tags: string = ''
  /** 文学赏析 */
  appreciation: string = ''
  /** 是否为用户创作 */
  isUserCreated: boolean = false
  /** 作者用户ID（0=内置数据） */
  userId: number = 0
  /** 创作时间 */
  createdAt: number = 0
  /** 3D坐标（相对于所属恒星） */
  positionX: number = 0
  positionY: number = 0
  positionZ: number = 0
  /** 行星视觉半径 */
  size: number = 6
  /** 行星表面颜色 */
  color: string = '#88CCEE'
  /** 光晕色 */
  glowColor: string = '#AAEEFF'
  /** 公转速度 */
  rotationSpeed: number = 0.8
  /** 点赞数 */
  likeCount: number = 0
  /** 行星类型 */
  planetType: PlanetType = PlanetType.TERRESTRIAL
  /** 诗人姓名（查询时联表填充，不存库） */
  poetName: string = ''
  /** 朝代名（查询时联表填充，不存库） */
  dynastyName: string = ''

  /**
   * 实现 CosmicEntity.name — 返回诗词标题
   */
  get name(): string {
    return this.title
  }

  constructor(data?: Partial<Poem>) {
    if (data) {
      if (data.id !== undefined) this.id = data.id
      if (data.type !== undefined) this.type = data.type
      if (data.title !== undefined) this.title = data.title
      if (data.poetId !== undefined) this.poetId = data.poetId
      if (data.dynastyId !== undefined) this.dynastyId = data.dynastyId
      if (data.content !== undefined) this.content = data.content
      if (data.tags !== undefined) this.tags = data.tags
      if (data.appreciation !== undefined) this.appreciation = data.appreciation
      if (data.isUserCreated !== undefined) this.isUserCreated = data.isUserCreated
      if (data.userId !== undefined) this.userId = data.userId
      if (data.createdAt !== undefined) this.createdAt = data.createdAt
      if (data.positionX !== undefined) this.positionX = data.positionX
      if (data.positionY !== undefined) this.positionY = data.positionY
      if (data.positionZ !== undefined) this.positionZ = data.positionZ
      if (data.size !== undefined) this.size = data.size
      if (data.color !== undefined) this.color = data.color
      if (data.glowColor !== undefined) this.glowColor = data.glowColor
      if (data.rotationSpeed !== undefined) this.rotationSpeed = data.rotationSpeed
      if (data.likeCount !== undefined) this.likeCount = data.likeCount
      if (data.planetType !== undefined) this.planetType = data.planetType
      if (data.poetName !== undefined) this.poetName = data.poetName
      if (data.dynastyName !== undefined) this.dynastyName = data.dynastyName
    }
  }

  /**
   * 获取诗词首行（用于预览）
   */
  getFirstLine(): string {
    if (!this.content) return ''
    const lines = this.content.split('\n').filter(l => l.trim().length > 0)
    if (lines.length === 0) return ''
    // 取第一句（按标点分割）
    const first = lines[0].replace(/[，。！？；、,\.!\?;]/g, '')
    return first.length > 12 ? first.substring(0, 12) + '...' : first
  }
}
