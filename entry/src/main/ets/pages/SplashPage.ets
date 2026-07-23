import { router } from '@kit.ArkUI'
import { common } from '@kit.AbilityKit'
import { DatabaseManager } from '../common/database/DatabaseManager'
import { DataImporter } from '../common/database/DataImporter'

/**
 * 启动页
 * 展示宇宙展开动画，同时完成首次数据导入
 */
@Entry
@Component
struct SplashPage {
  @State loadingProgress: number = 0
  @State loadingText: string = '正在展开宇宙画卷...'
  @State showTagline: boolean = false
  @State particles: StarParticle[] = []
  @State readyToEnter: boolean = false
  private dbManager: DatabaseManager = DatabaseManager.getInstance()
  private animationTimer: number = -1
  private context: common.UIAbilityContext = AppStorage.get<common.UIAbilityContext>('abilityContext')!

  aboutToAppear(): void {
    this.initParticles()
    this.startParticleAnimation()
    this.showTagline = true

    // 初始化数据库并检查是否需要导入数据
    this.initializeData()
  }

  aboutToDisappear(): void {
    if (this.animationTimer !== -1) {
      clearInterval(this.animationTimer)
      this.animationTimer = -1
    }
  }

  /**
   * 初始化背景粒子
   */
  initParticles(): void {
    const count = 80
    this.particles = []
    for (let i = 0; i < count; i++) {
      this.particles.push({
        x: Math.random() * 100,
        y: Math.random() * 100,
        size: Math.random() * 2 + 1,
        opacity: Math.random() * 0.5 + 0.2,
        speed: Math.random() * 0.02 + 0.005,
        phase: Math.random() * Math.PI * 2
      })
    }
  }

  /**
   * 启动粒子呼吸动画
   */
  startParticleAnimation(): void {
    this.animationTimer = setInterval(() => {
      // 粒子的呼吸效果通过改变opacity实现
      // 这里简化：更新粒子相位
      for (let particle of this.particles) {
        particle.phase += particle.speed
      }
    }, 50)
  }

  /**
   * 初始化数据
   */
  async initializeData(): Promise<void> {
    try {
      this.loadingProgress = 10
      this.loadingText = '正在连接星辰数据库...'

      const store = await this.dbManager.initialize(this.context)
      this.loadingProgress = 30

      const isEmpty = await this.dbManager.isDatabaseEmpty()
      if (isEmpty) {
        this.loadingText = '正在编织诗词星河...'
        this.loadingProgress = 40

        const importer = new DataImporter(this.context, store)
        const totalPoems = await importer.importAll()

        this.loadingProgress = 90
        this.loadingText = `已点亮 ${totalPoems} 颗星辰`
      } else {
        this.loadingProgress = 80
        this.loadingText = '星辰大海，为你而来'
      }

      this.loadingProgress = 100
      await this.sleep(800)
      this.readyToEnter = true

      // 自动跳转到宇宙主页
      await this.sleep(600)
      this.enterCosmos()

    } catch (e) {
      console.error(`[SplashPage] Data initialization failed: ${JSON.stringify(e)}`)
      this.loadingText = '星河展开中，请稍后重试...'
      // 3秒后重试
      await this.sleep(3000)
      this.initializeData()
    }
  }

  /**
   * 进入宇宙主界面
   */
  enterCosmos(): void {
    router.replaceUrl({
      url: 'pages/CosmosMainPage'
    })
  }

  sleep(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms))
  }

  build() {
    Stack() {
      // 深层太空背景
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#050518')

      // 星云粒子背景
      Stack() {
        ForEach(this.particles, (particle: StarParticle, index: number) => {
          Circle({ width: particle.size, height: particle.size })
            .fill('#FFFFFF')
            .opacity(particle.opacity * (0.5 + 0.5 * Math.sin(particle.phase)))
            .position({
              x: `${particle.x}%`,
              y: `${particle.y}%`
            })
        })
      }
      .width('100%')
      .height('100%')

      // 中心星系光晕
      Circle({ width: 120, height: 120 })
        .fill('rgba(136, 68, 170, 0.15)')
        .blur(20)
        .animation({
          duration: 3000,
          curve: Curve.EaseInOut,
          iterations: -1,
          playMode: PlayMode.Alternate
        })

      Circle({ width: 80, height: 80 })
        .fill('rgba(68, 102, 204, 0.2)')
        .blur(15)
        .animation({
          duration: 4000,
          curve: Curve.EaseInOut,
          iterations: -1,
          playMode: PlayMode.Alternate
        })

      // 中心亮点
      Circle({ width: 8, height: 8 })
        .fill('#FFFFFF')
        .shadow({ radius: 20, color: '#FFD700', offsetX: 0, offsetY: 0 })

      // 内容区域
      Column({ space: 24 }) {
        // 应用标题
        if (this.showTagline) {
          Column({ space: 8 }) {
            Text('诗 云')
              .fontSize(48)
              .fontWeight(FontWeight.Bold)
              .fontColor('#E8E8F0')
              .letterSpacing(12)
              .opacity(this.showTagline ? 1 : 0)
              .animation({ duration: 1200, curve: Curve.EaseOut })

            Text('Poetry Cloud')
              .fontSize(16)
              .fontColor('#8888AA')
              .letterSpacing(6)
              .opacity(this.showTagline ? 1 : 0)
              .animation({ duration: 1200, curve: Curve.EaseOut, delay: 400 })
          }
          .alignItems(HorizontalAlign.Center)
        }

        // 加载进度
        Column({ space: 12 }) {
          Text(this.loadingText)
            .fontSize(14)
            .fontColor('#8888AA')

          // 进度条
          Row() {
            Row()
              .width(`${this.loadingProgress}%`)
              .height('100%')
              .backgroundColor('#4466CC')
              .borderRadius(2)
              .animation({ duration: 400, curve: Curve.EaseOut })
          }
          .width(200)
          .height(3)
          .backgroundColor('#222244')
          .borderRadius(2)
        }
        .alignItems(HorizontalAlign.Center)

        // 进入按钮（数据准备好后显示）
        if (this.readyToEnter) {
          Button('进入宇宙')
            .fontSize(16)
            .fontColor('#E8E8F0')
            .backgroundColor('rgba(68, 102, 204, 0.3)')
            .border({ width: 1, color: 'rgba(136, 170, 255, 0.5)', style: BorderStyle.Solid })
            .borderRadius(24)
            .padding({ left: 32, right: 32, top: 12, bottom: 12 })
            .opacity(this.readyToEnter ? 1 : 0)
            .animation({ duration: 600, curve: Curve.EaseOut })
            .onClick(() => {
              this.enterCosmos()
            })
        }
      }
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)

      // 底部提示
      Text('灵感源自刘慈欣《诗云》')
        .fontSize(11)
        .fontColor('#555577')
        .position({ x: '50%', y: '92%' })
        .translate({ x: '-50%', y: 0 })
    }
    .width('100%')
    .height('100%')
  }
}

interface StarParticle {
  x: number
  y: number
  size: number
  opacity: number
  speed: number
  phase: number
}
