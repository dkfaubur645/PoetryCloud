import { Poem } from '../model/Poem'
import { DatabaseManager } from '../common/database/DatabaseManager'
import { PoemDao } from '../common/database/PoemDao'
import { RankingEngine, RankedPoem } from '../service/RankingEngine'

/**
 * 排行榜视图模型
 */
@Observed
export class RankingViewModel {
  rankedPoems: RankedPoem[] = []
  isLoading: boolean = false
  selectedFilter: string = 'all'  // 'all' | 'tang' | 'song' | 'user'

  private poemDao: PoemDao | null = null
  private rankingEngine: RankingEngine = new RankingEngine()

  async loadRankings(): Promise<void> {
    this.isLoading = true
    const store = DatabaseManager.getInstance().getStore()
    if (!store) return

    this.poemDao = new PoemDao(store)

    let poems: Poem[]
    switch (this.selectedFilter) {
      case 'user':
        poems = await this.poemDao.getTopRankedPoems(50)
        poems = poems.filter(p => p.isUserCreated)
        break
      default:
        poems = await this.poemDao.getTopRankedPoems(50)
        break
    }

    this.rankedPoems = this.rankingEngine.rankPoems(poems)
    this.isLoading = false
  }
}
