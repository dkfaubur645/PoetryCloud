import { Poem } from '../model/Poem'
import { DatabaseManager } from '../common/database/DatabaseManager'
import { PoemDao } from '../common/database/PoemDao'

/**
 * 用户星系视图模型
 */
@Observed
export class UserGalaxyViewModel {
  poems: Poem[] = []
  isLoading: boolean = false
  totalLikes: number = 0
  private currentUserId: number = 1
  private poemDao: PoemDao | null = null

  async loadUserPoems(): Promise<void> {
    this.isLoading = true
    const store = DatabaseManager.getInstance().getStore()
    if (!store) return

    this.poemDao = new PoemDao(store)
    this.poems = await this.poemDao.getPoemsByUserId(this.currentUserId)

    // 计算总赞
    this.totalLikes = this.poems.reduce((sum, p) => sum + p.likeCount, 0)
    this.isLoading = false
  }
}
