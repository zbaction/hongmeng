import { AppColors } from '../common/Constants'

// 速度滑块组件
@Component
export struct SpeedSlider {
  @Prop speed: number = 50
  min: number = 0
  max: number = 100
  accentColor: string = AppColors.ACCENT_GREEN
  onSpeedChange: (value: number) => void = () => {}

  build() {
    Column() {
      Text('速度')
        .fontSize(12)
        .fontColor(AppColors.TEXT_SECONDARY)

      Text(`${Math.round(this.speed)}%`)
        .fontSize(36)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.accentColor)
        .margin({ top: 4, bottom: 12 })

      Slider({
        value: this.speed,
        min: this.min,
        max: this.max,
        step: 5,
        style: SliderStyle.InSet
      })
        .width(160)
        .selectedColor(this.accentColor)
        .trackColor(AppColors.BORDER)
        .onChange((value: number) => {
          this.onSpeedChange(value)
        })

      Text('拖动调节')
        .fontSize(10)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ top: 4 })
    }
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}
