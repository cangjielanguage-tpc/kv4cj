import { runArktsTests, getTsStats } from './MMKV.test.ets'
import type { CaseResult } from './MMKV.test.ets'
import { router } from '@kit.ArkUI'
import { hilog } from '@kit.PerformanceAnalysisKit'

const DOMAIN = 0x0000
const TAG = 'MMKV_TEST'

const ESTIMATED_TOTAL: number = 75

interface CaseRow {
  name: string
  pass: boolean
  reason: string
}

@Entry
@Component
struct ArktsTest {
  @State isRunning: boolean = false
  @State doneCount: number = 0
  @State passCount: number = 0
  @State failCount: number = 0
  @State rows: CaseRow[] = []
  @State failedNames: string[] = []
  @State finished: boolean = false
  @State errorMsg: string = ''

  aboutToAppear(): void {}

  build() {
    Column() {
      Row() {
        Text('‹ 返回')
          .fontSize(18)
          .fontColor('#007DFF')
          .onClick(() => router.back())
        Blank()
        Text('ArkTS API 测试')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
        Blank()
        Blank()
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })

      Row() {
        Button(this.isRunning ? '运行中…' : '开始测试')
          .enabled(!this.isRunning)
          .onClick(() => this.startTests())
          .type(ButtonType.Capsule)
          .width(160)
          .height(44)
        Blank()
        Text(`进度: ${this.doneCount} / ${ESTIMATED_TOTAL}`)
          .fontSize(14)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })

      Progress({ value: this.doneCount, total: ESTIMATED_TOTAL, type: ProgressType.Linear })
        .width('90%')
        .height(8)
        .color(this.failCount > 0 ? '#FF6B6B' : '#007DFF')
        .backgroundColor('#E0E0E0')

      if (this.errorMsg) {
        Text(this.errorMsg)
          .fontSize(13)
          .fontColor('#D32F2F')
          .padding(8)
      }

      Row() {
        Text(`PASS: ${this.passCount}`).fontColor('#2E7D32').fontWeight(FontWeight.Bold).fontSize(15)
        Text(`  FAIL: ${this.failCount}`).fontColor('#C62828').fontWeight(FontWeight.Bold).fontSize(15)
        Blank()
        if (this.finished) {
          Text(this.failCount === 0 ? '✓ 全部通过' : '✗ 存在失败')
            .fontColor(this.failCount === 0 ? '#2E7D32' : '#C62828')
            .fontWeight(FontWeight.Bold)
        }
      }
      .width('90%')
      .padding({ top: 8, bottom: 8 })

      List() {
        ForEach(this.rows, (row: CaseRow, idx: number) => {
          ListItem() {
            Row() {
              Text(row.pass ? '✓' : '✗')
                .fontColor(row.pass ? '#2E7D32' : '#C62828')
                .fontWeight(FontWeight.Bold)
                .fontSize(16)
                .width(24)
              Text(row.name)
                .fontSize(14)
                .layoutWeight(1)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
              if (!row.pass) {
                Text(row.reason)
                  .fontSize(12)
                  .fontColor('#C62828')
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .width('40%')
              }
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 4, bottom: 4 })
          }
        }, (row: CaseRow, idx: number) => `${row.name}_${idx}`)
      }
      .layoutWeight(1)
      .width('100%')
      .divider({ strokeWidth: 0.5, color: '#EEEEEE' })

      if (this.failedNames.length > 0) {
        Text('失败用例: ' + this.failedNames.join(', '))
          .fontSize(12)
          .fontColor('#C62828')
          .padding(8)
          .width('90%')
      }

      if (this.finished) {
        Text('套件末尾会真调 MMKV.onExit() 释放 C 层，跑完进程即不可再用 MMKV（需重启进程恢复）。同进程内不要再次点击「开始测试」。')
          .fontSize(11)
          .fontColor('#F57C00')
          .padding(8)
          .width('90%')
      }
    }
    .height('100%')
    .width('100%')
  }

  private startTests(): void {
    this.isRunning = true
    this.doneCount = 0
    this.passCount = 0
    this.failCount = 0
    this.rows = []
    this.failedNames = []
    this.finished = false
    this.errorMsg = ''

    hilog.info(DOMAIN, TAG, '[TS][PAGE] 开始执行 ArkTS 测试套件')
    try {
      runArktsTests((r: CaseResult) => {
        if (r.pass) { this.passCount++ } else { this.failCount++ }
        this.doneCount++
        this.rows = [...this.rows, { name: r.name, pass: r.pass, reason: r.reason }]
        if (!r.pass) { this.failedNames = [...this.failedNames, r.name] }
      })
    } catch (e) {
      this.errorMsg = `执行异常: ${(e as Error).message || e}`
      hilog.error(DOMAIN, TAG, `[TS][PAGE] 异常: ${(e as Error).message}`)
    }

    hilog.info(DOMAIN, TAG, `[TS][PAGE] ArkTS 套件完成 stats=${getTsStats()}`)
    this.isRunning = false
    this.finished = true
  }
}
