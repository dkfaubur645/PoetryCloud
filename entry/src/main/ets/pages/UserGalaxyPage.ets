import { router } from '@kit.ArkUI'
import { UserGalaxyViewModel } from '../viewmodel/UserGalaxyViewModel'
import { Poem } from '../model/Poem'

/**
 * 用户星系页
 * 展示用户创作的所有诗词
 */
@Entry
@Component
struct UserGalaxyPage {
  @State viewModel: UserGalaxyViewModel = new UserGalaxyViewModel()
  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)
  @State canvasWidth: number = 360
  @State canvasHeight: number = 250

  aboutToAppear(): void {
    this.viewModel.loadUserPoems()
  }

  build() {
    Stack() {
      // 背景画布
      Column() {
        Canvas(this.ctx)
          .width('100%')
          .height(250)
          .onReady(() => this.renderUserGalaxy())
          .onAreaChange((_old: Area, newArea: Area) => {
            this.canvasWidth = newArea.width as number
            this.canvasHeight = newArea.height as number
            this.renderUserGalaxy()
          })
      }

      // 内容
      Column() {
        // 导航栏
        Row() {
          Button() {
            Text('← 返回宇宙')
              .fontSize(14)
              .fontColor('#AAAACC')
          }
          .backgroundColor('transparent')
          .onClick(() => router.back())

          Blank()

          Text('我的星系')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF9BBC')

          Blank()
          Row().width(60)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12 })
        .backgroundColor('rgba(5, 5, 24, 0.8)')

        // 统计
        Row({ space: 24 }) {
          Column({ space: 2 }) {
            Text(`${this.viewModel.poems.length}`)
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF9BBC')
            Text('首诗篇')
              .fontSize(12)
              .fontColor('#8888AA')
          }

          Column({ space: 2 }) {
            Text(`${this.viewModel.totalLikes}`)
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF9BBC')
            Text('次点赞')
              .fontSize(12)
              .fontColor('#8888AA')
          }
        }
        .padding({ top: 16, bottom: 12 })

        // 诗词列表
        if (this.viewModel.poems.length === 0 && !this.viewModel.isLoading) {
          // 空状态
          Column({ space: 16 }) {
            Text('🪐')
              .fontSize(64)

            Text('你的星系还很空旷')
              .fontSize(18)
              .fontColor('#AAAACC')

            Text('去创作你的第一首诗吧')
              .fontSize(14)
              .fontColor('#777799')

            Button('开始创作 →')
              .fontSize(16)
              .fontColor('#FFFFFF')
              .backgroundColor('rgba(68, 102, 204, 0.5)')
              .borderRadius(20)
              .padding({ left: 24, right: 24, top: 10, bottom: 10 })
              .margin({ top: 8 })
              .onClick(() => {
                router.pushUrl({ url: 'pages/PoemCreationPage' })
              })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          Scroll() {
            Column({ space: 10 }) {
              ForEach(this.viewModel.poems, (poem: Poem) => {
                this.UserPlanetCard(poem)
              })
            }
            .padding(16)
          }
          .layoutWeight(1)
        }
      }
      .width('100%')
      .height('100%')

      if (this.viewModel.isLoading) {
        LoadingProgress()
          .width(40).height(40).color('#FF6B9D')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#050518')
  }

  @Builder
  UserPlanetCard(poem: Poem) {
    Row({ space: 12 }) {
      // 行星图标
      Circle({ width: 40, height: 40 })
        .fill(poem.color)
        .shadow({ radius: 8, color: poem.glowColor, offsetX: 0, offsetY: 0 })

      Column({ space: 4 }) {
        Text(poem.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#E8E8F0')

        Text(poem.getFirstLine())
          .fontSize(12)
          .fontColor('#8888AA')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Column({ space: 2 }) {
        Text(`❤️ ${poem.likeCount}`)
          .fontSize(14)
          .fontColor('#FF4477')
        Text(poem.tags ? poem.tags.split(',')[0] : '')
          .fontSize(10)
          .fontColor('#777799')
      }
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .padding(12)
    .backgroundColor('rgba(20, 20, 45, 0.5)')
    .borderRadius(10)
    .border({ width: 1, color: poem.glowColor + '22', style: BorderStyle.Solid })
    .onClick(() => {
      router.pushUrl({
        url: 'pages/PlanetDetailPage',
        params: { planetId: poem.id, starId: 0 }
      })
    })
  }

  renderUserGalaxy(): void {
    const ctx = this.ctx
    const w = this.canvasWidth
    const h = this.canvasHeight
    ctx.clearRect(0, 0, w, h)

    ctx.fillStyle = '#050518'
    ctx.fillRect(0, 0, w, h)

    // 环形星系 — 用户星系
    const cx = w / 2
    const cy = h / 2
    const ringRadius = Math.min(w, h) * 0.3

    // 光晕
    const glow = ctx.createRadialGradient(cx, cy, 0, cx, cy, ringRadius * 1.5)
    glow.addColorStop(0, '#FF6B9D22')
    glow.addColorStop(0.5, '#FF9BBC10')
    glow.addColorStop(1, 'transparent')
    ctx.beginPath()
    ctx.fillStyle = glow
    ctx.arc(cx, cy, ringRadius * 1.5, 0, Math.PI * 2)
    ctx.fill()

    // 环
    ctx.beginPath()
    ctx.strokeStyle = '#FF6B9D44'
    ctx.lineWidth = 2
    ctx.arc(cx, cy, ringRadius, 0, Math.PI * 2)
    ctx.stroke()

    // 环上粒子 — 代表用户的行星
    const count = Math.max(6, this.viewModel.poems.length)
    for (let i = 0; i < count; i++) {
      const angle = (i / count) * Math.PI * 2
      const px = cx + Math.cos(angle) * ringRadius
      const py = cy + Math.sin(angle) * ringRadius * 0.5

      // 粒子
      ctx.beginPath()
      ctx.fillStyle = i < this.viewModel.poems.length ? '#FF9BBC' : '#FF6B9D44'
      ctx.arc(px, py, 3, 0, Math.PI * 2)
      ctx.fill()
    }

    // 中心星
    const coreGlow = ctx.createRadialGradient(cx, cy, 0, cx, cy, 25)
    coreGlow.addColorStop(0, '#FFFFFF')
    coreGlow.addColorStop(0.3, '#FF9BBC')
    coreGlow.addColorStop(1, 'transparent')
    ctx.beginPath()
    ctx.fillStyle = coreGlow
    ctx.arc(cx, cy, 25, 0, Math.PI * 2)
    ctx.fill()
  }
}
