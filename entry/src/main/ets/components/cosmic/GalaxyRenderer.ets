import { Dynasty } from '../../model/Dynasty'
import { CosmicCoordinator } from '../../common/utils/CosmicCoordinator'
import { MathUtils } from '../../common/utils/MathUtils'
import { GalaxyShape } from '../../model/CosmicEntity'

/**
 * 星系渲染器
 * 根据不同星系形态（螺旋/椭圆/不规则/环形）渲染星系粒子效果
 */
export class GalaxyRenderer {
  /** 每个星系的随机种子缓存 */
  private seeds: Map<number, () => number> = new Map()

  /**
   * 渲染星系
   */
  renderGalaxy(
    ctx: CanvasRenderingContext2D,
    galaxy: Dynasty,
    coordinator: CosmicCoordinator,
    dt: number
  ): void {
    const projected = coordinator.project3Dto2D(
      galaxy.positionX, galaxy.positionY, galaxy.positionZ
    )
    const cx = projected[0]
    const cy = projected[1]
    const scale = projected[2]

    // 视锥裁剪
    if (cx < -200 || cy < -200 ||
      cx > coordinator.viewportWidth + 200 ||
      cy > coordinator.viewportHeight + 200) {
      return
    }

    const scaledSize = galaxy.size * scale

    switch (galaxy.galaxyShape) {
      case GalaxyShape.SPIRAL:
        this.renderSpiral(ctx, cx, cy, scaledSize, galaxy)
        break
      case GalaxyShape.ELLIPTICAL:
        this.renderElliptical(ctx, cx, cy, scaledSize, galaxy)
        break
      case GalaxyShape.IRREGULAR:
        this.renderIrregular(ctx, cx, cy, scaledSize, galaxy)
        break
      case GalaxyShape.RING:
        this.renderRing(ctx, cx, cy, scaledSize, galaxy)
        break
      default:
        this.renderSpiral(ctx, cx, cy, scaledSize, galaxy)
    }

    // 星系芯
    this.renderCore(ctx, cx, cy, scaledSize, galaxy)

    // 星系标签（仅在足够大时显示）
    if (scaledSize > 40) {
      this.renderLabel(ctx, cx, cy, scaledSize, galaxy)
    }
  }

  /**
   * 获取或创建星系种子随机函数
   */
  private getRandom(galaxyId: number): () => number {
    if (!this.seeds.has(galaxyId)) {
      this.seeds.set(galaxyId, MathUtils.seededRandom(galaxyId * 7919 + 17))
    }
    return this.seeds.get(galaxyId)!
  }

  /**
   * 螺旋星系 — 唐代
   */
  private renderSpiral(
    ctx: CanvasRenderingContext2D,
    cx: number, cy: number, size: number,
    galaxy: Dynasty
  ): void {
    const arms = 4
    const particleCount = Math.min(250, Math.floor(size * 3))
    const rand = this.getRandom(galaxy.id)

    // 星系盘光晕
    const haloGradient = ctx.createRadialGradient(cx, cy, 0, cx, cy, size * 1.2)
    haloGradient.addColorStop(0, galaxy.glowColor + '44')
    haloGradient.addColorStop(0.4, galaxy.color + '22')
    haloGradient.addColorStop(1, 'transparent')

    ctx.beginPath()
    ctx.fillStyle = haloGradient
    ctx.arc(cx, cy, size * 1.2, 0, Math.PI * 2)
    ctx.fill()

    // 螺旋臂粒子
    for (let i = 0; i < particleCount; i++) {
      const armIndex = i % arms
      const armAngle = (armIndex / arms) * Math.PI * 2 + rand() * 0.1
      const t = rand() // 沿臂的距离
      const r = t * size

      // 对数螺旋
      const spiralAngle = armAngle + t * Math.PI * 1.6 + (rand() - 0.5) * 0.35

      const px = cx + Math.cos(spiralAngle) * r
      const py = cy + Math.sin(spiralAngle) * r * 0.55  // 压扁

      // 越靠外越暗
      const alpha = Math.floor((1 - t * 0.85) * 200 + 30)
      const hexColor = galaxy.color + alpha.toString(16).padStart(2, '0')

      ctx.fillStyle = hexColor
      ctx.fillRect(px - 0.8, py - 0.8, 1.6, 1.6)
    }
  }

  /**
   * 椭圆星系 — 宋代
   */
  private renderElliptical(
    ctx: CanvasRenderingContext2D,
    cx: number, cy: number, size: number,
    galaxy: Dynasty
  ): void {
    const particleCount = Math.min(200, Math.floor(size * 2.5))
    const rand = this.getRandom(galaxy.id)
    const ratio = 0.55  // 椭圆短轴比例

    // 椭圆光晕
    ctx.beginPath()
    const haloGradient = ctx.createRadialGradient(cx, cy, 0, cx, cy, size)
    haloGradient.addColorStop(0, galaxy.glowColor + '55')
    haloGradient.addColorStop(0.5, galaxy.color + '22')
    haloGradient.addColorStop(1, 'transparent')
    ctx.fillStyle = haloGradient
    ctx.ellipse(cx, cy, size, size * ratio, 0, 0, Math.PI * 2)
    ctx.fill()

    // 椭圆内粒子
    for (let i = 0; i < particleCount; i++) {
      const angle = rand() * Math.PI * 2
      const r = rand() * size
      const px = cx + Math.cos(angle) * r
      const py = cy + Math.sin(angle) * r * ratio

      const distFromCenter = Math.sqrt(
        ((px - cx) / size) ** 2 + ((py - cy) / (size * ratio)) ** 2
      )
      const alpha = Math.floor((1 - distFromCenter) * 180 + 40)

      ctx.fillStyle = galaxy.color + Math.max(0, alpha).toString(16).padStart(2, '0')
      ctx.fillRect(px - 0.6, py - 0.6, 1.2, 1.2)
    }
  }

  /**
   * 不规则星系 — 元代
   */
  private renderIrregular(
    ctx: CanvasRenderingContext2D,
    cx: number, cy: number, size: number,
    galaxy: Dynasty
  ): void {
    const particleCount = Math.min(180, Math.floor(size * 2.2))
    const rand = this.getRandom(galaxy.id)
    const clusters = 3

    // 多个不规则星团
    for (let c = 0; c < clusters; c++) {
      const clusterAngle = (c / clusters) * Math.PI * 2
      const clusterDist = size * 0.35
      const ccx = cx + Math.cos(clusterAngle) * clusterDist
      const ccy = cy + Math.sin(clusterAngle) * clusterDist * 0.5
      const clusterSize = size * 0.35

      for (let i = 0; i < Math.floor(particleCount / clusters); i++) {
        const angle = rand() * Math.PI * 2
        const r = rand() * clusterSize * (0.6 + rand() * 0.4)
        const px = ccx + Math.cos(angle) * r
        const py = ccy + Math.sin(angle) * r * 0.7

        const alpha = Math.floor((1 - r / clusterSize) * 160 + 40)
        ctx.fillStyle = galaxy.color + Math.max(0, alpha).toString(16).padStart(2, '0')
        ctx.fillRect(px - 0.7, py - 0.7, 1.4, 1.4)
      }
    }
  }

  /**
   * 环形星系 — 用户星系
   */
  private renderRing(
    ctx: CanvasRenderingContext2D,
    cx: number, cy: number, size: number,
    galaxy: Dynasty
  ): void {
    const particleCount = Math.min(200, Math.floor(size * 2.5))
    const rand = this.getRandom(galaxy.id)
    const ringRadius = size * 0.7
    const ringWidth = size * 0.2

    // 环光晕
    ctx.beginPath()
    ctx.strokeStyle = galaxy.glowColor + '44'
    ctx.lineWidth = ringWidth
    ctx.arc(cx, cy, ringRadius, 0, Math.PI * 2)
    ctx.stroke()

    // 环上粒子
    for (let i = 0; i < particleCount; i++) {
      const angle = rand() * Math.PI * 2
      const r = ringRadius + (rand() - 0.5) * ringWidth
      const px = cx + Math.cos(angle) * r
      const py = cy + Math.sin(angle) * r * 0.5

      const alpha = Math.floor(120 + rand() * 100)
      ctx.fillStyle = galaxy.color + alpha.toString(16).padStart(2, '0')
      ctx.fillRect(px - 0.8, py - 0.8, 1.6, 1.6)
    }
  }

  /**
   * 星系核心光点
   */
  private renderCore(
    ctx: CanvasRenderingContext2D,
    cx: number, cy: number, size: number,
    galaxy: Dynasty
  ): void {
    const coreSize = Math.max(3, size * 0.1)

    // 外层光晕
    const outerGlow = ctx.createRadialGradient(cx, cy, 0, cx, cy, coreSize * 4)
    outerGlow.addColorStop(0, '#FFFFFF')
    outerGlow.addColorStop(0.2, galaxy.glowColor)
    outerGlow.addColorStop(1, 'transparent')

    ctx.beginPath()
    ctx.fillStyle = outerGlow
    ctx.arc(cx, cy, coreSize * 4, 0, Math.PI * 2)
    ctx.fill()

    // 内芯
    const innerGlow = ctx.createRadialGradient(cx, cy, 0, cx, cy, coreSize)
    innerGlow.addColorStop(0, '#FFFFFF')
    innerGlow.addColorStop(1, galaxy.color)

    ctx.beginPath()
    ctx.fillStyle = innerGlow
    ctx.arc(cx, cy, coreSize, 0, Math.PI * 2)
    ctx.fill()
  }

  /**
   * 星系名称标签
   */
  private renderLabel(
    ctx: CanvasRenderingContext2D,
    cx: number, cy: number, size: number,
    galaxy: Dynasty
  ): void {
    const labelY = cy - size * 1.4
    const fontSize = Math.max(10, Math.min(18, size * 0.25))

    ctx.font = `${fontSize}px sans-serif`
    ctx.textAlign = 'center'
    ctx.textBaseline = 'bottom'

    // 文字描边（提高可读性）
    ctx.strokeStyle = 'rgba(5, 5, 21, 0.8)'
    ctx.lineWidth = 3
    ctx.strokeText(galaxy.name, cx, labelY)

    // 文字填充
    ctx.fillStyle = galaxy.glowColor
    ctx.fillText(galaxy.name, cx, labelY)

    // 诗词数量（小字副标题）
    if (galaxy.starCount > 0) {
      ctx.font = `${fontSize * 0.6}px sans-serif`
      ctx.strokeText(`${galaxy.starCount}位诗人 · ${galaxy.poemCount}首诗词`, cx, labelY + fontSize + 4)
      ctx.fillStyle = 'rgba(255, 255, 255, 0.6)'
      ctx.fillText(`${galaxy.starCount}位诗人 · ${galaxy.poemCount}首诗词`, cx, labelY + fontSize + 4)
    }
  }
}
