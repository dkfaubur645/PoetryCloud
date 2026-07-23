import relationalStore from '@ohos.data.relationalStore'
import { LikeRecord } from '../../model/LikeRecord'

/**
 * 点赞记录数据访问对象
 */
export class LikeDao {
  private store: relationalStore.RdbStore

  constructor(store: relationalStore.RdbStore) {
    this.store = store
  }

  /**
   * 插入点赞记录
   */
  async insertLike(like: LikeRecord): Promise<number> {
    const valueBucket: relationalStore.ValuesBucket = {
      user_id: like.userId,
      poem_id: like.poemId,
      created_at: like.createdAt,
      is_active: like.isActive ? 1 : 0
    }
    return await this.store.insert('like_records', valueBucket)
  }

  /**
   * 检查用户是否已对某诗词点赞
   */
  async hasUserLiked(userId: number, poemId: number): Promise<boolean> {
    const sql = `SELECT id FROM like_records
                 WHERE user_id = ? AND poem_id = ? AND is_active = 1 LIMIT 1`
    const resultSet: relationalStore.ResultSet = await this.store.querySql(sql, [userId, poemId])
    const hasLiked = resultSet.goToFirstRow()
    resultSet.close()
    return hasLiked
  }

  /**
   * 取消点赞
   */
  async unlike(userId: number, poemId: number): Promise<void> {
    await this.store.executeSql(
      'UPDATE like_records SET is_active = 0 WHERE user_id = ? AND poem_id = ?',
      [userId, poemId]
    )
  }

  /**
   * 重新点赞
   */
  async relike(userId: number, poemId: number): Promise<void> {
    await this.store.executeSql(
      'UPDATE like_records SET is_active = 1 WHERE user_id = ? AND poem_id = ?',
      [userId, poemId]
    )
  }

  /**
   * 获取某诗词的点赞数
   */
  async getLikeCountByPoemId(poemId: number): Promise<number> {
    const sql = `SELECT COUNT(*) as count FROM like_records
                 WHERE poem_id = ? AND is_active = 1`
    const resultSet: relationalStore.ResultSet = await this.store.querySql(sql, [poemId])
    let count = 0
    if (resultSet.goToFirstRow()) {
      count = resultSet.getLong(resultSet.getColumnIndex('count'))
    }
    resultSet.close()
    return count
  }
}
