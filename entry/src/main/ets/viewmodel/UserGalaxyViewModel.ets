import { Poem } from '../model/Poem'
import relationalStore from '@ohos.data.relationalStore'
import { DatabaseManager } from '../common/database/DatabaseManager'
import { PoemDao } from '../common/database/PoemDao'

@Observed
export class UserGalaxyViewModel {
  poems: Poem[] = []
  isLoading: boolean = false
  totalLikes: number = 0
  private currentUserId: number = 1
  private poemDao: PoemDao | null = null

  async loadUserPoems(): Promise<void> {
    this.isLoading = true
    const store: relationalStore.RdbStore | null = DatabaseManager.getInstance().getStore()
    if (!store) return
    this.poemDao = new PoemDao(store)
    this.poems = await this.poemDao.getPoemsByUserId(this.currentUserId)
    let likes: number = 0
    for (let i = 0; i < this.poems.length; i++) { likes += this.poems[i].likeCount }
    this.totalLikes = likes
    this.isLoading = false
  }
}
