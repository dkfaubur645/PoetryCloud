import { Dynasty } from '../model/Dynasty'
import { Poet } from '../model/Poet'
import { DatabaseManager } from '../common/database/DatabaseManager'
import { DynastyDao } from '../common/database/DynastyDao'
import { PoetDao } from '../common/database/PoetDao'

/**
 * 星系详情视图模型
 */
@Observed
export class GalaxyViewModel {
  /** 星系信息 */
  galaxy: Dynasty | null = null
  /** 星系下的所有诗人（恒星） */
  poets: Poet[] = []
  /** 加载状态 */
  isLoading: boolean = false

  private dynastyDao: DynastyDao | null = null
  private poetDao: PoetDao | null = null

  async loadGalaxyData(galaxyId: number): Promise<void> {
    this.isLoading = true
    const store = DatabaseManager.getInstance().getStore()
    if (!store) return

    this.dynastyDao = new DynastyDao(store)
    this.poetDao = new PoetDao(store)

    const [galaxy, poets] = await Promise.all([
      this.dynastyDao.getDynastyById(galaxyId),
      this.poetDao.getPoetsByDynastyId(galaxyId)
    ])

    this.galaxy = galaxy
    this.poets = poets
    this.isLoading = false
  }
}
