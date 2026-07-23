import { Dynasty } from '../model/Dynasty'
import { Poet } from '../model/Poet'
import relationalStore from '@ohos.data.relationalStore'
import { DatabaseManager } from '../common/database/DatabaseManager'
import { DynastyDao } from '../common/database/DynastyDao'
import { PoetDao } from '../common/database/PoetDao'

@Observed
export class GalaxyViewModel {
  galaxy: Dynasty | null = null
  poets: Poet[] = []
  isLoading: boolean = false
  private dynastyDao: DynastyDao | null = null
  private poetDao: PoetDao | null = null

  async loadGalaxyData(galaxyId: number): Promise<void> {
    this.isLoading = true
    const store: relationalStore.RdbStore | null = DatabaseManager.getInstance().getStore()
    if (!store) return
    this.dynastyDao = new DynastyDao(store)
    this.poetDao = new PoetDao(store)

    const results = await Promise.all([
      this.dynastyDao.getDynastyById(galaxyId),
      this.poetDao.getPoetsByDynastyId(galaxyId)
    ])
    this.galaxy = results[0] as Dynasty | null
    const poetResults: Poet[] = results[1] as Poet[]
    this.poets = poetResults
    this.isLoading = false
  }
}
