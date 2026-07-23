import { Poem } from '../model/Poem'
import { Poet } from '../model/Poet'
import { LikeRecord } from '../model/LikeRecord'
import relationalStore from '@ohos.data.relationalStore'
import { DatabaseManager } from '../common/database/DatabaseManager'
import { PoemDao } from '../common/database/PoemDao'
import { PoetDao } from '../common/database/PoetDao'
import { LikeDao } from '../common/database/LikeDao'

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
    const store: relationalStore.RdbStore | null = DatabaseManager.getInstance().getStore()
    if (!store) return
    this.poemDao = new PoemDao(store)
    this.poetDao = new PoetDao(store)
    this.likeDao = new LikeDao(store)

    const poem: Poem | null = await this.poemDao.getPoemById(planetId)
    if (!poem) return
    this.poem = poem
    this.likeCount = poem.likeCount

    if (poem.poetId > 0) {
      this.poet = await this.poetDao.getPoetById(poem.poetId)
    }
    this.isLiked = await this.likeDao.hasUserLiked(this.currentUserId, planetId)
    this.isLoading = false
  }

  async toggleLike(): Promise<void> {
    if (!this.poem || !this.likeDao || !this.poemDao) return

    if (this.isLiked) {
      await this.likeDao.unlike(this.currentUserId, this.poem.id)
      await this.poemDao.updateLikeCount(this.poem.id, -1)
      this.likeCount--
      this.isLiked = false
    } else {
      const hasRecord: boolean = await this.likeDao.hasUserLiked(this.currentUserId, this.poem.id)
      if (!hasRecord) {
        const record: LikeRecord = new LikeRecord()
        record.userId = this.currentUserId
        record.poemId = this.poem.id
        record.createdAt = Date.now()
        record.isActive = true
        await this.likeDao.insertLike(record)
      } else {
        await this.likeDao.relike(this.currentUserId, this.poem.id)
      }
      await this.poemDao.updateLikeCount(this.poem.id, 1)
      this.likeCount++
      this.isLiked = true
    }
    this.poem.likeCount = this.likeCount
  }
}
