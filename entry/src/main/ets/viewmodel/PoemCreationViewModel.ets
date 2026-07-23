import { Poem } from '../model/Poem'
import { PlanetType } from '../model/CosmicEntity'
import relationalStore from '@ohos.data.relationalStore'
import { DatabaseManager } from '../common/database/DatabaseManager'
import { PoemDao } from '../common/database/PoemDao'
import { CosmicLayoutEngine, Position3D, GalaxyLayoutResult } from '../service/CosmicLayoutEngine'
import { CosmicConstants } from '../common/constants/CosmicConstants'

export interface ValidationResult {
  valid: boolean
  message: string
}

export interface PublishResult {
  success: boolean
  message: string
}

@Observed
export class PoemCreationViewModel {
  title: string = ''
  content: string = ''
  authorName: string = ''
  selectedDynasty: number = 0
  selectedTag: string = ''
  planetType: PlanetType = PlanetType.USER_PLANET
  isPublishing: boolean = false
  publishSuccess: boolean = false
  private poemDao: PoemDao | null = null
  private layoutEngine: CosmicLayoutEngine = new CosmicLayoutEngine()
  private currentUserId: number = 1
  dynastyOptions: string[] = ['唐代', '宋代', '元代', '明代', '清代', '当代']
  tagOptions: string[] = ['五言绝句', '七言绝句', '五言律诗', '七言律诗', '五言古诗', '七言古诗', '词', '散曲', '现代诗', '自由体']

  validate(): ValidationResult {
    const vr: ValidationResult = { valid: true, message: '' }
    if (!this.title.trim()) { vr.valid = false; vr.message = '请输入诗名'; return vr }
    if (this.title.trim().length > 50) { vr.valid = false; vr.message = '诗名过长'; return vr }
    if (!this.content.trim()) { vr.valid = false; vr.message = '请输入诗词正文'; return vr }
    if (this.content.trim().length < 4) { vr.valid = false; vr.message = '诗词正文太短'; return vr }
    if (!this.authorName.trim()) { vr.valid = false; vr.message = '请留下你的署名'; return vr }
    return vr
  }

  inferPlanetType(): void {
    const len: number = this.content.length
    if (len > 100) { this.planetType = PlanetType.GAS_GIANT }
    else if (this.content.includes('月') || this.content.includes('雪')) { this.planetType = PlanetType.ICE_WORLD }
    else if (this.content.includes('火') || this.content.includes('怒') || this.content.includes('战') || this.content.includes('烈')) { this.planetType = PlanetType.LAVA_WORLD }
    else if (this.content.includes('水') || this.content.includes('江') || this.content.includes('海') || this.content.includes('流')) { this.planetType = PlanetType.OCEAN_WORLD }
    else { this.planetType = PlanetType.USER_PLANET }
  }

  async publishPoem(): Promise<PublishResult> {
    const validation: ValidationResult = this.validate()
    if (!validation.valid) { const pr: PublishResult = { success: false, message: validation.message }; return pr }
    this.isPublishing = true
    this.inferPlanetType()
    try {
      const store: relationalStore.RdbStore | null = DatabaseManager.getInstance().getStore()
      if (!store) { const pr: PublishResult = { success: false, message: '数据库未就绪' }; return pr }
      this.poemDao = new PoemDao(store)
      const galaxyLayout: GalaxyLayoutResult = this.layoutEngine.getUserGalaxyLayout()
      const poemIndex: number = await this.getUserPoemCount()
      const planetPos: Position3D = this.layoutEngine.getPlanetAroundStarPosition(poemIndex, Math.max(poemIndex + 1, 1), galaxyLayout.x, galaxyLayout.y)
      const now: number = Date.now()
      const poem: Poem = new Poem()
      poem.title = this.title.trim(); poem.poetId = 0; poem.dynastyId = 0; poem.content = this.content.trim()
      poem.tags = (this.selectedTag || '自由体') + ',' + this.authorName.trim()
      poem.appreciation = ''; poem.isUserCreated = true; poem.userId = this.currentUserId; poem.createdAt = now
      poem.positionX = planetPos.x; poem.positionY = planetPos.y; poem.positionZ = planetPos.z
      poem.size = 5 + Math.min(this.content.trim().length / 30, 10)
      poem.color = this.getPlanetColor(); poem.glowColor = this.getPlanetGlowColor()
      poem.rotationSpeed = 0.3 + Math.random() * 1.5; poem.likeCount = 0; poem.planetType = this.planetType
      await this.poemDao.insertPoem(poem)
      this.publishSuccess = true
      const pr: PublishResult = { success: true, message: '你的诗已化为星辰' }
      return pr
    } catch (_e) {
      const pr: PublishResult = { success: false, message: '发布失败' }
      return pr
    } finally { this.isPublishing = false }
  }

  private async getUserPoemCount(): Promise<number> {
    if (!this.poemDao) return 0
    try { return (await this.poemDao.getPoemsByUserId(this.currentUserId)).length } catch (_e) { return 0 }
  }

  private getPlanetColor(): string { const pair = CosmicConstants.PLANET_COLORS[this.planetType]; return pair ? pair.color : '#CC66AA' }
  private getPlanetGlowColor(): string { const pair = CosmicConstants.PLANET_COLORS[this.planetType]; return pair ? pair.glowColor : '#EE88CC' }

  resetForm(): void { this.title = ''; this.content = ''; this.authorName = ''; this.selectedTag = ''; this.planetType = PlanetType.USER_PLANET; this.publishSuccess = false }
}
