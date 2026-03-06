import { AppColors } from '../common/Constants'

// 蓝牙连接状态指示器组件（带呼吸灯动画）
@Component
export struct ConnectionStatus {
  @Prop isConnected: boolean = false
  @State glowOpacity: number = 0.4
  private breathingTimer: number = -1

  aboutToAppear(): void {
    this.startBreathing()
  }

  aboutToDisappear(): void {
    if (this.breathingTimer >= 0) {
      clearInterval(this.breathingTimer)
      this.breathingTimer = -1
    }
  }

  private startBreathing(): void {
    if (this.breathingTimer >= 0) {
      clearInterval(this.breathingTimer)
    }
    this.breathingTimer = setInterval(() => {
      this.getUIContext()?.animateTo({ duration: 1000, curve: Curve.EaseInOut }, () => {
        this.glowOpacity = this.glowOpacity > 0.6 ? 0.3 : 0.8
      })
    }, 1200)
  }

  build() {
    Row() {
      // 状态灯
      Stack() {
        // 外圈光晕（呼吸效果）
        if (this.isConnected) {
          Circle()
            .width(18)
            .height(18)
            .fill(AppColors.ACCENT_GREEN)
            .opacity(this.glowOpacity)
        }
        // 实心指示灯
        Circle()
          .width(10)
          .height(10)
          .fill(this.isConnected ? AppColors.ACCENT_GREEN : AppColors.ACCENT_RED)
      }
      .width(18)
      .height(18)
      .margin({ right: 6 })

      Text(this.isConnected ? '已连接' : '未连接')
        .fontSize(12)
        .fontColor(this.isConnected ? AppColors.ACCENT_GREEN : AppColors.ACCENT_RED)
    }
    .padding({ left: 12, right: 12, top: 6, bottom: 6 })
    .borderRadius(16)
    .backgroundColor(AppColors.BG_SECONDARY)
  }
}
