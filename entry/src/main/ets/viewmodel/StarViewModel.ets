import { Poet } from '../model/Poet'
import { Poem } from '../model/Poem'
import { Dynasty } from '../model/Dynasty'
import { DatabaseManager } from '../common/database/DatabaseManager'
import { PoetDao } from '../common/database/PoetDao'
import { PoemDao } from '../common/database/PoemDao'
import { DynastyDao } from '../common/database/DynastyDao'

/**
 * 恒星详情视图模型
 */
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
    const store = DatabaseManager.getInstance().getStore()
    if (!store) return

    this.poetDao = new PoetDao(store)
    this.poemDao = new PoemDao(store)
    this.dynastyDao = new DynastyDao(store)

    const star = await this.poetDao.getPoetById(starId)
    if (!star) return
    this.star = star

    const [poems, dynasty] = await Promise.all([
      this.poemDao.getPoemsByPoetId(starId),
      this.dynastyDao.getDynastyById(star.dynastyId)
    ])

    this.poems = poems
    this.dynasty = dynasty
    this.isLoading = false
  }
}
