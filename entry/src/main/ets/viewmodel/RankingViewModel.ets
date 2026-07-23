import { Poem } from '../model/Poem'
import relationalStore from '@ohos.data.relationalStore'
import { DatabaseManager } from '../common/database/DatabaseManager'
import { PoemDao } from '../common/database/PoemDao'
import { RankingEngine, RankedPoem } from '../service/RankingEngine'

@Observed
export class RankingViewModel {
  rankedPoems: RankedPoem[] = []
  isLoading: boolean = false
  selectedFilter: string = 'all'
  private poemDao: PoemDao | null = null
  private rankingEngine: RankingEngine = new RankingEngine()

  async loadRankings(): Promise<void> {
    this.isLoading = true
    const store: relationalStore.RdbStore | null = DatabaseManager.getInstance().getStore()
    if (!store) return
    this.poemDao = new PoemDao(store)
    let allPoems: Poem[] = await this.poemDao.getTopRankedPoems(50)
    if (this.selectedFilter === 'user') {
      const filtered: Poem[] = []
      for (let i = 0; i < allPoems.length; i++) { if (allPoems[i].isUserCreated) { filtered.push(allPoems[i]) } }
      allPoems = filtered
    }
    this.rankedPoems = this.rankingEngine.rankPoems(allPoems)
    this.isLoading = false
  }
}
