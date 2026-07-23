import { relationalStore } from '@kit.RelationalStore'
import { resourceManager } from '@kit.LocalizationKit'
import { common } from '@kit.AbilityKit'
import { util } from '@kit.ArkTS'
import { Dynasty } from '../../model/Dynasty'
import { Poet } from '../../model/Poet'
import { Poem } from '../../model/Poem'
import { CosmicLayoutEngine } from '../../service/CosmicLayoutEngine'
import { DatabaseConstants } from '../constants/DatabaseConstants'

/** Raw JSON data interfaces for strict-mode JSON.parse casting */
interface RawDynastyData {
  name?: string
  dynastyName?: string
  periodStart?: number
  periodEnd?: number
  description?: string
  size?: number
  color?: string
  glowColor?: string
  galaxyShape?: string
}

interface RawPoemData {
  title?: string
  content?: string
  tags?: string
  appreciation?: string
  planetType?: string
  color?: string
  glowColor?: string
}

interface RawPoetData {
  name?: string
  courtesyName?: string
  biography?: string
  starType?: string
  size?: number
  color?: string
  glowColor?: string
  poems?: RawPoemData[]
}

interface RawDataFile {
  dynasty?: RawDynastyData
  poets?: RawPoetData[]
}

/**
 * 数据导入器 — 负责将 rawfile 中的 JSON 数据导入到 SQLite
 */
export class DataImporter {
  private context: common.UIAbilityContext
  private store: relationalStore.RdbStore
  private layoutEngine: CosmicLayoutEngine

  /** rawfile 数据文件列表 */
  private static readonly DATA_FILES = [
    'dynasties_tang.json',
    'dynasties_song.json',
    'dynasties_yuan.json',
    'dynasties_ming.json',
    'dynasties_qing.json'
  ]

  constructor(context: common.UIAbilityContext, store: relationalStore.RdbStore) {
    this.context = context
    this.store = store
    this.layoutEngine = new CosmicLayoutEngine()
  }

  /**
   * 导入所有内置诗词数据
   * @returns 导入的诗词总数
   */
  async importAll(): Promise<number> {
    let totalPoems = 0

    for (const fileName of DataImporter.DATA_FILES) {
      try {
        const count = await this.importFile(fileName)
        totalPoems += count
        console.info(`[DataImporter] Imported ${count} poems from ${fileName}`)
      } catch (e: Error) {
        console.error(`[DataImporter] Failed to import ${fileName}: ${JSON.stringify(e)}`)
      }
    }

    console.info(`[DataImporter] Total imported: ${totalPoems} poems`)
    return totalPoems
  }

  /**
   * 导入单个 JSON 文件
   */
  private async importFile(fileName: string): Promise<number> {
    const rawFileData: Uint8Array = await this.context.resourceManager.getRawFileContent(
      `data/${fileName}`
    )

    const decoder = new util.TextDecoder('utf-8')
    const jsonStr: string = decoder.decodeToString(rawFileData)
    const data: RawDataFile = JSON.parse(jsonStr) as RawDataFile

    if (!data.dynasty || !data.poets) {
      throw new Error(`Invalid data format in ${fileName}`)
    }

    // 1. 为星系计算空间位置
    const galaxyLayout = this.layoutEngine.getGalaxyLayout(fileName)
    const dynastyData: RawDynastyData = data.dynasty as RawDynastyData
    const dynasty = new Dynasty({
      name: dynastyData.name || fileName,
      dynastyName: dynastyData.dynastyName || fileName,
      periodStart: dynastyData.periodStart || 0,
      periodEnd: dynastyData.periodEnd || 0,
      description: dynastyData.description || '',
      positionX: galaxyLayout.x,
      positionY: galaxyLayout.y,
      positionZ: galaxyLayout.z,
      size: dynastyData.size || 80,
      color: dynastyData.color || galaxyLayout.color,
      glowColor: dynastyData.glowColor || galaxyLayout.glowColor,
      galaxyShape: dynastyData.galaxyShape || galaxyLayout.shape,
      starCount: data.poets.length,
      poemCount: 0
    })

    // 统计诗词总数
    let totalPoemsInDynasty = 0
    for (const poetData of data.poets) {
      totalPoemsInDynasty += (poetData.poems || []).length
    }
    dynasty.poemCount = totalPoemsInDynasty

    // 2. 插入星系
    const dynastyId = await this.insertDynasty(dynasty)

    let poemCount = 0

    // 3. 遍历诗人
    for (let pi = 0; pi < data.poets.length; pi++) {
      const poetData: RawPoetData = data.poets[pi] as RawPoetData

      // 计算恒星在星系中的位置
      const starPosition = this.layoutEngine.getStarInGalaxyPosition(
        pi,
        data.poets.length,
        dynasty.positionX,
        dynasty.positionY,
        dynasty.size
      )

      const poet = new Poet({
        name: poetData.name || '',
        courtesyName: poetData.courtesyName || '',
        dynastyId: dynastyId,
        biography: poetData.biography || '',
        positionX: starPosition.x,
        positionY: starPosition.y,
        positionZ: starPosition.z,
        size: poetData.size || this.getStarSize(poetData.starType),
        color: poetData.color || this.getStarColor(poetData.starType),
        glowColor: poetData.glowColor || this.getStarGlowColor(poetData.starType),
        starType: poetData.starType || 'MAIN_SEQUENCE',
        poemCount: (poetData.poems || []).length
      })

      const poetId = await this.insertPoet(poet)

      // 4. 遍历诗词
      const poems: RawPoemData[] = poetData.poems || []
      for (let pj = 0; pj < poems.length; pj++) {
        const poemData: RawPoemData = poems[pj] as RawPoemData

        // 计算行星在恒星系中的位置
        const planetPos = this.layoutEngine.getPlanetAroundStarPosition(
          pj, poems.length, starPosition.x, starPosition.y
        )

        const planetType: string = poemData.planetType || 'TERRESTRIAL'

        const poem = new Poem({
          title: poemData.title || '',
          poetId: poetId,
          dynastyId: dynastyId,
          content: poemData.content || '',
          tags: poemData.tags || '',
          appreciation: poemData.appreciation || '',
          isUserCreated: false,
          userId: 0,
          createdAt: Date.now(),
          positionX: planetPos.x,
          positionY: planetPos.y,
          positionZ: planetPos.z,
          size: 4 + (poemData.content || '').length / 40,
          color: poemData.color || this.getPlanetColor(planetType),
          glowColor: poemData.glowColor || this.getPlanetGlowColor(planetType),
          rotationSpeed: 0.3 + Math.random() * 1.5,
          planetType: planetType
        })

        await this.insertPoem(poem)
        poemCount++
      }
    }

    return poemCount
  }

  private async insertDynasty(dynasty: Dynasty): Promise<number> {
    const vb: relationalStore.ValuesBucket = {
      name: dynasty.name,
      dynasty_name: dynasty.dynastyName,
      period_start: dynasty.periodStart,
      period_end: dynasty.periodEnd,
      description: dynasty.description,
      position_x: dynasty.positionX,
      position_y: dynasty.positionY,
      position_z: dynasty.positionZ,
      size: dynasty.size,
      color: dynasty.color,
      glow_color: dynasty.glowColor,
      rotation_speed: dynasty.rotationSpeed,
      star_count: dynasty.starCount,
      poem_count: dynasty.poemCount,
      galaxy_shape: dynasty.galaxyShape
    }
    return await this.store.insert(DatabaseConstants.TABLE_DYNASTIES, vb)
  }

  private async insertPoet(poet: Poet): Promise<number> {
    const vb: relationalStore.ValuesBucket = {
      name: poet.name,
      courtesy_name: poet.courtesyName,
      dynasty_id: poet.dynastyId,
      biography: poet.biography,
      position_x: poet.positionX,
      position_y: poet.positionY,
      position_z: poet.positionZ,
      size: poet.size,
      color: poet.color,
      glow_color: poet.glowColor,
      rotation_speed: poet.rotationSpeed,
      poem_count: poet.poemCount,
      total_likes: poet.totalLikes,
      star_type: poet.starType
    }
    return await this.store.insert(DatabaseConstants.TABLE_POETS, vb)
  }

  private async insertPoem(poem: Poem): Promise<number> {
    const vb: relationalStore.ValuesBucket = {
      title: poem.title,
      poet_id: poem.poetId,
      dynasty_id: poem.dynastyId,
      content: poem.content,
      tags: poem.tags,
      appreciation: poem.appreciation,
      is_user_created: poem.isUserCreated ? 1 : 0,
      user_id: poem.userId,
      created_at: poem.createdAt,
      position_x: poem.positionX,
      position_y: poem.positionY,
      position_z: poem.positionZ,
      size: poem.size,
      color: poem.color,
      glow_color: poem.glowColor,
      rotation_speed: poem.rotationSpeed,
      like_count: poem.likeCount,
      planet_type: poem.planetType
    }
    return await this.store.insert(DatabaseConstants.TABLE_POEMS, vb)
  }

  private getStarSize(starType: string): number {
    switch (starType) {
      case 'SUPERGIANT': return 18
      case 'GIANT': return 14
      case 'NEUTRON': return 6
      default: return 10
    }
  }

  private getStarColor(starType: string): string {
    switch (starType) {
      case 'SUPERGIANT': return '#FFD700'
      case 'GIANT': return '#FFCC66'
      case 'NEUTRON': return '#CCDDFF'
      default: return '#FFE8A0'
    }
  }

  private getStarGlowColor(starType: string): string {
    switch (starType) {
      case 'SUPERGIANT': return '#FF8800'
      case 'GIANT': return '#FF9900'
      case 'NEUTRON': return '#88AAFF'
      default: return '#FFD700'
    }
  }

  private getPlanetColor(planetType: string): string {
    switch (planetType) {
      case 'GAS_GIANT': return '#C8A86E'
      case 'ICE_WORLD': return '#88CCEE'
      case 'LAVA_WORLD': return '#E04444'
      case 'OCEAN_WORLD': return '#4488CC'
      case 'USER_PLANET': return '#CC66AA'
      default: return '#8B7355'
    }
  }

  private getPlanetGlowColor(planetType: string): string {
    switch (planetType) {
      case 'GAS_GIANT': return '#E0C080'
      case 'ICE_WORLD': return '#AAEEFF'
      case 'LAVA_WORLD': return '#FF6644'
      case 'OCEAN_WORLD': return '#66AAEE'
      case 'USER_PLANET': return '#EE88CC'
      default: return '#A08060'
    }
  }
}
