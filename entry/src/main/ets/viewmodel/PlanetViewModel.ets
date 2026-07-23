import { Poem } from '../model/Poem'
import { Poet } from '../model/Poet'
import { DatabaseManager } from '../common/database/DatabaseManager'
import { PoemDao } from '../common/database/PoemDao'
import { PoetDao } from '../common/database/PoetDao'
import { LikeDao } from '../common/database/LikeDao'
import { LikeRecord } from '../model/LikeRecord'

/**
 * 行星/诗词详情视图模型
 */
@Observed
export class PlanetViewModel {
  poem: Poem | null = null
  poet: Poet | null = null
  isLoading: boolean = false
  isLiked: boolean = false
  likeCount: number = 0

  private poemDao: PoemDao | null = null
  private poetDao: PoetDao | null = null
  private likeDao: LikeDao | null = null
  private currentUserId: number = 1

  async loadPlanetData(planetId: number): Promise<void> {
    this.isLoading = true
    const store = DatabaseManager.getInstance().getStore()
    if (!store) return

    this.poemDao = new PoemDao(store)
    this.poetDao = new PoetDao(store)
    this.likeDao = new LikeDao(store)

    const poem = await this.poemDao.getPoemById(planetId)
    if (!poem) return
    this.poem = poem
    this.likeCount = poem.likeCount

    // 获取诗人信息
    if (poem.poetId > 0) {
      this.poet = await this.poetDao.getPoetById(poem.poetId)
    }

    // 检查点赞状态
    this.isLiked = await this.likeDao.hasUserLiked(this.currentUserId, planetId)
    this.isLoading = false
  }

  /**
   * 切换点赞状态
   */
  async toggleLike(): Promise<void> {
    if (!this.poem || !this.likeDao || !this.poemDao) return

    if (this.isLiked) {
      // 取消点赞
      await this.likeDao.unlike(this.currentUserId, this.poem.id)
      await this.poemDao.updateLikeCount(this.poem.id, -1)
      this.likeCount--
      this.isLiked = false
    } else {
      // 点赞
      // 先检查是否有旧记录
      const hasRecord = await this.likeDao.hasUserLiked(this.currentUserId, this.poem.id)
      if (!hasRecord) {
        const record = new LikeRecord({
          userId: this.currentUserId,
          poemId: this.poem.id,
          createdAt: Date.now(),
          isActive: true
        })
        await this.likeDao.insertLike(record)
      } else {
        await this.likeDao.relike(this.currentUserId, this.poem.id)
      }
      await this.poemDao.updateLikeCount(this.poem.id, 1)
      this.likeCount++
      this.isLiked = true
    }

    // 更新本地状态
    this.poem.likeCount = this.likeCount
  }
}
