import relationalStore from '@ohos.data.relationalStore'
import { StarType } from "../../model/CosmicEntity"
import { Poet } from '../../model/Poet'

/**
 * 诗人（恒星）数据访问对象
 */
export class PoetDao {
  private store: relationalStore.RdbStore

  constructor(store: relationalStore.RdbStore) {
    this.store = store
  }

  /**
   * 查询某朝代下的所有诗人
   */
  async getPoetsByDynastyId(dynastyId: number): Promise<Poet[]> {
    const predicates = new relationalStore.RdbPredicates('poets')
    predicates.equalTo('dynasty_id', dynastyId)
    predicates.orderByAsc('id')
    const resultSet: relationalStore.ResultSet = await this.store.query(predicates)
    const poets: Poet[] = []
    while (resultSet.goToNextRow()) {
      poets.push(this.rowToPoet(resultSet))
    }
    resultSet.close()
    return poets
  }

  /**
   * 根据ID查询诗人
   */
  async getPoetById(id: number): Promise<Poet | null> {
    const predicates = new relationalStore.RdbPredicates('poets')
    predicates.equalTo('id', id)
    const resultSet: relationalStore.ResultSet = await this.store.query(predicates)
    let poet: Poet | null = null
    if (resultSet.goToFirstRow()) {
      poet = this.rowToPoet(resultSet)
    }
    resultSet.close()
    return poet
  }

  /**
   * 搜索诗人
   */
  async searchPoets(keyword: string): Promise<Poet[]> {
    const sql = `SELECT * FROM poets WHERE name LIKE ? OR courtesy_name LIKE ? LIMIT 20`
    const pattern = `%${keyword}%`
    const resultSet: relationalStore.ResultSet = await this.store.querySql(sql, [pattern, pattern])
    const poets: Poet[] = []
    while (resultSet.goToNextRow()) {
      poets.push(this.rowToPoet(resultSet))
    }
    resultSet.close()
    return poets
  }

  /**
   * 插入诗人
   */
  async insertPoet(poet: Poet): Promise<number> {
    const valueBucket: relationalStore.ValuesBucket = {
      name: poet.name,
      courtesy_name: poet.courtesyName,
      dynasty_id: poet.dynastyId,
      biography: poet.biography,
      position_x: poet.positionX,
      position_y: poet.positionY,
      position_z: poet.positionZ,
      size: poet.size,
      color: poet.color,
      glow_color: poet.glowColor,
      rotation_speed: poet.rotationSpeed,
      poem_count: poet.poemCount,
      total_likes: poet.totalLikes,
      star_type: poet.starType
    }
    return await this.store.insert('poets', valueBucket)
  }

  /**
   * 更新诗人点赞总数
   */
  async updateTotalLikes(poetId: number, delta: number): Promise<void> {
    await this.store.executeSql(
      'UPDATE poets SET total_likes = total_likes + ? WHERE id = ?',
      [delta, poetId]
    )
  }

  /**
   * 获取所有诗人
   */
  async getAllPoets(): Promise<Poet[]> {
    const predicates = new relationalStore.RdbPredicates('poets')
    predicates.orderByAsc('id')
    const resultSet: relationalStore.ResultSet = await this.store.query(predicates)
    const poets: Poet[] = []
    while (resultSet.goToNextRow()) {
      poets.push(this.rowToPoet(resultSet))
    }
    resultSet.close()
    return poets
  }

  private rowToPoet(row: relationalStore.ResultSet): Poet {
    const poet = new Poet()
    poet.id = row.getLong(row.getColumnIndex('id'))
    poet.name = row.getString(row.getColumnIndex('name'))
    poet.courtesyName = row.getString(row.getColumnIndex('courtesy_name'))
    poet.dynastyId = row.getLong(row.getColumnIndex('dynasty_id'))
    poet.biography = row.getString(row.getColumnIndex('biography'))
    poet.positionX = row.getDouble(row.getColumnIndex('position_x'))
    poet.positionY = row.getDouble(row.getColumnIndex('position_y'))
    poet.positionZ = row.getDouble(row.getColumnIndex('position_z'))
    poet.size = row.getDouble(row.getColumnIndex('size'))
    poet.color = row.getString(row.getColumnIndex('color'))
    poet.glowColor = row.getString(row.getColumnIndex('glow_color'))
    poet.rotationSpeed = row.getDouble(row.getColumnIndex('rotation_speed'))
    poet.poemCount = row.getLong(row.getColumnIndex('poem_count'))
    poet.totalLikes = row.getLong(row.getColumnIndex('total_likes'))
    poet.starType = row.getString(row.getColumnIndex('star_type')) as StarType
    return poet
  }
}
