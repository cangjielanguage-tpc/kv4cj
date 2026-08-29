/*
 * ═══════════════════════════════════════════════════════════════════
 * Index.ets — 测试入口页
 *
 * 单按钮入口：ArkTS API 测试。
 * 自动跑模式由脚本端 uitest 模拟点击驱动（不预埋参数、不读 Want）。
 * ═══════════════════════════════════════════════════════════════════
 */

import { router } from '@kit.ArkUI'

@Entry
@Component
struct Index {
  build() {
    Column() {
      Text('kv4cj_hybrid 测试')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 80, bottom: 48 })

      Button('ArkTS API 测试')
        .type(ButtonType.Capsule)
        .width('80%')
        .height(56)
        .fontSize(18)
        .margin({ bottom: 24 })
        .onClick(() => {
          router.pushUrl({ url: 'pages/ArktsTest' })
        })

      Blank()
      Text('点击按钮进入 ArkTS 测试套件页面')
        .fontSize(12)
        .fontColor('#888888')
        .margin({ bottom: 40 })
    }
    .height('100%')
    .width('100%')
    .justifyContent(FlexAlign.Start)
    .alignItems(HorizontalAlign.Center)
  }
}
