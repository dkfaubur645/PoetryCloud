import { router } from '@kit.ArkUI'
import { StarViewModel } from '../viewmodel/StarViewModel'
import { PlanetType } from '../model/CosmicEntity'
import { Poem } from '../model/Poem'

/**
 * 恒星详情页
 * 展示一个诗人的所有诗词（行星），以行星轨道布局排列
 */
@Entry
@Component
struct StarDetailPage {
  @State viewModel: StarViewModel = new StarViewModel()
  @State starId: number = 0
  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)
  @State canvasWidth: number = 360
  @State canvasHeight: number = 780

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, number>
    if (params && params['starId']) {
      this.starId = params['starId'] as number
      this.viewModel.loadStarData(this.starId)
    }
  }

  build() {
    Stack() {
      // 星场背景
      Canvas(this.ctx)
        .width('100%')
        .height('100%')
        .onReady(() => this.renderStarBackground())
        .onAreaChange((_old: Area, newArea: Area) => {
          this.canvasWidth = newArea.width as number
          this.canvasHeight = newArea.height as number
          this.renderStarBackground()
        })

      // 内容层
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

          if (this.viewModel.star) {
            Text(this.viewModel.star.name)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFE8A0')
          }

          Blank()
          Row().width(60)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12 })
        .backgroundColor('rgba(5, 5, 24, 0.8)')

        // 诗人信息
        if (this.viewModel.star) {
          Column({ space: 4 }) {
            if (this.viewModel.star.courtesyName) {
              Text(`字${this.viewModel.star.courtesyName}`)
                .fontSize(14)
                .fontColor('#AAAACC')
            }
            if (this.viewModel.dynasty) {
              Text(this.viewModel.dynasty.dynastyName)
                .fontSize(13)
                .fontColor('#8888AA')
            }
            if (this.viewModel.star.biography) {
              Text(this.viewModel.star.biography)
                .fontSize(12)
                .fontColor('#777799')
                .maxLines(3)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .textAlign(TextAlign.Center)
            }
          }
          .width('90%')
          .padding({ top: 12, bottom: 12 })
          .alignItems(HorizontalAlign.Center)
        }

        // 诗词行星列表
        Scroll() {
          Column({ space: 12 }) {
            ForEach(this.viewModel.poems, (poem: Poem, index: number) => {
              this.PlanetCard(poem, index)
            })
          }
          .padding(16)
        }
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')

      if (this.viewModel.isLoading) {
        LoadingProgress()
          .width(40).height(40).color('#FFD700')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#050518')
  }

  @Builder
  PlanetCard(poem: Poem, index: number) {
    Row({ space: 12 }) {
      // 行星图标
      Stack() {
        Circle({ width: 36, height: 36 })
          .fill(poem.color)
        Circle({ width: 8, height: 8 })
          .fill(`${poem.glowColor}AA`)
          .position({ x: 5, y: 5 })
      }

      Column({ space: 4 }) {
        Text(poem.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#E8E8F0')

        Text(poem.getFirstLine())
          .fontSize(13)
          .fontColor('#8888AA')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row({ space: 12 }) {
          Text(this.getPlanetTypeLabel(poem.planetType))
            .fontSize(10)
            .fontColor('#FFFFFF')
            .backgroundColor(this.getPlanetTypeColor(poem.planetType))
            .borderRadius(6)
            .padding({ left: 6, right: 6, top: 1, bottom: 1 })

          Text(`❤️ ${poem.likeCount}`)
            .fontSize(11)
            .fontColor('#9999BB')
        }
      }
      .alignItems(HorizontalAlign.Start)

      Blank()

      Text('›')
        .fontSize(20)
        .fontColor('#555577')
    }
    .width('100%')
    .padding(14)
    .backgroundColor('rgba(20, 20, 45, 0.6)')
    .borderRadius(10)
    .border({ width: 1, color: poem.glowColor + '22', style: BorderStyle.Solid })
    .onClick(() => {
      router.pushUrl({
        url: 'pages/PlanetDetailPage',
        params: { planetId: poem.id, starId: poem.poetId }
      })
    })
  }

  getPlanetTypeLabel(type: string): string {
    switch (type) {
      case 'TERRESTRIAL': return '类地'
      case 'GAS_GIANT': return '气态巨星'
      case 'ICE_WORLD': return '冰世界'
      case 'LAVA_WORLD': return '熔岩世界'
      case 'OCEAN_WORLD': return '海洋世界'
      default: return '星辰'
    }
  }

  getPlanetTypeColor(type: string): string {
    switch (type) {
      case 'TERRESTRIAL': return '#8B7355'
      case 'GAS_GIANT': return '#C8A86E'
      case 'ICE_WORLD': return '#88CCEE'
      case 'LAVA_WORLD': return '#E04444'
      case 'OCEAN_WORLD': return '#4488CC'
      default: return '#888888'
    }
  }

  renderStarBackground(): void {
    const ctx = this.ctx
    const w = this.canvasWidth
    const h = this.canvasHeight
    ctx.clearRect(0, 0, w, h)
    ctx.fillStyle = '#050518'
    ctx.fillRect(0, 0, w, h)

    // 中心恒星光晕
    const gradient = ctx.createRadialGradient(w / 2, h / 4, 0, w / 2, h / 4, w * 0.5)
    gradient.addColorStop(0, '#FFD70018')
    gradient.addColorStop(0.5, '#FF990010')
    gradient.addColorStop(1, 'transparent')
    ctx.beginPath()
    ctx.fillStyle = gradient
    ctx.arc(w / 2, h / 4, w * 0.5, 0, Math.PI * 2)
    ctx.fill()

    // 背景星
    for (let i = 0; i < 150; i++) {
      ctx.fillStyle = `rgba(255, 255, 255, ${0.2 + Math.random() * 0.4})`
      ctx.fillRect(Math.random() * w, Math.random() * h, 1, 1)
    }
  }
}

