import relationalStore from '@ohos.data.relationalStore'
import { common } from '@kit.AbilityKit'
import { util } from '@kit.ArkTS'
import { Dynasty } from '../../model/Dynasty'
import { Poet } from '../../model/Poet'
import { Poem } from '../../model/Poem'
import { GalaxyShape, StarType, PlanetType } from '../../model/CosmicEntity'
import { CosmicLayoutEngine } from '../../service/CosmicLayoutEngine'
import { DatabaseConstants } from '../constants/DatabaseConstants'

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

export class DataImporter {
  private context: common.UIAbilityContext
  private store: relationalStore.RdbStore
  private layoutEngine: CosmicLayoutEngine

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

  async importAll(): Promise<number> {
    let totalPoems = 0
    for (const fileName of DataImporter.DATA_FILES) {
      try {
        const count = await this.importFile(fileName)
        totalPoems += count
      } catch (e) {
        console.error('Failed to import ' + fileName)
      }
    }
    return totalPoems
  }

  private async importFile(fileName: string): Promise<number> {
    const rawFileData: Uint8Array = await this.context.resourceManager.getRawFileContent('data/' + fileName)
    const decoder = new util.TextDecoder('utf-8')
    const jsonStr: string = decoder.decodeToString(rawFileData)
    const data: RawDataFile = JSON.parse(jsonStr) as RawDataFile

    if (!data.dynasty || !data.poets) {
      throw new Error('Invalid data format in ' + fileName)
    }

    const galaxyLayout = this.layoutEngine.getGalaxyLayout(fileName)
    const dynastyData: RawDynastyData = data.dynasty

    const dynasty = new Dynasty()
    dynasty.name = dynastyData.name || fileName
    dynasty.dynastyName = dynastyData.dynastyName || fileName
    dynasty.periodStart = dynastyData.periodStart || 0
    dynasty.periodEnd = dynastyData.periodEnd || 0
    dynasty.description = dynastyData.description || ''
    dynasty.positionX = galaxyLayout.x
    dynasty.positionY = galaxyLayout.y
    dynasty.positionZ = galaxyLayout.z
    dynasty.size = dynastyData.size || 80
    dynasty.color = dynastyData.color || galaxyLayout.color
    dynasty.glowColor = dynastyData.glowColor || galaxyLayout.glowColor
    const galaxyShapeStr: string = dynastyData.galaxyShape || galaxyLayout.shape
    dynasty.galaxyShape = galaxyShapeStr as GalaxyShape
    dynasty.starCount = data.poets.length
    dynasty.poemCount = 0

    let totalPoemsInDynasty = 0
    for (const poetData of data.poets) {
      totalPoemsInDynasty += (poetData.poems || []).length
    }
    dynasty.poemCount = totalPoemsInDynasty

    const dynastyId = await this.insertDynasty(dynasty)
    let poemCount = 0

    for (let pi = 0; pi < data.poets.length; pi++) {
      const poetData: RawPoetData = data.poets[pi]
      const starPosition = this.layoutEngine.getStarInGalaxyPosition(
        pi, data.poets.length, dynasty.positionX, dynasty.positionY, dynasty.size
      )

      const starTypeStr: string = poetData.starType || 'MAIN_SEQUENCE'

      const poet = new Poet()
      poet.name = poetData.name || ''
      poet.courtesyName = poetData.courtesyName || ''
      poet.dynastyId = dynastyId
      poet.biography = poetData.biography || ''
      poet.positionX = starPosition.x
      poet.positionY = starPosition.y
      poet.positionZ = starPosition.z
      poet.size = poetData.size || this.getStarSize(starTypeStr)
      poet.color = poetData.color || this.getStarColor(starTypeStr)
      poet.glowColor = poetData.glowColor || this.getStarGlowColor(starTypeStr)
      poet.starType = starTypeStr as StarType
      poet.poemCount = (poetData.poems || []).length

      const poetId = await this.insertPoet(poet)

      const poems: RawPoemData[] = poetData.poems || []
      for (let pj = 0; pj < poems.length; pj++) {
        const poemData: RawPoemData = poems[pj]
        const planetPos = this.layoutEngine.getPlanetAroundStarPosition(
          pj, poems.length, starPosition.x, starPosition.y
        )

        const planetTypeStr: string = poemData.planetType || 'TERRESTRIAL'

        const poem = new Poem()
        poem.title = poemData.title || ''
        poem.poetId = poetId
        poem.dynastyId = dynastyId
        poem.content = poemData.content || ''
        poem.tags = poemData.tags || ''
        poem.appreciation = poemData.appreciation || ''
        poem.isUserCreated = false
        poem.userId = 0
        poem.createdAt = Date.now()
        poem.positionX = planetPos.x
        poem.positionY = planetPos.y
        poem.positionZ = planetPos.z
        poem.size = 4 + (poemData.content || '').length / 40
        poem.color = poemData.color || this.getPlanetColor(planetTypeStr)
        poem.glowColor = poemData.glowColor || this.getPlanetGlowColor(planetTypeStr)
        poem.rotationSpeed = 0.3 + Math.random() * 1.5
        poem.planetType = planetTypeStr as PlanetType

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
    if (starType === 'SUPERGIANT') return 18
    if (starType === 'GIANT') return 14
    if (starType === 'NEUTRON') return 6
    return 10
  }

  private getStarColor(starType: string): string {
    if (starType === 'SUPERGIANT') return '#FFD700'
    if (starType === 'GIANT') return '#FFCC66'
    if (starType === 'NEUTRON') return '#CCDDFF'
    return '#FFE8A0'
  }

  private getStarGlowColor(starType: string): string {
    if (starType === 'SUPERGIANT') return '#FF8800'
    if (starType === 'GIANT') return '#FF9900'
    if (starType === 'NEUTRON') return '#88AAFF'
    return '#FFD700'
  }

  private getPlanetColor(planetType: string): string {
    if (planetType === 'GAS_GIANT') return '#C8A86E'
    if (planetType === 'ICE_WORLD') return '#88CCEE'
    if (planetType === 'LAVA_WORLD') return '#E04444'
    if (planetType === 'OCEAN_WORLD') return '#4488CC'
    return '#8B7355'
  }

  private getPlanetGlowColor(planetType: string): string {
    if (planetType === 'GAS_GIANT') return '#E0C080'
    if (planetType === 'ICE_WORLD') return '#AAEEFF'
    if (planetType === 'LAVA_WORLD') return '#FF6644'
    if (planetType === 'OCEAN_WORLD') return '#66AAEE'
    return '#A08060'
  }
}
