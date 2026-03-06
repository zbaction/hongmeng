import { AppColors } from '../common/Constants'

// 传感器数据卡片组件
@Component
export struct SensorCard {
  title: string = ''
  value: string = ''
  unit: string = ''
  valueColor: string = AppColors.ACCENT_BLUE
  showProgress: boolean = false
  @Prop progressValue: number = 0
  progressMax: number = 100

  build() {
    Column() {
      Text(this.title)
        .fontSize(12)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ bottom: 8 })

      Row() {
        Text(this.value)
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.valueColor)
        Text(this.unit)
          .fontSize(14)
          .fontColor(AppColors.TEXT_SECONDARY)
          .margin({ left: 4, bottom: 4 })
      }
      .alignItems(VerticalAlign.Bottom)

      if (this.showProgress) {
        Progress({ value: this.progressValue, total: this.progressMax, type: ProgressType.Linear })
          .width('100%')
          .color(this.valueColor)
          .backgroundColor(AppColors.BORDER)
          .style({ strokeWidth: 8 })
          .margin({ top: 10 })
      }
    }
    .width('100%')
    .padding(16)
    .borderRadius(12)
    .backgroundColor(AppColors.BG_SECONDARY)
  }
}
