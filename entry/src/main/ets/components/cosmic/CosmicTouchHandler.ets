import { CosmicCoordinator, HitTestEntity, HitTestResult } from '../../common/utils/CosmicCoordinator'

/**
 * 宇宙触控处理器
 * 使用并行手势组：PanGesture(拖拽平移) + TapGesture(点击天体) + PinchGesture(双指缩放)
 */
@Component
export struct CosmicTouchHandler {
  @ObjectLink coordinator: CosmicCoordinator
  @ObjectLink viewModel: CosmosViewModelInterface
  onEntityTap?: (result: HitTestResult) => void
  onCameraChange?: () => void

  build() {
    Column()
      .width('100%')
      .height('100%')
      .backgroundColor('rgba(0,0,0,0)')
      .hitTestBehavior(HitTestMode.Default)
      .gesture(
        GestureGroup(GestureMode.Parallel,
          // 单指拖拽 → 平移
          PanGesture({ fingers: 1, direction: PanDirection.All })
            .onActionUpdate((event: GestureEvent) => {
              if (event.offsetX || event.offsetY) {
                this.coordinator.pan(event.offsetX, event.offsetY)
                if (this.onCameraChange) {
                  this.onCameraChange()
                }
              }
            }),
          // 双指缩放
          PinchGesture({ fingers: 2 })
            .onActionUpdate((event: GestureEvent) => {
              if (event.scale && Math.abs(event.scale - 1) > 0.005) {
                this.coordinator.zoom(event.scale)
                if (this.onCameraChange) {
                  this.onCameraChange()
                }
              }
            }),
          // 点击 → 命中检测
          TapGesture({ count: 1 })
            .onAction((event: GestureEvent) => {
              const targetX = event.fingerList[0].localX as number
              const targetY = event.fingerList[0].localY as number
              const entities = this.viewModel.getHitTestEntities()
              const result = this.coordinator.hitTest(targetX, targetY, entities)
              if (result && this.onEntityTap) {
                this.onEntityTap(result)
              }
            })
        )
      )
  }
}

export interface CosmosViewModelInterface {
  getHitTestEntities(): HitTestEntity[]
}

export { HitTestEntity, HitTestResult }
