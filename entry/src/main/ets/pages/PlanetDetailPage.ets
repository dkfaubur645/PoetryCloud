import { router } from '@kit.ArkUI'
import { PlanetViewModel } from '../viewmodel/PlanetViewModel'
import { Poem } from '../model/Poem'

/**
 * 行星详情页 — 诗词展示
 * 行星表面纹理 + 竖排/横排诗词文字
 */
@Entry
@Component
struct PlanetDetailPage {
  @State viewModel: PlanetViewModel = new PlanetViewModel()
  @State planetId: number = 0
  @State likeAnimating: boolean = false
  @State likeScale: number = 1
  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)
  @State canvasWidth: number = 360
  @State canvasHeight: number = 300

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, number>
    if (params && params['planetId']) {
      this.planetId = params['planetId'] as number
      this.viewModel.loadPlanetData(this.planetId)
    }
  }

  build() {
    Stack() {
      // 行星表面画布
      Column() {
        Canvas(this.ctx)
          .width('100%')
          .height(300)
          .onReady(() => this.renderPlanetSurface())
          .onAreaChange((_old: Area, newArea: Area) => {
            this.canvasWidth = newArea.width as number
            this.canvasHeight = newArea.height as number
            this.renderPlanetSurface()
          })
      }
      .width('100%')

      // 内容
      Column() {
        // 导航栏
        Row() {
          Button() {
            Text('← 返回')
              .fontSize(14)
              .fontColor('#AAAACC')
          }
          .backgroundColor('transparent')
          .onClick(() => router.back())

          Blank()

          if (this.viewModel.poem) {
            Text(this.viewModel.poem.title)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#E8E8F0')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('50%')
              .textAlign(TextAlign.Center)
          }

          Blank()

          // 点赞按钮
          Row() {
            Image($r('app.media.app_icon'))
              .width(20)
              .height(20)
              .fillColor(this.viewModel.isLiked ? '#FF4477' : '#666688')
            Text(`${this.viewModel.likeCount}`)
              .fontSize(14)
              .fontColor(this.viewModel.isLiked ? '#FF4477' : '#AAAACC')
          }
          .scale({ x: this.likeScale, y: this.likeScale })
          .onClick(() => {
            this.onLikeClick()
          })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12 })
        .backgroundColor('rgba(5, 5, 24, 0.8)')

        Scroll() {
          Column({ space: 20 }) {
            // 诗词正文
            if (this.viewModel.poem) {
              Column({ space: 8 }) {
                // 诗人/朝代信息
                Row({ space: 8 }) {
                  if (this.viewModel.poet) {
                    Text(this.viewModel.poet.name)
                      .fontSize(14)
                      .fontColor('#AAAACC')
                  }
                  if (this.viewModel.poem.poetName) {
                    Text(`· ${this.viewModel.poem.poetName}`)
                      .fontSize(14)
                      .fontColor('#8888AA')
                  }
                }
                .justifyContent(FlexAlign.Center)

                // 诗词正文（逐行显示）
                ForEach(
                  this.viewModel.poem.content.split('\n').filter(l => l.trim()),
                  (line: string, index: number) => {
                    Text(line)
                      .fontSize(22)
                      .fontColor('#E8E8F0')
                      .fontFamily('serif')
                      .letterSpacing(2)
                      .textAlign(TextAlign.Center)
                      .width('90%')
                      .margin({ bottom: 6 })
                  }
                )

                // 标签
                if (this.viewModel.poem.tags) {
                  Row({ space: 6 }) {
                    ForEach(
                      this.viewModel.poem.tags.split(',').filter(t => t.trim()),
                      (tag: string) => {
                        Text(tag.trim())
                          .fontSize(11)
                          .fontColor('#CCCCEE')
                          .backgroundColor('rgba(68, 102, 204, 0.2)')
                          .borderRadius(6)
                          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                      }
                    )
                  }
                  .justifyContent(FlexAlign.Center)
                  .width('90%')
                }
              }
              .padding(20)
              .borderRadius(12)
              .backgroundColor('rgba(20, 20, 45, 0.5)')
              .width('95%')
            }

            // 赏析
            if (this.viewModel.poem && this.viewModel.poem.appreciation) {
              Column({ space: 8 }) {
                Text('赏析')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#AAAACC')

                Text(this.viewModel.poem.appreciation)
                  .fontSize(14)
                  .fontColor('#8888AA')
                  .lineHeight(22)
                  .width('90%')
              }
              .padding(16)
              .borderRadius(12)
              .backgroundColor('rgba(20, 20, 45, 0.4)')
              .width('95%')
              .alignItems(HorizontalAlign.Start)
            }

            // 用户创建标识
            if (this.viewModel.poem && this.viewModel.poem.isUserCreated) {
              Row({ space: 6 }) {
                Text('✨ 用户创作')
                  .fontSize(12)
                  .fontColor('#FF9BBC')
              }
              .padding({ top: 8, bottom: 24 })
            }
          }
          .width('100%')
          .padding({ top: 16, bottom: 32 })
          .alignItems(HorizontalAlign.Center)
        }
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')

      if (this.viewModel.isLoading) {
        LoadingProgress()
          .width(40).height(40).color('#88CCEE')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#050518')
  }

  /**
   * 点赞按钮点击动画
   */
  onLikeClick(): void {
    this.likeAnimating = true

    // 缩放动画
    animateTo({
      duration: 150,
      curve: Curve.EaseOut,
      onFinish: () => {}
    }, () => {
      this.likeScale = 1.3
    })

    // 回弹
    setTimeout(() => {
      animateTo({
        duration: 200,
        curve: Curve.EaseInOut
      }, () => {
        this.likeScale = 1
      })
    }, 150)

    this.viewModel.toggleLike()
  }

  /**
   * 渲染行星表面
   */
  renderPlanetSurface(): void {
    const ctx = this.ctx
    const w = this.canvasWidth
    const h = this.canvasHeight
    const cx = w / 2
    const cy = h / 2
    const radius = Math.min(w, h) * 0.35

    ctx.clearRect(0, 0, w, h)

    // 深空背景
    const bgGrad = ctx.createLinearGradient(0, 0, 0, h)
    bgGrad.addColorStop(0, '#050518')
    bgGrad.addColorStop(0.5, '#0A0A28')
    bgGrad.addColorStop(1, '#050518')
    ctx.fillStyle = bgGrad
    ctx.fillRect(0, 0, w, h)

    if (!this.viewModel.poem) return

    const poem = this.viewModel.poem

    // 大气光晕
    const atmoGrad = ctx.createRadialGradient(cx, cy, radius * 0.9, cx, cy, radius * 1.6)
    atmoGrad.addColorStop(0, 'transparent')
    atmoGrad.addColorStop(0.5, poem.glowColor + '33')
    atmoGrad.addColorStop(1, 'transparent')
    ctx.beginPath()
    ctx.fillStyle = atmoGrad
    ctx.arc(cx, cy, radius * 1.6, 0, Math.PI * 2)
    ctx.fill()

    // 行星表面
    const surfaceGrad = ctx.createRadialGradient(
      cx - radius * 0.3, cy - radius * 0.3, 0,
      cx, cy, radius
    )
    surfaceGrad.addColorStop(0, '#FFFFFF33')
    surfaceGrad.addColorStop(0.3, poem.color)
    surfaceGrad.addColorStop(1, poem.color + '55')

    ctx.beginPath()
    ctx.fillStyle = surfaceGrad
    ctx.arc(cx, cy, radius, 0, Math.PI * 2)
    ctx.fill()

    // 环（气态巨行星和用户行星）
    if (poem.planetType === 'GAS_GIANT' || poem.planetType === 'USER_PLANET') {
      ctx.beginPath()
      ctx.strokeStyle = poem.glowColor + '66'
      ctx.lineWidth = 3
      ctx.ellipse(cx, cy, radius * 1.5, radius * 0.25, -0.2, 0, Math.PI * 2)
      ctx.stroke()
    }

    // 背景星
    for (let i = 0; i < 80; i++) {
      ctx.fillStyle = `rgba(255, 255, 255, ${0.2 + Math.random() * 0.5})`
      ctx.fillRect(Math.random() * w, Math.random() * h * 0.5, 1, 1)
    }
  }
}
