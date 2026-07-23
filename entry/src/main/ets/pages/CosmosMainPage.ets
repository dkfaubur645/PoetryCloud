import { router } from '@kit.ArkUI'
import { CosmosViewModel, SelectedEntity } from '../viewmodel/CosmosViewModel'
import { CosmicCoordinator, HitTestResult } from '../common/utils/CosmicCoordinator'
import { CosmicCanvas } from '../components/cosmic/CosmicCanvas'
import { CosmicTouchHandler } from '../components/cosmic/CosmicTouchHandler'
import { RouteConstants } from '../common/constants/RouteConstants'

/**
 * 宇宙主页面
 * 包含 Canvas 渲染引擎、手势层、导航栏、信息面板
 */
@Entry
@Component
struct CosmosMainPage {
  /** 主视图模型 */
  @State viewModel: CosmosViewModel = new CosmosViewModel()
  /** 面板动画状态 */
  @State panelTranslateY: number = 300
  /** 面板过渡动画 */
  private panelTransition: number = 300

  aboutToAppear(): void {
    // 加载宇宙数据
    this.viewModel.loadCosmicData()
    // 初始清空面板
    this.panelTranslateY = 300
  }

  /**
   * 处理天体点击
   */
  handleEntityTap(result: HitTestResult): void {
    this.viewModel.onEntityTap(result)

    // 弹出信息面板
    if (this.viewModel.selectedEntity) {
      animateTo({
        duration: 350,
        curve: Curve.EaseOut,
        onFinish: () => {}
      }, () => {
        this.panelTranslateY = 0
      })
    }
  }

  /**
   * 关闭信息面板
   */
  dismissInfoPanel(): void {
    animateTo({
      duration: 250,
      curve: Curve.EaseIn,
      onFinish: () => {
        this.viewModel.dismissPanel()
      }
    }, () => {
      this.panelTranslateY = 300
    })
  }

  /**
   * 导航到星系详情
   */
  navigateToGalaxyDetail(): void {
    if (!this.viewModel.selectedEntity) return
    if (this.viewModel.selectedEntity.type !== 'GALAXY') return

    router.pushUrl({
      url: 'pages/GalaxyDetailPage',
      params: {
        galaxyId: this.viewModel.selectedEntity.id
      }
    })
  }

  /**
   * 导航到恒星详情
   */
  navigateToStarDetail(): void {
    if (!this.viewModel.selectedEntity) return
    const entity = this.viewModel.selectedEntity
    if (entity.type !== 'STAR') return

    const star = this.viewModel.stars.find(s => s.id === entity.id)
    router.pushUrl({
      url: 'pages/StarDetailPage',
      params: {
        starId: entity.id,
        galaxyId: star ? star.dynastyId : 0
      }
    })
  }

  /**
   * 导航到行星详情（诗词页面）
   */
  navigateToPlanetDetail(): void {
    if (!this.viewModel.selectedEntity) return
    const entity = this.viewModel.selectedEntity
    if (entity.type !== 'PLANET') return

    const planet = this.viewModel.planets.find(p => p.id === entity.id)
    router.pushUrl({
      url: 'pages/PlanetDetailPage',
      params: {
        planetId: entity.id,
        starId: planet ? planet.poetId : 0
      }
    })
  }

  /**
   * 导航到创作页面
   */
  navigateToCreation(): void {
    router.pushUrl({
      url: 'pages/PoemCreationPage'
    })
  }

  /**
   * 导航到用户星系
   */
  navigateToUserGalaxy(): void {
    router.pushUrl({
      url: 'pages/UserGalaxyPage'
    })
  }

  /**
   * 导航到排行榜
   */
  navigateToRanking(): void {
    router.pushUrl({
      url: 'pages/CategoryRankingPage'
    })
  }

  /**
   * 获取进入按钮文案
   */
  getActionButtonText(): string {
    if (!this.viewModel.selectedEntity) return ''
    switch (this.viewModel.selectedEntity.type) {
      case 'GALAXY': return '进入星系'
      case 'STAR': return '进入恒星系'
      case 'PLANET': return '品读诗词'
      default: return ''
    }
  }

  build() {
    Stack() {
      // ====== 第0层：宇宙画布（全屏） ======
      CosmicCanvas({
        coordinator: this.viewModel.coordinator,
        viewModel: this.viewModel,
        showStars: true,
        showPlanets: true
      })
        .width('100%')
        .height('100%')

      // ====== 第1层：手势捕获层 ======
      CosmicTouchHandler({
        coordinator: this.viewModel.coordinator,
        viewModel: this.viewModel,
        onEntityTap: (result: HitTestResult) => {
          this.handleEntityTap(result)
        }
      })

      // ====== 第2层：顶部导航栏 ======
      Column() {
        Row() {
          // 我的星系按钮
          Button() {
            Column({ space: 4 }) {
              Image($r('app.media.app_icon'))
                .width(22)
                .height(22)
                .objectFit(ImageFit.Contain)
              Text('我的星系')
                .fontSize(10)
                .fontColor('#CCCCDD')
            }
          }
          .width(60)
          .height(60)
          .backgroundColor('rgba(15, 15, 40, 0.6)')
          .borderRadius(12)
          .onClick(() => this.navigateToUserGalaxy())

          Blank()

          // 标题
          Text('诗 云')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#E8E8F0')
            .letterSpacing(4)

          Blank()

          // 排行榜按钮
          Button() {
            Column({ space: 4 }) {
              Text('🏆')
                .fontSize(20)
              Text('排行榜')
                .fontSize(10)
                .fontColor('#CCCCDD')
            }
          }
          .width(60)
          .height(60)
          .backgroundColor('rgba(15, 15, 40, 0.6)')
          .borderRadius(12)
          .onClick(() => this.navigateToRanking())
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 8 })

        Blank()

        // 创作按钮（悬浮在右下）
        Row() {
          Blank()
          Button() {
            Column({ space: 2 }) {
              Text('✏️')
                .fontSize(22)
              Text('创作')
                .fontSize(12)
                .fontColor('#E8E8F0')
            }
          }
          .width(64)
          .height(64)
          .backgroundColor('rgba(68, 102, 204, 0.5)')
          .border({ width: 1, color: 'rgba(136, 170, 255, 0.5)', style: BorderStyle.Solid })
          .borderRadius(32)
          .shadow({ radius: 15, color: '#4466CC88', offsetX: 0, offsetY: 0 })
          .onClick(() => this.navigateToCreation())
          .margin({ right: 16, bottom: 16 })
        }
      }
      .width('100%')
      .height('100%')
      .hitTestBehavior(HitTestMode.None)  // 穿透到下层手势

      // ====== 第3层：信息面板（底部弹出） ======
      if (this.viewModel.showInfoPanel && this.viewModel.selectedEntity) {
        Column() {
          Blank()
          this.EntityInfoPanel(this.viewModel.selectedEntity)
        }
        .width('100%')
        .height('100%')
        .translate({ y: this.panelTranslateY })
        .transition(
          TransitionEffect.translate({ y: 300 }).animation({
            duration: 350,
            curve: Curve.EaseOut
          })
        )
        .hitTestBehavior(HitTestMode.Transparent)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#050518')
  }

  /**
   * 天体信息面板
   */
  @Builder
  EntityInfoPanel(entity: SelectedEntity) {
    Column({ space: 12 }) {
      // 拖拽指示条
      Row() {
        Row()
          .width(40)
          .height(4)
          .borderRadius(2)
          .backgroundColor('#555577')
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ top: 8 })

      // 标题
      Text(entity.name)
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#E8E8F0')

      // 副标题
      Text(entity.subtitle)
        .fontSize(14)
        .fontColor('#8888AA')

      // 分割线
      Divider()
        .color('#333355')
        .width('80%')

      // 详情
      Text(entity.description)
        .fontSize(14)
        .fontColor('#AAAACC')
        .maxLines(3)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('90%')
        .textAlign(TextAlign.Center)

      // 统计行
      Row({ space: 32 }) {
        Text(entity.detail1)
          .fontSize(14)
          .fontColor('#CCCCEE')
        Text(entity.detail2)
          .fontSize(14)
          .fontColor('#CCCCEE')
      }

      // 操作按钮
      Button(this.getActionButtonText())
        .fontSize(16)
        .fontColor('#FFFFFF')
        .backgroundColor('rgba(68, 102, 204, 0.5)')
        .border({ width: 1, color: 'rgba(136, 170, 255, 0.6)', style: BorderStyle.Solid })
        .borderRadius(20)
        .padding({ left: 32, right: 32, top: 10, bottom: 10 })
        .onClick(() => {
          this.dismissInfoPanel()
          switch (entity.type) {
            case 'GALAXY':
              this.navigateToGalaxyDetail()
              break
            case 'STAR':
              this.navigateToStarDetail()
              break
            case 'PLANET':
              this.navigateToPlanetDetail()
              break
          }
        })
    }
    .width('100%')
    .padding({ left: 24, right: 24, bottom: 32 })
    .backgroundColor('rgba(15, 15, 40, 0.95)')
    .borderRadius({ topLeft: 20, topRight: 20 })
    .backdropBlur(10)
    .hitTestBehavior(HitTestMode.Default)
    .onClick(() => {
      // 防止穿透点击
    })
  }
}
