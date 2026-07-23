/**
 * 数据库相关常量
 */
export class DatabaseConstants {
  /** 数据库名称 */
  static readonly DB_NAME: string = 'poetry_cloud.db'
  /** 数据库版本 */
  static readonly DB_VERSION: number = 1

  // ========== 表名 ==========
  static readonly TABLE_DYNASTIES: string = 'dynasties'
  static readonly TABLE_POETS: string = 'poets'
  static readonly TABLE_POEMS: string = 'poems'
  static readonly TABLE_USERS: string = 'users'
  static readonly TABLE_LIKE_RECORDS: string = 'like_records'

  // ========== 建表SQL ==========
  static readonly CREATE_TABLE_DYNASTIES: string = `
    CREATE TABLE IF NOT EXISTS dynasties (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      dynasty_name TEXT NOT NULL,
      period_start INTEGER,
      period_end INTEGER,
      description TEXT,
      position_x REAL DEFAULT 0,
      position_y REAL DEFAULT 0,
      position_z REAL DEFAULT 0,
      size REAL DEFAULT 60,
      color TEXT DEFAULT '#4A90D9',
      glow_color TEXT DEFAULT '#7AB8FF',
      rotation_speed REAL DEFAULT 0.05,
      star_count INTEGER DEFAULT 0,
      poem_count INTEGER DEFAULT 0,
      galaxy_shape TEXT DEFAULT 'SPIRAL'
    )
  `

  static readonly CREATE_TABLE_POETS: string = `
    CREATE TABLE IF NOT EXISTS poets (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      courtesy_name TEXT,
      dynasty_id INTEGER NOT NULL,
      biography TEXT,
      position_x REAL DEFAULT 0,
      position_y REAL DEFAULT 0,
      position_z REAL DEFAULT 0,
      size REAL DEFAULT 10,
      color TEXT DEFAULT '#FFD700',
      glow_color TEXT DEFAULT '#FFA500',
      rotation_speed REAL DEFAULT 0.3,
      poem_count INTEGER DEFAULT 0,
      total_likes INTEGER DEFAULT 0,
      star_type TEXT DEFAULT 'MAIN_SEQUENCE',
      FOREIGN KEY (dynasty_id) REFERENCES dynasties(id)
    )
  `

  static readonly CREATE_TABLE_POEMS: string = `
    CREATE TABLE IF NOT EXISTS poems (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      poet_id INTEGER NOT NULL,
      dynasty_id INTEGER NOT NULL,
      content TEXT NOT NULL,
      tags TEXT,
      appreciation TEXT,
      is_user_created INTEGER DEFAULT 0,
      user_id INTEGER DEFAULT 0,
      created_at INTEGER,
      position_x REAL DEFAULT 0,
      position_y REAL DEFAULT 0,
      position_z REAL DEFAULT 0,
      size REAL DEFAULT 5,
      color TEXT DEFAULT '#88CCEE',
      glow_color TEXT DEFAULT '#AAEEFF',
      rotation_speed REAL DEFAULT 0.8,
      like_count INTEGER DEFAULT 0,
      planet_type TEXT DEFAULT 'TERRESTRIAL',
      FOREIGN KEY (poet_id) REFERENCES poets(id),
      FOREIGN KEY (dynasty_id) REFERENCES dynasties(id)
    )
  `

  static readonly CREATE_TABLE_USERS: string = `
    CREATE TABLE IF NOT EXISTS users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      display_name TEXT NOT NULL,
      created_at INTEGER,
      total_poems INTEGER DEFAULT 0,
      total_likes_received INTEGER DEFAULT 0,
      galaxy_color TEXT DEFAULT '#FF6B9D'
    )
  `

  static readonly CREATE_TABLE_LIKE_RECORDS: string = `
    CREATE TABLE IF NOT EXISTS like_records (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL,
      poem_id INTEGER NOT NULL,
      created_at INTEGER,
      is_active INTEGER DEFAULT 1,
      FOREIGN KEY (user_id) REFERENCES users(id),
      FOREIGN KEY (poem_id) REFERENCES poems(id)
    )
  `
}
