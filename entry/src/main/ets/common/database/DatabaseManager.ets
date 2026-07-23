import { relationalStore } from '@kit.RelationalStore'
import { common } from '@kit.AbilityKit'
import { DatabaseConstants } from '../constants/DatabaseConstants'

/**
 * 数据库管理器 — 单例
 * 负责数据库初始化、建表、提供 RdbStore 实例
 */
export class DatabaseManager {
  private static instance: DatabaseManager | null = null
  private rdbStore: relationalStore.RdbStore | null = null
  private context: common.UIAbilityContext | null = null

  static getInstance(): DatabaseManager {
    if (!DatabaseManager.instance) {
      DatabaseManager.instance = new DatabaseManager()
    }
    return DatabaseManager.instance
  }

  /**
   * 初始化数据库
   */
  async initialize(context: common.UIAbilityContext): Promise<relationalStore.RdbStore> {
    if (this.rdbStore) {
      return this.rdbStore
    }
    this.context = context

    const config: relationalStore.StoreConfig = {
      name: DatabaseConstants.DB_NAME,
      securityLevel: relationalStore.SecurityLevel.S1
    }

    this.rdbStore = await relationalStore.getRdbStore(context, config)

    // 建表
    await this.createTables()

    return this.rdbStore
  }

  /**
   * 创建所有表
   */
  private async createTables(): Promise<void> {
    if (!this.rdbStore) return

    await this.rdbStore.executeSql(DatabaseConstants.CREATE_TABLE_DYNASTIES)
    await this.rdbStore.executeSql(DatabaseConstants.CREATE_TABLE_POETS)
    await this.rdbStore.executeSql(DatabaseConstants.CREATE_TABLE_POEMS)
    await this.rdbStore.executeSql(DatabaseConstants.CREATE_TABLE_USERS)
    await this.rdbStore.executeSql(DatabaseConstants.CREATE_TABLE_LIKE_RECORDS)
  }

  /**
   * 获取数据库实例
   */
  getStore(): relationalStore.RdbStore | null {
    return this.rdbStore
  }

  /**
   * 获取上下文
   */
  getContext(): common.UIAbilityContext | null {
    return this.context
  }

  /**
   * 检查数据库是否为空（首次启动判断）
   */
  async isDatabaseEmpty(): Promise<boolean> {
    if (!this.rdbStore) return true

    try {
      const resultSet: relationalStore.ResultSet = await this.rdbStore.querySql(
        'SELECT COUNT(*) as count FROM dynasties'
      )
      if (resultSet.goToFirstRow()) {
        const count = resultSet.getLong(resultSet.getColumnIndex('count'))
        resultSet.close()
        return count === 0
      }
      resultSet.close()
      return true
    } catch (_e: Error) {
      return true
    }
  }

  /**
   * 关闭数据库
   */
  async close(): Promise<void> {
    if (this.rdbStore) {
      await this.rdbStore.close()
      this.rdbStore = null
    }
  }
}
