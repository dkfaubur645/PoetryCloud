import relationalStore from '@ohos.data.relationalStore'
import { GalaxyShape } from "../../model/CosmicEntity"
import { Dynasty } from '../../model/Dynasty'

/**
 * 朝代（星系）数据访问对象
 */
export class DynastyDao {
  private store: relationalStore.RdbStore

  constructor(store: relationalStore.RdbStore) {
    this.store = store
  }

  /**
   * 查询所有朝代
   */
  async getAllDynasties(): Promise<Dynasty[]> {
    const predicates = new relationalStore.RdbPredicates('dynasties')
    predicates.orderByAsc('id')
    const resultSet: relationalStore.ResultSet = await this.store.query(predicates)
    const dynasties: Dynasty[] = []
    while (resultSet.goToNextRow()) {
      dynasties.push(this.rowToDynasty(resultSet))
    }
    resultSet.close()
    return dynasties
  }

  /**
   * 根据ID查询朝代
   */
  async getDynastyById(id: number): Promise<Dynasty | null> {
    const predicates = new relationalStore.RdbPredicates('dynasties')
    predicates.equalTo('id', id)
    const resultSet: relationalStore.ResultSet = await this.store.query(predicates)
    let dynasty: Dynasty | null = null
    if (resultSet.goToFirstRow()) {
      dynasty = this.rowToDynasty(resultSet)
    }
    resultSet.close()
    return dynasty
  }

  /**
   * 插入朝代
   */
  async insertDynasty(dynasty: Dynasty): Promise<number> {
    const valueBucket: relationalStore.ValuesBucket = {
      name: dynasty.name,
      dynasty_name: dynasty.dynastyName,
      period_start: dynasty.periodStart,
      period_end: dynasty.periodEnd,
      description: dynasty.description,
      position_x: dynasty.positionX,
      position_y: dynasty.positionY,
      position_z: dynasty.positionZ,
      size: dynasty.size,
      color: dynasty.color,
      glow_color: dynasty.glowColor,
      rotation_speed: dynasty.rotationSpeed,
      star_count: dynasty.starCount,
      poem_count: dynasty.poemCount,
      galaxy_shape: dynasty.galaxyShape
    }
    return await this.store.insert('dynasties', valueBucket)
  }

  /**
   * 更新星系数统计
   */
  async updateCounts(id: number, starCount: number, poemCount: number): Promise<void> {
    const valueBucket: relationalStore.ValuesBucket = {
      star_count: starCount,
      poem_count: poemCount
    }
    const predicates = new relationalStore.RdbPredicates('dynasties')
    predicates.equalTo('id', id)
    await this.store.update(valueBucket, predicates)
  }

  /**
   * ResultSet → Dynasty 映射
   */
  private rowToDynasty(row: relationalStore.ResultSet): Dynasty {
    const dynasty = new Dynasty()
    dynasty.id = row.getLong(row.getColumnIndex('id'))
    dynasty.name = row.getString(row.getColumnIndex('name'))
    dynasty.dynastyName = row.getString(row.getColumnIndex('dynasty_name'))
    dynasty.periodStart = row.getLong(row.getColumnIndex('period_start'))
    dynasty.periodEnd = row.getLong(row.getColumnIndex('period_end'))
    dynasty.description = row.getString(row.getColumnIndex('description'))
    dynasty.positionX = row.getDouble(row.getColumnIndex('position_x'))
    dynasty.positionY = row.getDouble(row.getColumnIndex('position_y'))
    dynasty.positionZ = row.getDouble(row.getColumnIndex('position_z'))
    dynasty.size = row.getDouble(row.getColumnIndex('size'))
    dynasty.color = row.getString(row.getColumnIndex('color'))
    dynasty.glowColor = row.getString(row.getColumnIndex('glow_color'))
    dynasty.rotationSpeed = row.getDouble(row.getColumnIndex('rotation_speed'))
    dynasty.starCount = row.getLong(row.getColumnIndex('star_count'))
    dynasty.poemCount = row.getLong(row.getColumnIndex('poem_count'))
    dynasty.galaxyShape = row.getString(row.getColumnIndex('galaxy_shape')) as GalaxyShape
    return dynasty
  }
}
