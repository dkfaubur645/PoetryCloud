import { Dynasty } from '../model/Dynasty'
import { Poet } from '../model/Poet'
import { Poem } from '../model/Poem'
import { relationalStore } from '@kit.RelationalStore'
import { DatabaseManager } from '../common/database/DatabaseManager'
import { DynastyDao } from '../common/database/DynastyDao'
import { PoetDao } from '../common/database/PoetDao'
import { PoemDao } from '../common/database/PoemDao'
import { CosmicCoordinator, HitTestEntity } from '../common/utils/CosmicCoordinator'
import { CosmosCanvasDataProvider } from '../components/cosmic/CosmicCanvas'
import { CosmosViewModelInterface } from '../components/cosmic/CosmicTouchHandler'
import { CosmicConstants } from '../common/constants/CosmicConstants'

export interface CosmosHitResult {
  id: number
  type: string
}

export interface SelectedEntity {
  id: number
  type: string
  name: string
  subtitle: string
  description: string
  detail1: string
  detail2: string
}

@Observed
export class CosmosViewModel implements CosmosCanvasDataProvider, CosmosViewModelInterface {
  coordinator: CosmicCoordinator = new CosmicCoordinator()
  galaxies: Dynasty[] = []
  stars: Poet[] = []
  planets: Poem[] = []
  selectedEntity: SelectedEntity | null = null
  showInfoPanel: boolean = false
  dataLoaded: boolean = false
  private dynastyDao: DynastyDao | null = null
  private poetDao: PoetDao | null = null
  private poemDao: PoemDao | null = null

  async loadCosmicData(): Promise<void> {
    const store: relationalStore.RdbStore | null = DatabaseManager.getInstance().getStore()
    if (!store) { return }
    this.dynastyDao = new DynastyDao(store)
    this.poetDao = new PoetDao(store)
    this.poemDao = new PoemDao(store)

    const results: Array<Object> = await Promise.all([
      this.dynastyDao.getAllDynasties(),
      this.poetDao.getAllPoets(),
      this.poemDao.getAllPoems()
    ])
    const dynasties: Dynasty[] = results[0] as Dynasty[]
    const poets: Poet[] = results[1] as Poet[]
    const poems: Poem[] = results[2] as Poem[]

    this.galaxies = dynasties
    this.stars = poets
    this.planets = poems
    this.dataLoaded = true
  }

  getAllGalaxies(): Dynasty[] { return this.galaxies }
  getAllStars(): Poet[] { return this.stars }
  getAllPlanets(): Poem[] { return this.planets }

  getHitTestEntities(): HitTestEntity[] {
    const entities: HitTestEntity[] = []
    const zoomLevel: number = this.coordinator.getZoomLevel()
    for (const g of this.galaxies) {
      const he: HitTestEntity = { id: g.id, type: 'GALAXY', positionX: g.positionX, positionY: g.positionY, positionZ: g.positionZ, size: g.size }
      entities.push(he)
    }
    if (zoomLevel > CosmicConstants.LOD_STARS_VISIBLE) {
      for (const s of this.stars) {
        const he: HitTestEntity = { id: s.id, type: 'STAR', positionX: s.positionX, positionY: s.positionY, positionZ: s.positionZ, size: s.size }
        entities.push(he)
      }
    }
    if (zoomLevel > CosmicConstants.LOD_PLANETS_VISIBLE) {
      for (const p of this.planets) {
        const he: HitTestEntity = { id: p.id, type: 'PLANET', positionX: p.positionX, positionY: p.positionY, positionZ: p.positionZ, size: p.size }
        entities.push(he)
      }
    }
    return entities
  }

  selectEntity(entType: string, id: number): void {
    let entity: SelectedEntity | null = null
    if (entType === 'GALAXY') {
      const galaxy: Dynasty | undefined = this.galaxies.find(g => g.id === id)
      if (galaxy) {
        const e: SelectedEntity = { id: galaxy.id, type: 'GALAXY', name: galaxy.name, subtitle: galaxy.dynastyName + ' · ' + galaxy.periodStart + '-' + galaxy.periodEnd + '年', description: galaxy.description, detail1: galaxy.starCount + ' 位诗人', detail2: galaxy.poemCount + ' 首诗词' }
        entity = e
      }
    } else if (entType === 'STAR') {
      const star: Poet | undefined = this.stars.find(s => s.id === id)
      if (star) {
        const dynasty: Dynasty | undefined = this.galaxies.find(g => g.id === star.dynastyId)
        const e: SelectedEntity = { id: star.id, type: 'STAR', name: star.name, subtitle: star.courtesyName ? '字' + star.courtesyName : '', description: star.biography, detail1: star.poemCount + ' 首诗词', detail2: dynasty ? dynasty.dynastyName : '' }
        entity = e
      }
    } else if (entType === 'PLANET') {
      const planet: Poem | undefined = this.planets.find(p => p.id === id)
      if (planet) {
        const e: SelectedEntity = { id: planet.id, type: 'PLANET', name: planet.title, subtitle: '点赞 ' + planet.likeCount, description: planet.getFirstLine(), detail1: planet.poetName || '', detail2: planet.tags || '' }
        entity = e
      }
    }
    if (entity) {
      this.selectedEntity = entity
      this.showInfoPanel = true
    }
  }

  dismissPanel(): void {
    this.showInfoPanel = false
    this.selectedEntity = null
  }

  onEntityTap(hitResult: CosmosHitResult): void {
    this.selectEntity(hitResult.type, hitResult.id)
  }
}
