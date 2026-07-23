import { Dynasty } from '../model/Dynasty'
import { Poet } from '../model/Poet'
import { Poem } from '../model/Poem'
import { DatabaseManager } from '../common/database/DatabaseManager'
import { DynastyDao } from '../common/database/DynastyDao'
import { PoetDao } from '../common/database/PoetDao'
import { PoemDao } from '../common/database/PoemDao'
import { CosmicCoordinator, HitTestEntity } from '../common/utils/CosmicCoordinator'
import { CosmicCanvasDataProvider } from '../components/cosmic/CosmicCanvas'
import { CosmosViewModelInterface } from '../components/cosmic/CosmicTouchHandler'
import { CosmicConstants } from '../common/constants/CosmicConstants'

/**
 * 宇宙主视图模型
 * 管理所有星体数据、相机状态、选中状态
 * 实现 Canvas 和 TouchHandler 所需的数据接口
 */
@Observed
export class CosmosViewModel implements CosmicCanvasDataProvider, CosmosViewModelInterface {
  /** 相机投影器 */
  coordinator: CosmicCoordinator = new CosmicCoordinator()

  /** 所有星系 */
  galaxies: Dynasty[] = []
  /** 所有恒星 */
  stars: Poet[] = []
  /** 所有行星 */
  planets: Poem[] = []

  /** 当前选中的天体 */
  selectedEntity: SelectedEntity | null = null
  /** 是否显示信息面板 */
  showInfoPanel: boolean = false
  /** 数据是否加载完毕 */
  dataLoaded: boolean = false

  /** DAO 实例 */
  private dynastyDao: DynastyDao | null = null
  private poetDao: PoetDao | null = null
  private poemDao: PoemDao | null = null

  /**
   * 从数据库加载所有天体数据
   */
  async loadCosmicData(): Promise<void> {
    const store = DatabaseManager.getInstance().getStore()
    if (!store) {
      console.error('[CosmosViewModel] Database not initialized')
      return
    }

    this.dynastyDao = new DynastyDao(store)
    this.poetDao = new PoetDao(store)
    this.poemDao = new PoemDao(store)

    // 并行加载
    const [dynasties, poets, poems] = await Promise.all([
      this.dynastyDao.getAllDynasties(),
      this.poetDao.getAllPoets(),
      this.poemDao.getAllPoems()
    ])

    this.galaxies = dynasties
    this.stars = poets
    this.planets = poems
    this.dataLoaded = true

    console.info(`[CosmosViewModel] Loaded: ${dynasties.length} galaxies, ${poets.length} stars, ${poems.length} planets`)
  }

  // ========== CosmicCanvasDataProvider 实现 ==========

  getAllGalaxies(): Dynasty[] {
    return this.galaxies
  }

  getAllStars(): Poet[] {
    return this.stars
  }

  getAllPlanets(): Poem[] {
    return this.planets
  }

  // ========== CosmosViewModelInterface 实现 ==========

  getHitTestEntities(): HitTestEntity[] {
    const entities: HitTestEntity[] = []
    const zoomLevel = this.coordinator.getZoomLevel()

    // 总是检测星系
    for (const g of this.galaxies) {
      entities.push({
        id: g.id, type: 'GALAXY',
        positionX: g.positionX, positionY: g.positionY,
        positionZ: g.positionZ, size: g.size
      })
    }

    // 缩放级别够高时检测恒星
    if (zoomLevel > CosmicConstants.LOD_STARS_VISIBLE) {
      for (const s of this.stars) {
        entities.push({
          id: s.id, type: 'STAR',
          positionX: s.positionX, positionY: s.positionY,
          positionZ: s.positionZ, size: s.size
        })
      }
    }

    // 缩放级别够高时检测行星
    if (zoomLevel > CosmicConstants.LOD_PLANETS_VISIBLE) {
      for (const p of this.planets) {
        entities.push({
          id: p.id, type: 'PLANET',
          positionX: p.positionX, positionY: p.positionY,
          positionZ: p.positionZ, size: p.size
        })
      }
    }

    return entities
  }

  // ========== 选中逻辑 ==========

  /**
   * 选中一个天体
   */
  selectEntity(type: string, id: number): void {
    let entity: SelectedEntity | null = null

    switch (type) {
      case 'GALAXY': {
        const galaxy = this.galaxies.find(g => g.id === id)
        if (galaxy) {
          entity = {
            id: galaxy.id,
            type: 'GALAXY',
            name: galaxy.name,
            subtitle: `${galaxy.dynastyName} · ${galaxy.periodStart}-${galaxy.periodEnd}年`,
            description: galaxy.description,
            detail1: `${galaxy.starCount} 位诗人`,
            detail2: `${galaxy.poemCount} 首诗词`
          }
        }
        break
      }
      case 'STAR': {
        const star = this.stars.find(s => s.id === id)
        if (star) {
          const dynasty = this.galaxies.find(g => g.id === star.dynastyId)
          entity = {
            id: star.id,
            type: 'STAR',
            name: star.name,
            subtitle: star.courtesyName ? `字${star.courtesyName}` : '',
            description: star.biography,
            detail1: `${star.poemCount} 首诗词`,
            detail2: dynasty ? dynasty.dynastyName : ''
          }
        }
        break
      }
      case 'PLANET': {
        const planet = this.planets.find(p => p.id === id)
        if (planet) {
          entity = {
            id: planet.id,
            type: 'PLANET',
            name: planet.title,
            subtitle: `点赞 ${planet.likeCount}`,
            description: planet.getFirstLine(),
            detail1: planet.poetName || '',
            detail2: planet.tags || ''
          }
        }
        break
      }
    }

    if (entity) {
      this.selectedEntity = entity
      this.showInfoPanel = true
    }
  }

  /**
   * 关闭信息面板
   */
  dismissPanel(): void {
    this.showInfoPanel = false
    this.selectedEntity = null
  }

  /**
   * 处理触控命中
   */
  onEntityTap(hitResult: { id: number, type: string }): void {
    this.selectEntity(hitResult.type, hitResult.id)
  }
}

/**
 * 选中的天体信息（用于面板显示）
 */
export interface SelectedEntity {
  id: number
  type: string
  name: string
  subtitle: string
  description: string
  detail1: string
  detail2: string
}
