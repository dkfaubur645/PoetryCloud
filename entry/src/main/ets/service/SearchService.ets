import { Poem } from '../model/Poem'
import { Poet } from '../model/Poet'
import { PoemDao } from '../common/database/PoemDao'
import { PoetDao } from '../common/database/PoetDao'

/**
 * 搜索服务
 * 提供诗词和诗人的本地搜索
 */
export class SearchService {
  private poemDao: PoemDao
  private poetDao: PoetDao

  constructor(poemDao: PoemDao, poetDao: PoetDao) {
    this.poemDao = poemDao
    this.poetDao = poetDao
  }

  /**
   * 搜索诗词
   */
  async searchPoems(keyword: string): Promise<SearchResultItem[]> {
    if (!keyword || keyword.trim().length === 0) {
      return []
    }

    const poems = await this.poemDao.searchPoems(keyword.trim())
    return poems.map(p => ({
      type: 'poem' as const,
      id: p.id,
      title: p.title,
      subtitle: `${p.poetName} · ${p.dynastyName}`,
      snippet: p.getFirstLine(),
      poem: p
    }))
  }

  /**
   * 搜索诗人
   */
  async searchPoets(keyword: string): Promise<SearchResultItem[]> {
    if (!keyword || keyword.trim().length === 0) {
      return []
    }

    const poets = await this.poetDao.searchPoets(keyword.trim())
    return poets.map(p => ({
      type: 'poet' as const,
      id: p.id,
      title: p.name,
      subtitle: p.courtesyName ? `字${p.courtesyName}` : '',
      snippet: p.biography ? p.biography.substring(0, 50) : '',
      poet: p
    }))
  }

  /**
   * 综合搜索
   */
  async search(keyword: string): Promise<SearchResultItem[]> {
    const poemResults = await this.searchPoems(keyword)
    const poetResults = await this.searchPoets(keyword)
    return [...poetResults, ...poemResults]
  }
}

/**
 * 搜索结果项
 */
export interface SearchResultItem {
  type: 'poem' | 'poet'
  id: number
  title: string
  subtitle: string
  snippet: string
  poem?: Poem
  poet?: Poet
}
