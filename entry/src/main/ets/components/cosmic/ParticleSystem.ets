/**
 * 粒子系统 — 可复用的粒子引擎
 * 用于星空背景、星云效果、星系粒子等
 */
export class ParticleSystem {
  private particles: Particle[] = []
  private pool: Particle[] = []  // 对象池

  /**
   * 创建/初始化粒子
   */
  initialize(count: number, generator: () => Particle): void {
    this.particles = []
    for (let i = 0; i < count; i++) {
      this.particles.push(generator())
    }
  }

  /**
   * 从对象池获取粒子
   */
  acquire(): Particle {
    return this.pool.pop() || {
      x: 0, y: 0,
      vx: 0, vy: 0,
      life: 1, maxLife: 1,
      size: 1, opacity: 1,
      color: '#FFFFFF'
    }
  }

  /**
   * 归还粒子到对象池
   */
  release(particle: Particle): void {
    if (this.pool.length < 1000) {
      this.pool.push(particle)
    }
  }

  /**
   * 更新所有粒子
   * @param dt 时间增量（秒）
   * @param onUpdate 每帧更新回调（可用于跳过渲染以外的逻辑）
   */
  update(dt: number, onUpdate?: (p: Particle, i: number) => void): void {
    for (let i = this.particles.length - 1; i >= 0; i--) {
      const p = this.particles[i]
      p.x += p.vx * dt
      p.y += p.vy * dt
      p.life -= dt / p.maxLife

      if (onUpdate) {
        onUpdate(p, i)
      }

      // 生命耗尽 → 重置到新位置
      if (p.life <= 0) {
        this.respawnParticle(p)
      }
    }
  }

  /**
   * 重置粒子位置和生命
   */
  private respawnParticle(p: Particle): void {
    p.x = Math.random() * 2000 - 1000
    p.y = Math.random() * 2000 - 1000
    p.life = 1
    p.maxLife = 3 + Math.random() * 7
    p.opacity = 0.2 + Math.random() * 0.8
  }

  /**
   * 创建深层星空背景粒子
   */
  static createBackgroundStar(): Particle {
    const dist = Math.random()
    return {
      x: Math.random() * 2000 - 1000,
      y: Math.random() * 2000 - 1000,
      vx: (Math.random() - 0.5) * 2,
      vy: (Math.random() - 0.5) * 2,
      life: Math.random(),
      maxLife: 5 + Math.random() * 15,
      size: 0.5 + Math.random() * 2.5,
      opacity: 0.3 + dist * 0.7,
      color: BackgroundStarColor()
    }
  }

  /**
   * 获取所有粒子（用于渲染）
   */
  getParticles(): Particle[] {
    return this.particles
  }
}

/**
 * 粒子数据结构
 */
export interface Particle {
  x: number
  y: number
  vx: number
  vy: number
  life: number
  maxLife: number
  size: number
  opacity: number
  color: string
}

/**
 * 生成随机背景星颜色（偏白/蓝/黄）
 */
function BackgroundStarColor(): string {
  const r = Math.random()
  if (r < 0.6) return '#FFFFFF'
  if (r < 0.8) return '#CCDDFF'
  if (r < 0.9) return '#FFEECC'
  return '#FFCCCC'
}
