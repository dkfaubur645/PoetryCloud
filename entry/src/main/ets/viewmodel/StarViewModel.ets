import { Poet } from '../model/Poet'
import { Poem } from '../model/Poem'
import { Dynasty } from '../model/Dynasty'
import relationalStore from '@ohos.data.relationalStore'
import { DatabaseManager } from '../common/database/DatabaseManager'
import { PoetDao } from '../common/database/PoetDao'
import { PoemDao } from '../common/database/PoemDao'
import { DynastyDao } from '../common/database/DynastyDao'

@Observed
export class StarViewModel {
  star: Poet | null = null
  poems: Poem[] = []
  dynasty: Dynasty | null = null
  isLoading: boolean = false
  private poetDao: PoetDao | null = null
  private poemDao: PoemDao | null = null
  private dynastyDao: DynastyDao | null = null

  async loadStarData(starId: number): Promise<void> {
    this.isLoading = true
    const store: relationalStore.RdbStore | null = DatabaseManager.getInstance().getStore()
    if (!store) return
    this.poetDao = new PoetDao(store)
    this.poemDao = new PoemDao(store)
    this.dynastyDao = new DynastyDao(store)

    const star: Poet | null = await this.poetDao.getPoetById(starId)
    if (!star) return
    this.star = star

    const results = await Promise.all([
      this.poemDao.getPoemsByPoetId(starId),
      this.dynastyDao.getDynastyById(star.dynastyId)
    ])
    const poems: Poem[] = results[0] as Poem[]
    const dynasty: Dynasty | null = results[1] as Dynasty | null
    this.poems = poems
    this.dynasty = dynasty
    this.isLoading = false
  }
}
