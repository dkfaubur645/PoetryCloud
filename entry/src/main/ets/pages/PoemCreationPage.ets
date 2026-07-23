import { router } from '@kit.ArkUI'
import { PoemCreationViewModel } from '../viewmodel/PoemCreationViewModel'

/**
 * 诗词创作页
 * 用户输入诗词，将其化为一颗星辰
 */
@Entry
@Component
struct PoemCreationPage {
  @State viewModel: PoemCreationViewModel = new PoemCreationViewModel()
  @State showSuccessDialog: boolean = false
  @State successMessage: string = ''
  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)
  @State canvasWidth: number = 360
  @State canvasHeight: number = 200

  build() {
    Stack() {
      // 宇宙背景
      Column() {
        Canvas(this.ctx)
          .width('100%')
          .height(200)
          .onReady(() => this.renderCreationBackground())
          .onAreaChange((_old: Area, newArea: Area) => {
            this.canvasWidth = newArea.width as number
            this.canvasHeight = newArea.height as number
            this.renderCreationBackground()
          })
      }
      .width('100%')

      // 表单内容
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

          Text('创作诗篇')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#E8E8F0')

          Blank()
          Row().width(60)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12 })
        .backgroundColor('rgba(5, 5, 24, 0.8)')

        Scroll() {
          Column({ space: 16 }) {
            // 诗名输入
            Column({ space: 4 }) {
              Text('诗名')
                .fontSize(13)
                .fontColor('#8888AA')
                .alignSelf(ItemAlign.Start)
                .padding({ left: 4 })

              TextInput({ placeholder: '以星辰之名...', text: this.viewModel.title })
                .fontSize(18)
                .fontColor('#E8E8F0')
                .backgroundColor('rgba(30, 30, 55, 0.6)')
                .borderRadius(10)
                .height(48)
                .padding({ left: 14, right: 14 })
                .onChange((value: string) => {
                  this.viewModel.title = value
                })
            }
            .width('100%')

            // 体裁选择
            Row({ space: 12 }) {
              Text('体裁')
                .fontSize(13)
                .fontColor('#8888AA')

              Scroll() {
                Row({ space: 6 }) {
                  ForEach(this.viewModel.tagOptions, (tag: string) => {
                    Text(tag)
                      .fontSize(12)
                      .fontColor(this.viewModel.selectedTag === tag ? '#FFFFFF' : '#AAAACC')
                      .backgroundColor(
                        this.viewModel.selectedTag === tag ?
                          'rgba(68, 102, 204, 0.4)' :
                          'rgba(30, 30, 55, 0.5)'
                      )
                      .borderRadius(12)
                      .padding({ left: 10, right: 10, top: 4, bottom: 4 })
                      .onClick(() => {
                        this.viewModel.selectedTag = tag
                      })
                  })
                }
              }
              .scrollable(ScrollDirection.Horizontal)
              .scrollBar(BarState.Off)
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)

            // 署名输入
            Row({ space: 12 }) {
              Text('署名')
                .fontSize(13)
                .fontColor('#8888AA')

              TextInput({ placeholder: '你的名字...', text: this.viewModel.authorName })
                .fontSize(14)
                .fontColor('#E8E8F0')
                .backgroundColor('rgba(30, 30, 55, 0.6)')
                .borderRadius(8)
                .height(40)
                .padding({ left: 12, right: 12 })
                .layoutWeight(1)
                .onChange((value: string) => {
                  this.viewModel.authorName = value
                })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)

            // 诗词正文
            Column({ space: 4 }) {
              Text('诗词正文')
                .fontSize(13)
                .fontColor('#8888AA')
                .alignSelf(ItemAlign.Start)
                .padding({ left: 4 })

              TextArea({ placeholder: '在此挥毫泼墨...\n写下的诗句将化为星辰', text: this.viewModel.content })
                .fontSize(18)
                .fontColor('#E8E8F0')
                .fontFamily('serif')
                .backgroundColor('rgba(30, 30, 55, 0.6)')
                .borderRadius(10)
                .height(200)
                .padding(14)
                .onChange((value: string) => {
                  this.viewModel.content = value
                })
            }
            .width('100%')

            // 行星类型预览
            if (this.viewModel.content.length > 0) {
              Row({ space: 8 }) {
                Text('🪐')
                  .fontSize(16)
                Text('将化为：')
                  .fontSize(13)
                  .fontColor('#8888AA')
                Text(this.getPlanetTypePreview())
                  .fontSize(13)
                  .fontColor('#CCCCEE')
              }
              .padding(10)
              .backgroundColor('rgba(20, 20, 45, 0.4)')
              .borderRadius(8)
            }

            // 发布按钮
            Button() {
              if (this.viewModel.isPublishing) {
                LoadingProgress()
                  .width(20)
                  .height(20)
                  .color('#FFFFFF')
              } else {
                Text('✨ 发布到星空')
                  .fontSize(18)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#FFFFFF')
              }
            }
            .width('80%')
            .height(50)
            .backgroundColor(
              this.viewModel.isPublishing ?
                'rgba(68, 102, 204, 0.3)' :
                'rgba(68, 102, 204, 0.5)'
            )
            .border({ width: 1, color: 'rgba(136, 170, 255, 0.5)', style: BorderStyle.Solid })
            .borderRadius(24)
            .margin({ top: 12 })
            .enabled(!this.viewModel.isPublishing)
            .onClick(async () => {
              const result = await this.viewModel.publishPoem()
              if (result.success) {
                this.successMessage = result.message
                this.showSuccessDialog = true
              } else {
                // 显示错误提示
                AlertDialog.show({
                  title: '提示',
                  message: result.message,
                  confirm: { value: '好的', action: () => {} }
                })
              }
            })

            // 底部留白
            Row().height(30)
          }
          .padding({ left: 20, right: 20, top: 16 })
          .width('100%')
        }
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')

      // 成功弹窗
      if (this.showSuccessDialog) {
        Column() {
          Column({ space: 20 }) {
            Text('🪐')
              .fontSize(48)

            Text('发布成功！')
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor('#E8E8F0')

            Text(this.successMessage)
              .fontSize(15)
              .fontColor('#AAAACC')

            Row({ space: 12 }) {
              Button('继续创作')
                .fontSize(14)
                .fontColor('#AAAACC')
                .backgroundColor('rgba(40, 40, 70, 0.6)')
                .borderRadius(16)
                .padding({ left: 20, right: 20 })
                .onClick(() => {
                  this.showSuccessDialog = false
                  this.viewModel.resetForm()
                })

              Button('返回宇宙')
                .fontSize(14)
                .fontColor('#FFFFFF')
                .backgroundColor('rgba(68, 102, 204, 0.5)')
                .borderRadius(16)
                .padding({ left: 20, right: 20 })
                .onClick(() => {
                  this.showSuccessDialog = false
                  router.back()
                })
            }
          }
          .padding(32)
          .borderRadius(16)
          .backgroundColor('rgba(20, 20, 45, 0.95)')
          .backdropBlur(10)
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .backgroundColor('rgba(5, 5, 24, 0.8)')
        .onClick(() => {})
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#050518')
  }

  getPlanetTypePreview(): string {
    const len = this.viewModel.content.length
    if (len === 0) return '...'
    if (len > 100) return '气态巨星（宏大之作）'
    if (this.viewModel.content.includes('月') || this.viewModel.content.includes('雪')) return '冰世界（清丽脱俗）'
    if (this.viewModel.content.includes('火') || this.viewModel.content.includes('怒')) return '熔岩世界（激情澎湃）'
    if (this.viewModel.content.includes('水') || this.viewModel.content.includes('海')) return '海洋世界（流畅抒情）'
    return '独特星辰（独属于你）'
  }

  renderCreationBackground(): void {
    const ctx = this.ctx
    const w = this.canvasWidth
    const h = this.canvasHeight
    ctx.clearRect(0, 0, w, h)

    // 渐变背景
    const bgGrad = ctx.createLinearGradient(0, 0, 0, h)
    bgGrad.addColorStop(0, '#0A0A28')
    bgGrad.addColorStop(0.5, '#0D0D35')
    bgGrad.addColorStop(1, '#050518')
    ctx.fillStyle = bgGrad
    ctx.fillRect(0, 0, w, h)

    // 中央光晕 — 暗示创作的意义
    const centerGlow = ctx.createRadialGradient(w / 2, h / 2, 0, w / 2, h / 2, w * 0.4)
    centerGlow.addColorStop(0, '#FF9BBC10')
    centerGlow.addColorStop(0.5, '#FF6B9D08')
    centerGlow.addColorStop(1, 'transparent')
    ctx.beginPath()
    ctx.fillStyle = centerGlow
    ctx.arc(w / 2, h / 2, w * 0.4, 0, Math.PI * 2)
    ctx.fill()

    // 浮动星点
    for (let i = 0; i < 60; i++) {
      const sx = (i * 5731 + 199) % w
      const sy = (i * 4217 + 337) % h
      ctx.fillStyle = `rgba(255, 255, 255, ${0.2 + (i % 5) * 0.15})`
      ctx.fillRect(sx, sy, 1, 1)
    }
  }
}
