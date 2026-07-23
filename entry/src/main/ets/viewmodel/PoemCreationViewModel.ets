import { Poem } from '../model/Poem'
import { DatabaseManager } from '../common/database/DatabaseManager'
import { PoemDao } from '../common/database/PoemDao'
import { CosmicLayoutEngine } from '../service/CosmicLayoutEngine'
import { CosmicConstants } from '../common/constants/CosmicConstants'

/**
 * 诗词创作视图模型
 */
@Observed
export class PoemCreationViewModel {
  /** 诗名 */
  title: string = ''
  /** 诗词正文 */
  content: string = ''
  /** 署名 */
  authorName: string = ''
  /** 选择的朝代/流派 */
  selectedDynasty: number = 0
  /** 选择的流派标签 */
  selectedTag: string = ''
  /** 行星类型（根据内容自动推断） */
  planetType: string = 'USER_PLANET'
  /** 是否正在发布 */
  isPublishing: boolean = false
  /** 是否发布成功 */
  publishSuccess: boolean = false

  private poemDao: PoemDao | null = null
  private layoutEngine: CosmicLayoutEngine = new CosmicLayoutEngine()
  private currentUserId: number = 1  // 本地用户

  /** 可选朝代列表（用于选择器） */
  readonly dynastyOptions: string[] = ['唐代', '宋代', '元代', '明代', '清代', '当代']

  /** 体裁标签 */
  readonly tagOptions: string[] = [
    '五言绝句', '七言绝句', '五言律诗', '七言律诗',
    '五言古诗', '七言古诗', '词', '散曲', '现代诗', '自由体'
  ]

  /**
   * 验证输入
   */
  validate(): { valid: boolean, message: string } {
    if (!this.title.trim()) {
      return { valid: false, message: '请输入诗名' }
    }
    if (this.title.trim().length > 50) {
      return { valid: false, message: '诗名过长（最多50字）' }
    }
    if (!this.content.trim()) {
      return { valid: false, message: '请输入诗词正文' }
    }
    if (this.content.trim().length < 4) {
      return { valid: false, message: '诗词正文太短（至少4字）' }
    }
    if (!this.authorName.trim()) {
      return { valid: false, message: '请留下你的署名' }
    }
    return { valid: true, message: '' }
  }

  /**
   * 推断行星类型（基于内容长度和关键词）
   */
  inferPlanetType(): void {
    const len = this.content.length
    if (len > 100) {
      this.planetType = 'GAS_GIANT'
    } else if (this.content.includes('月') || this.content.includes('雪')) {
      this.planetType = 'ICE_WORLD'
    } else if (this.content.includes('火') || this.content.includes('怒') ||
      this.content.includes('战') || this.content.includes('烈')) {
      this.planetType = 'LAVA_WORLD'
    } else if (this.content.includes('水') || this.content.includes('江') ||
      this.content.includes('海') || this.content.includes('流')) {
      this.planetType = 'OCEAN_WORLD'
    } else {
      this.planetType = 'USER_PLANET'
    }
  }

  /**
   * 发布诗词
   */
  async publishPoem(): Promise<{ success: boolean, message: string }> {
    const validation = this.validate()
    if (!validation.valid) {
      return { success: false, message: validation.message }
    }

    this.isPublishing = true
    this.inferPlanetType()

    try {
      const store = DatabaseManager.getInstance().getStore()
      if (!store) {
        return { success: false, message: '数据库未就绪' }
      }

      this.poemDao = new PoemDao(store)

      // 获取用户星系布局
      const galaxyLayout = this.layoutEngine.getUserGalaxyLayout()
      const poemIndex = await this.getUserPoemCount()  // 当前用户已有诗的数量

      // 行星位置（在用户星系中）
      const planetPos = this.layoutEngine.getPlanetAroundStarPosition(
        poemIndex, Math.max(poemIndex + 1, 1),
        galaxyLayout.x, galaxyLayout.y
      )

      const now = Date.now()
      const poem = new Poem({
        title: this.title.trim(),
        poetId: 0,  // 用户创作无传统诗人
        dynastyId: 0,  // 用户星系
        content: this.content.trim(),
        tags: `${this.selectedTag || '自由体'},${this.authorName.trim()}`,
        appreciation: '',
        isUserCreated: true,
        userId: this.currentUserId,
        createdAt: now,
        positionX: planetPos.x,
        positionY: planetPos.y,
        positionZ: planetPos.z,
        size: 5 + Math.min(this.content.trim().length / 30, 10),
        color: this.getPlanetColor(),
        glowColor: this.getPlanetGlowColor(),
        rotationSpeed: 0.3 + Math.random() * 1.5,
        likeCount: 0,
        planetType: this.planetType
      })

      const poemId = await this.poemDao.insertPoem(poem)
      console.info(`[PoemCreationVM] Published poem ID: ${poemId}`)

      this.publishSuccess = true
      return { success: true, message: '你的诗已化为星辰 ✨' }
    } catch (e) {
      console.error(`[PoemCreationVM] Publish failed: ${JSON.stringify(e)}`)
      return { success: false, message: '发布失败，请重试' }
    } finally {
      this.isPublishing = false
    }
  }

  /**
   * 获取用户已发布的诗词数量
   */
  private async getUserPoemCount(): Promise<number> {
    if (!this.poemDao) return 0
    try {
      const poems = await this.poemDao.getPoemsByUserId(this.currentUserId)
      return poems.length
    } catch (e) {
      return 0
    }
  }

  private getPlanetColor(): string {
    const colors = CosmicConstants.PLANET_COLORS[this.planetType]
    return colors ? colors.color : '#CC66AA'
  }

  private getPlanetGlowColor(): string {
    const colors = CosmicConstants.PLANET_COLORS[this.planetType]
    return colors ? colors.glowColor : '#EE88CC'
  }

  /**
   * 重置表单
   */
  resetForm(): void {
    this.title = ''
    this.content = ''
    this.authorName = ''
    this.selectedTag = ''
    this.planetType = 'USER_PLANET'
    this.publishSuccess = false
  }
}
