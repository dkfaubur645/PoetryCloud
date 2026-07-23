import { CosmicCoordinator, HitTestEntity, HitTestResult } from '../../common/utils/CosmicCoordinator'

/**
 * 宇宙触控处理器
 * 处理平移/缩放/点击手势，作为透明覆盖层放在 CosmicCanvas 上方
 */
@Component
export struct CosmicTouchHandler {
  @ObjectLink coordinator: CosmicCoordinator
  @ObjectLink viewModel: CosmosViewModelInterface
  onEntityTap?: (result: HitTestResult) => void
  onCameraChange?: () => void

  build() {
    Stack() {
      // 透明手势捕获层
    }
    .width('100%')
    .height('100%')
    .hitTestBehavior(HitTestMode.Default)
    // 单指拖拽 → 平移
    .gesture(
      PanGesture({ fingers: 1, direction: PanDirection.All })
        .onActionUpdate((event: GestureEvent) => {
          this.coordinator.pan(event.offsetX, event.offsetY)
          if (this.onCameraChange) {
            this.onCameraChange()
          }
        })
    )
    // 双指缩放
    .gesture(
      PinchGesture({ fingers: 2 })
        .onActionUpdate((event: GestureEvent) => {
          if (event.scale && event.scale !== 1) {
            this.coordinator.zoom(event.scale)
            if (this.onCameraChange) {
              this.onCameraChange()
            }
          }
        })
    )
    // 点击 → 命中检测
    .onClick((event: ClickEvent) => {
      const targetX = event.x as number
      const targetY = event.y as number

      if (targetX !== undefined && targetY !== undefined) {
        // 构建命中检测实体列表
        const entities = this.viewModel.getHitTestEntities()
        const result = this.coordinator.hitTest(targetX, targetY, entities)

        if (result && this.onEntityTap) {
          this.onEntityTap(result)
        }
      }
    })
  }
}

/**
 * CosmosViewModel 需要实现的接口（用于触控处理器）
 */
export interface CosmosViewModelInterface {
  getHitTestEntities(): HitTestEntity[]
}

// 将这些类型再导出，方便页面使用
export { HitTestEntity, HitTestResult }
