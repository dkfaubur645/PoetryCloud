import { router } from '@kit.ArkUI'
import { RankingViewModel } from '../viewmodel/RankingViewModel'
import { RankedPoem } from '../service/RankingEngine'

/**
 * 排行榜星云页
 * 以热度星云的形式展示排行榜
 */
@Entry
@Component
struct CategoryRankingPage {
  @State viewModel: RankingViewModel = new RankingViewModel()
  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)
  @State canvasWidth: number = 360
  @State canvasHeight: number = 220

  aboutToAppear(): void {
    this.viewModel.loadRankings()
  }

  build() {
    Stack() {
      // 背景星云画布
      Column() {
        Canvas(this.ctx)
          .width('100%')
          .height(220)
          .onReady(() => this.renderNebulaBackground())
          .onAreaChange((_old: Area, newArea: Area) => {
            this.canvasWidth = newArea.width as number
            this.canvasHeight = newArea.height as number
            this.renderNebulaBackground()
          })
      }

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

          Text('璀璨星云 · 排行榜')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#E8E8F0')

          Blank()
          Row().width(60)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12 })
        .backgroundColor('rgba(5, 5, 24, 0.8)')

        // 过滤器
        Row({ space: 8 }) {
          ForEach(['全部', '唐代', '宋代', '用户'], (label: string, index: number) => {
            Text(label)
              .fontSize(13)
              .fontColor(this.viewModel.selectedFilter === this.getFilterKey(index) ? '#FFFFFF' : '#AAAACC')
              .backgroundColor(
                this.viewModel.selectedFilter === this.getFilterKey(index) ?
                  'rgba(68, 102, 204, 0.4)' :
                  'rgba(30, 30, 55, 0.5)'
              )
              .borderRadius(12)
              .padding({ left: 12, right: 12, top: 5, bottom: 5 })
              .onClick(() => {
                this.viewModel.selectedFilter = this.getFilterKey(index)
                this.viewModel.loadRankings()
              })
          })
        }
        .padding({ top: 10, bottom: 4 })

        // 排行榜列表
        Scroll() {
          Column({ space: 8 }) {
            ForEach(this.viewModel.rankedPoems, (ranked: RankedPoem, index: number) => {
              this.RankingItem(ranked, index)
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
          .width(40).height(40).color('#4466CC')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#050518')
  }

  @Builder
  RankingItem(ranked: RankedPoem, index: number) {
    Row({ space: 12 }) {
      // 排名
      Text(`${ranked.rank}`)
        .fontSize(index < 3 ? 20 : 15)
        .fontWeight(index < 3 ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.getRankColor(index))
        .width(36)
        .textAlign(TextAlign.Center)

      // 内容
      Column({ space: 2 }) {
        Text(ranked.poem.title)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#E8E8F0')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(ranked.poem.getFirstLine())
          .fontSize(12)
          .fontColor('#8888AA')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        if (ranked.poem.poetName) {
          Text(ranked.poem.poetName)
            .fontSize(11)
            .fontColor('#777799')
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 点赞和分数
      Column({ space: 2 }) {
        Text(`❤️ ${ranked.poem.likeCount}`)
          .fontSize(14)
          .fontColor('#FF4477')
        Text(`⭐ ${ranked.score.toFixed(0)}`)
          .fontSize(11)
          .fontColor('#8888AA')
      }
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .padding(10)
    .backgroundColor(this.getRankBgColor(index))
    .borderRadius(8)
    .onClick(() => {
      router.pushUrl({
        url: 'pages/PlanetDetailPage',
        params: { planetId: ranked.poem.id, starId: ranked.poem.poetId }
      })
    })
  }

  getRankColor(index: number): string {
    if (index === 0) return '#FFD700'
    if (index === 1) return '#C0C0C0'
    if (index === 2) return '#CD7F32'
    return '#8888AA'
  }

  getRankBgColor(index: number): string {
    if (index === 0) return 'rgba(255, 215, 0, 0.1)'
    if (index === 1) return 'rgba(192, 192, 192, 0.07)'
    if (index === 2) return 'rgba(205, 127, 50, 0.07)'
    return 'rgba(20, 20, 45, 0.4)'
  }

  getFilterKey(index: number): string {
    const keys = ['all', 'tang', 'song', 'user']
    return keys[index] || 'all'
  }

  renderNebulaBackground(): void {
    const ctx = this.ctx
    const w = this.canvasWidth
    const h = this.canvasHeight
    ctx.clearRect(0, 0, w, h)

    ctx.fillStyle = '#050518'
    ctx.fillRect(0, 0, w, h)

    // 热门星云效果
    const nebulaColors = ['#8844AA', '#4466CC', '#CC6699', '#44AAAA']
    for (let i = 0; i < nebulaColors.length; i++) {
      const nx = w * (0.2 + i * 0.2)
      const ny = h * (0.3 + (i % 2) * 0.3)
      const gradient = ctx.createRadialGradient(nx, ny, 0, nx, ny, 80)
      gradient.addColorStop(0, nebulaColors[i] + '30')
      gradient.addColorStop(1, 'transparent')

      ctx.beginPath()
      ctx.fillStyle = gradient
      ctx.arc(nx, ny, 80, 0, Math.PI * 2)
      ctx.fill()
    }

    // 背景星
    for (let i = 0; i < 60; i++) {
      ctx.fillStyle = `rgba(255, 255, 255, ${0.3 + Math.random() * 0.5})`
      ctx.fillRect(Math.random() * w, Math.random() * h, 1, 1)
    }
  }
}
