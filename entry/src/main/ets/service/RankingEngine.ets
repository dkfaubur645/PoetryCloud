import { Poem } from '../model/Poem'

/**
 * 评分临时结构
 */
interface ScoredPoem {
  poem: Poem
  score: number
}

/**
 * 排名计算引擎
 * 综合多个因素计算诗词热度分数
 */
export class RankingEngine {

  /** 点赞数权重 */
  private static readonly LIKE_WEIGHT = 0.70
  /** 时效性权重（新诗加成） */
  private static readonly RECENCY_WEIGHT = 0.15
  /** 诗词长度权重 */
  private static readonly LENGTH_WEIGHT = 0.15

  /**
   * 计算单首诗词的热度分数
   */
  calculateScore(poem: Poem, now: number): number {
    let score = 0

    // 1. 点赞分（归一化到0-100）
    const likeScore = Math.min(poem.likeCount, 1000) / 1000 * 100

    // 2. 时效分（用户创作诗，7天内有加成）
    let recencyScore = 0
    if (poem.isUserCreated) {
      const ageDays = (now - poem.createdAt) / (1000 * 60 * 60 * 24)
      recencyScore = Math.max(0, 100 - ageDays * 14)  // 7天衰减到0
    }

    // 3. 长度分（适中长度更好）
    const contentLength = poem.content.length
    let lengthScore = 0
    if (contentLength >= 20 && contentLength <= 200) {
      lengthScore = 100  // 最佳长度范围
    } else if (contentLength < 20) {
      lengthScore = contentLength / 20 * 100  // 太短扣分
    } else {
      lengthScore = Math.max(0, 100 - (contentLength - 200) / 5)  // 太长扣分
    }

    score = likeScore * RankingEngine.LIKE_WEIGHT +
      recencyScore * RankingEngine.RECENCY_WEIGHT +
      lengthScore * RankingEngine.LENGTH_WEIGHT

    return Math.round(score * 100) / 100
  }

  /**
   * 批量计算排名
   */
  rankPoems(poems: Poem[]): RankedPoem[] {
    const now = Date.now()
    const scored: ScoredPoem[] = []
    for (const p of poems) {
      const sp: ScoredPoem = { poem: p, score: this.calculateScore(p, now) }
      scored.push(sp)
    }
    scored.sort((a: ScoredPoem, b: ScoredPoem) => b.score - a.score)
    const result: RankedPoem[] = []
    for (let i = 0; i < scored.length; i++) {
      const rp: RankedPoem = { poem: scored[i].poem, score: scored[i].score, rank: i + 1 }
      result.push(rp)
    }
    return result
  }

  /**
   * 获取星云视觉效果参数
   * 分数越高 → 星云越亮越大
   */
  getNebulaVisualParams(score: number, maxScore: number): NebulaVisualParams {
    const ratio = maxScore > 0 ? score / maxScore : 0

    return {
      opacity: 0.15 + ratio * 0.7,           // 0.15 → 0.85
      size: 30 + ratio * 80,                  // 30 → 110 像素
      pulseSpeed: 0.5 + ratio * 1.5,          // 脉冲速度
      glowIntensity: 0.3 + ratio * 0.7        // 发光强度
    }
  }
}

/**
 * 排名后的诗词
 */
export interface RankedPoem {
  poem: Poem
  score: number
  rank: number
}

/**
 * 星云视觉参数
 */
export interface NebulaVisualParams {
  opacity: number
  size: number
  pulseSpeed: number
  glowIntensity: number
}
