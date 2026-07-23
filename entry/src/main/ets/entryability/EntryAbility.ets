import { UIAbility, Want, AbilityConstant } from '@kit.AbilityKit'
import { hilog } from '@kit.PerformanceAnalysisKit'
import { window } from '@kit.ArkUI'

const TAG = 'EntryAbility'
const DOMAIN = 0x0001

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, TAG, 'PoetryCloud EntryAbility onCreate')
    // 设置全局上下文，供数据库初始化使用
    AppStorage.setOrCreate<UIAbilityContext>('abilityContext', this.context)
  }

  onDestroy(): void {
    hilog.info(DOMAIN, TAG, 'PoetryCloud EntryAbility onDestroy')
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, TAG, 'PoetryCloud EntryAbility onWindowStageCreate')

    windowStage.loadContent('pages/SplashPage', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG, `Failed to load content: ${JSON.stringify(err)}`)
        return
      }
      hilog.info(DOMAIN, TAG, 'SplashPage loaded successfully')
    })

    // 设置全屏沉浸式
    windowStage.getMainWindow().then((mainWindow) => {
      mainWindow.setWindowLayoutFullScreen(true)
    })
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, TAG, 'PoetryCloud EntryAbility onWindowStageDestroy')
  }

  onForeground(): void {
    hilog.info(DOMAIN, TAG, 'PoetryCloud EntryAbility onForeground')
  }

  onBackground(): void {
    hilog.info(DOMAIN, TAG, 'PoetryCloud EntryAbility onBackground')
  }
}
