import relationalStore from '@ohos.data.relationalStore'
import { PlanetType } from "../../model/CosmicEntity"
import { Poem } from '../../model/Poem'

/**
 * 诗词（行星）数据访问对象
 */
export class PoemDao {
  private store: relationalStore.RdbStore

  constructor(store: relationalStore.RdbStore) {
    this.store = store
  }

  /**
   * 查询某诗人下的所有诗词
   */
  async getPoemsByPoetId(poetId: number): Promise<Poem[]> {
    const predicates = new relationalStore.RdbPredicates('poems')
    predicates.equalTo('poet_id', poetId)
    predicates.orderByAsc('id')
    const resultSet: relationalStore.ResultSet = await this.store.query(predicates)
    const poems: Poem[] = []
    while (resultSet.goToNextRow()) {
      poems.push(this.rowToPoem(resultSet))
    }
    resultSet.close()
    return poems
  }

  /**
   * 查询某朝代下的所有诗词
   */
  async getPoemsByDynastyId(dynastyId: number): Promise<Poem[]> {
    const predicates = new relationalStore.RdbPredicates('poems')
    predicates.equalTo('dynasty_id', dynastyId)
    predicates.orderByAsc('id')
    const resultSet: relationalStore.ResultSet = await this.store.query(predicates)
    const poems: Poem[] = []
    while (resultSet.goToNextRow()) {
      poems.push(this.rowToPoem(resultSet))
    }
    resultSet.close()
    return poems
  }

  /**
   * 根据ID查询诗词
   */
  async getPoemById(id: number): Promise<Poem | null> {
    const predicates = new relationalStore.RdbPredicates('poems')
    predicates.equalTo('id', id)
    const resultSet: relationalStore.ResultSet = await this.store.query(predicates)
    let poem: Poem | null = null
    if (resultSet.goToFirstRow()) {
      poem = this.rowToPoem(resultSet)
    }
    resultSet.close()
    return poem
  }

  /**
   * 获取排行榜（按点赞数降序）
   */
  async getTopRankedPoems(limit: number = 50, dynastyId?: number): Promise<Poem[]> {
    let sql: string
    const args: (number | string)[] = []

    if (dynastyId) {
      sql = `SELECT p.*, pt.name as poet_name, d.dynasty_name as dynasty_name
             FROM poems p
             LEFT JOIN poets pt ON p.poet_id = pt.id
             LEFT JOIN dynasties d ON p.dynasty_id = d.id
             WHERE p.dynasty_id = ?
             ORDER BY p.like_count DESC LIMIT ?`
      args.push(dynastyId, limit)
    } else {
      sql = `SELECT p.*, pt.name as poet_name, d.dynasty_name as dynasty_name
             FROM poems p
             LEFT JOIN poets pt ON p.poet_id = pt.id
             LEFT JOIN dynasties d ON p.dynasty_id = d.id
             ORDER BY p.like_count DESC LIMIT ?`
      args.push(limit)
    }

    const resultSet: relationalStore.ResultSet = await this.store.querySql(sql, args as number[])
    const poems: Poem[] = []
    while (resultSet.goToNextRow()) {
      poems.push(this.rowToPoem(resultSet))
    }
    resultSet.close()
    return poems
  }

  /**
   * 获取用户创作的所有诗词
   */
  async getPoemsByUserId(userId: number): Promise<Poem[]> {
    const predicates = new relationalStore.RdbPredicates('poems')
    predicates.equalTo('user_id', userId)
    predicates.equalTo('is_user_created', 1)
    predicates.orderByDesc('created_at')
    const resultSet: relationalStore.ResultSet = await this.store.query(predicates)
    const poems: Poem[] = []
    while (resultSet.goToNextRow()) {
      poems.push(this.rowToPoem(resultSet))
    }
    resultSet.close()
    return poems
  }

  /**
   * 搜索诗词
   */
  async searchPoems(keyword: string): Promise<Poem[]> {
    const sql = `SELECT p.*, pt.name as poet_name, d.dynasty_name as dynasty_name
                 FROM poems p
                 LEFT JOIN poets pt ON p.poet_id = pt.id
                 LEFT JOIN dynasties d ON p.dynasty_id = d.id
                 WHERE p.title LIKE ? OR p.content LIKE ? OR p.tags LIKE ?
                 LIMIT 50`
    const pattern = `%${keyword}%`
    const resultSet: relationalStore.ResultSet = await this.store.querySql(sql, [pattern, pattern, pattern])
    const poems: Poem[] = []
    while (resultSet.goToNextRow()) {
      poems.push(this.rowToPoem(resultSet))
    }
    resultSet.close()
    return poems
  }

  /**
   * 插入诗词
   */
  async insertPoem(poem: Poem): Promise<number> {
    const valueBucket: relationalStore.ValuesBucket = {
      title: poem.title,
      poet_id: poem.poetId,
      dynasty_id: poem.dynastyId,
      content: poem.content,
      tags: poem.tags,
      appreciation: poem.appreciation,
      is_user_created: poem.isUserCreated ? 1 : 0,
      user_id: poem.userId,
      created_at: poem.createdAt,
      position_x: poem.positionX,
      position_y: poem.positionY,
      position_z: poem.positionZ,
      size: poem.size,
      color: poem.color,
      glow_color: poem.glowColor,
      rotation_speed: poem.rotationSpeed,
      like_count: poem.likeCount,
      planet_type: poem.planetType
    }
    return await this.store.insert('poems', valueBucket)
  }

  /**
   * 更新点赞数
   */
  async updateLikeCount(poemId: number, delta: number): Promise<void> {
    await this.store.executeSql(
      'UPDATE poems SET like_count = MAX(0, like_count + ?) WHERE id = ?',
      [delta, poemId]
    )
  }

  /**
   * 获取所有诗词（用于宇宙场景渲染）
   */
  async getAllPoems(): Promise<Poem[]> {
    const predicates = new relationalStore.RdbPredicates('poems')
    const resultSet: relationalStore.ResultSet = await this.store.query(predicates)
    const poems: Poem[] = []
    while (resultSet.goToNextRow()) {
      poems.push(this.rowToPoem(resultSet))
    }
    resultSet.close()
    return poems
  }

  /**
   * 获取总诗词数
   */
  async getPoemCount(): Promise<number> {
    const resultSet: relationalStore.ResultSet = await this.store.querySql(
      'SELECT COUNT(*) as count FROM poems'
    )
    let count = 0
    if (resultSet.goToFirstRow()) {
      count = resultSet.getLong(resultSet.getColumnIndex('count'))
    }
    resultSet.close()
    return count
  }

  private rowToPoem(row: relationalStore.ResultSet): Poem {
    const poem = new Poem()
    poem.id = row.getLong(row.getColumnIndex('id'))
    poem.title = row.getString(row.getColumnIndex('title'))
    poem.poetId = row.getLong(row.getColumnIndex('poet_id'))
    poem.dynastyId = row.getLong(row.getColumnIndex('dynasty_id'))
    poem.content = row.getString(row.getColumnIndex('content'))
    poem.tags = row.getString(row.getColumnIndex('tags'))
    poem.appreciation = row.getString(row.getColumnIndex('appreciation'))
    poem.isUserCreated = row.getLong(row.getColumnIndex('is_user_created')) === 1
    poem.userId = row.getLong(row.getColumnIndex('user_id'))
    poem.createdAt = row.getLong(row.getColumnIndex('created_at'))
    poem.positionX = row.getDouble(row.getColumnIndex('position_x'))
    poem.positionY = row.getDouble(row.getColumnIndex('position_y'))
    poem.positionZ = row.getDouble(row.getColumnIndex('position_z'))
    poem.size = row.getDouble(row.getColumnIndex('size'))
    poem.color = row.getString(row.getColumnIndex('color'))
    poem.glowColor = row.getString(row.getColumnIndex('glow_color'))
    poem.rotationSpeed = row.getDouble(row.getColumnIndex('rotation_speed'))
    poem.likeCount = row.getLong(row.getColumnIndex('like_count'))
    poem.planetType = row.getString(row.getColumnIndex('planet_type')) as PlanetType

    // 联表查询字段（可能不存在，安全读取）
    try {
      poem.poetName = row.getString(row.getColumnIndex('poet_name'))
    } catch (_e) { /* 字段不存在时忽略 */ }
    try {
      poem.dynastyName = row.getString(row.getColumnIndex('dynasty_name'))
    } catch (_e) { /* 字段不存在时忽略 */ }

    return poem
  }
}
