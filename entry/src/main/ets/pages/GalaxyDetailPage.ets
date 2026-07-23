import { router } from '@kit.ArkUI'
import { GalaxyViewModel } from '../viewmodel/GalaxyViewModel'
import { RouteConstants, StarParams } from '../common/constants/RouteConstants'
import { StarType } from '../model/CosmicEntity'

/**
 * 星系详情页
 * 展示一个朝代下的所有诗人（恒星），以星空布局排列
 */
@Entry
@Component
struct GalaxyDetailPage {
  @State viewModel: GalaxyViewModel = new GalaxyViewModel()
  @State galaxyId: number = 0
  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)
  @State canvasWidth: number = 360
  @State canvasHeight: number = 780

  aboutToAppear(): void {
    // 从路由参数获取星系ID
    const params = router.getParams() as Record<string, number>
    if (params && params['galaxyId']) {
      this.galaxyId = params['galaxyId'] as number
      this.viewModel.loadGalaxyData(this.galaxyId)
    }
  }

  build() {
    Stack() {
      // 背景画布 — 星系近景
      Canvas(this.ctx)
        .width('100%')
        .height('100%')
        .onReady(() => {
          this.renderGalaxyBackground()
        })
        .onAreaChange((_old: Area, newArea: Area) => {
          this.canvasWidth = newArea.width as number
          this.canvasHeight = newArea.height as number
          this.renderGalaxyBackground()
        })

      // 内容层
      Column() {
        // 顶部导航
        Row() {
          Button() {
            Text('← 返回宇宙')
              .fontSize(14)
              .fontColor('#AAAACC')
          }
          .backgroundColor('transparent')
          .onClick(() => router.back())

          Blank()

          if (this.viewModel.galaxy) {
            Text(this.viewModel.galaxy.name)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#E8E8F0')
          }

          Blank()

          Row().width(60)  // 占位平衡
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12 })
        .backgroundColor('rgba(5, 5, 24, 0.8)')

        // 星系信息标题
        if (this.viewModel.galaxy) {
          Column({ space: 6 }) {
            Text(`${this.viewModel.galaxy.dynastyName} · ${this.viewModel.galaxy.periodStart}-${this.viewModel.galaxy.periodEnd}年`)
              .fontSize(14)
              .fontColor('#8888AA')
            Text(this.viewModel.galaxy.description)
              .fontSize(13)
              .fontColor('#777799')
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .textAlign(TextAlign.Center)
              .width('85%')
          }
          .padding({ top: 16, bottom: 8, left: 20, right: 20 })
          .alignItems(HorizontalAlign.Center)
        }

        // 诗人列表（恒星排列）
        Scroll() {
          Grid() {
            ForEach(this.viewModel.poets, (poet: Poet) => {
              GridItem() {
                this.StarCard(poet)
              }
            })
          }
          .columnsTemplate('1fr 1fr')
          .columnsGap(12)
          .rowsGap(12)
          .padding(16)
        }
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')

      // 加载指示器
      if (this.viewModel.isLoading) {
        LoadingProgress()
          .width(40)
          .height(40)
          .color('#4466CC')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#050518')
  }

  /**
   * 诗人卡片
   */
  @Builder
  StarCard(poet: Poet) {
    Column({ space: 8 }) {
      // 恒星图标
      Stack() {
        Circle({ width: 50, height: 50 })
          .fill(poet.glowColor + '33')

        Circle({ width: 30, height: 30 })
          .fill(poet.color)

        Circle({ width: 10, height: 10 })
          .fill('#FFFFFF')
          .shadow({ radius: 8, color: poet.glowColor, offsetX: 0, offsetY: 0 })
      }

      // 诗人名
      Text(poet.name)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#E8E8F0')

      // 字号
      if (poet.courtesyName) {
        Text(`字${poet.courtesyName}`)
          .fontSize(12)
          .fontColor('#8888AA')
      }

      // 诗词数和点赞
      Row({ space: 16 }) {
        Text(`📜 ${poet.poemCount}首`)
          .fontSize(11)
          .fontColor('#777799')
        Text(`❤️ ${poet.totalLikes}`)
          .fontSize(11)
          .fontColor('#777799')
      }

      // 恒星类型标签
      Text(this.getStarTypeLabel(poet.starType))
        .fontSize(10)
        .fontColor('#FFFFFF')
        .backgroundColor(this.getStarTypeColor(poet.starType))
        .borderRadius(8)
        .padding({ left: 8, right: 8, top: 2, bottom: 2 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('rgba(15, 15, 40, 0.6)')
    .borderRadius(12)
    .border({ width: 1, color: poet.glowColor + '33', style: BorderStyle.Solid })
    .onClick(() => {
      router.pushUrl({
        url: 'pages/StarDetailPage',
        params: {
          starId: poet.id,
          galaxyId: poet.dynastyId
        }
      })
    })
  }

  getStarTypeLabel(starType: string): string {
    switch (starType) {
      case 'SUPERGIANT': return '超巨星'
      case 'GIANT': return '巨星'
      case 'NEUTRON': return '中子星'
      default: return '主序星'
    }
  }

  getStarTypeColor(starType: string): string {
    switch (starType) {
      case 'SUPERGIANT': return '#FF8800'
      case 'GIANT': return '#FF9900'
      case 'NEUTRON': return '#6688CC'
      default: return '#8888AA'
    }
  }

  renderGalaxyBackground(): void {
    const ctx = this.ctx
    const w = this.canvasWidth
    const h = this.canvasHeight

    ctx.clearRect(0, 0, w, h)
    ctx.fillStyle = '#050518'
    ctx.fillRect(0, 0, w, h)

    // 渲染背景星
    for (let i = 0; i < 200; i++) {
      const sx = (i * 7919 + 17) % w
      const sy = (i * 6271 + 31) % h
      const alpha = 0.3 + ((i * 5323) % 70) / 100
      ctx.fillStyle = `rgba(255, 255, 255, ${alpha})`
      ctx.fillRect(sx, sy, 1, 1)
    }

    // 中心星云光晕
    if (this.viewModel.galaxy) {
      const gradient = ctx.createRadialGradient(w / 2, h / 4, 0, w / 2, h / 4, w * 0.6)
      gradient.addColorStop(0, this.viewModel.galaxy.glowColor + '22')
      gradient.addColorStop(0.5, this.viewModel.galaxy.color + '10')
      gradient.addColorStop(1, 'transparent')
      ctx.beginPath()
      ctx.fillStyle = gradient
      ctx.arc(w / 2, h / 4, w * 0.6, 0, Math.PI * 2)
      ctx.fill()
    }
  }
}

// 需要从model导入Poet类型
import { Poet } from '../model/Poet'
