/**
 * 点赞记录
 */
export class LikeRecord {
  id: number = 0
  /** 点赞用户ID */
  userId: number = 0
  /** 被点赞诗词ID */
  poemId: number = 0
  /** 点赞时间 */
  createdAt: number = 0
  /** 点赞是否有效（支持取消） */
  isActive: boolean = true

  constructor(data?: Partial<LikeRecord>) {
    if (data) {
      Object.assign(this, data)
    }
  }
}
