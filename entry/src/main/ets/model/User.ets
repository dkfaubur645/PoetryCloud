/**
 * 用户模型
 */
@Observed
export class User {
  id: number = 0
  /** 显示名称 */
  displayName: string = ''
  /** 注册时间 */
  createdAt: number = 0
  /** 创作诗词总数 */
  totalPoems: number = 0
  /** 收到的总点赞数 */
  totalLikesReceived: number = 0
  /** 用户星系的主题色 */
  galaxyColor: string = '#FF6B9D'

  constructor(data?: Partial<User>) {
    if (data) {
      if (data.id !== undefined) this.id = data.id
      if (data.displayName !== undefined) this.displayName = data.displayName
      if (data.createdAt !== undefined) this.createdAt = data.createdAt
      if (data.totalPoems !== undefined) this.totalPoems = data.totalPoems
      if (data.totalLikesReceived !== undefined) this.totalLikesReceived = data.totalLikesReceived
      if (data.galaxyColor !== undefined) this.galaxyColor = data.galaxyColor
    }
  }
}
