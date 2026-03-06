import { AppColors } from '../common/Constants'

// 智能模式选择卡片组件
@Component
export struct ModeCard {
  title: string = ''
  description: string = ''
  accentColor: string = AppColors.ACCENT_BLUE
  @Prop isSelected: boolean = false
  onSelect: () => void = () => {}

  build() {
    Column() {
      Row() {
        // 模式标识圆点
        Circle()
          .width(12)
          .height(12)
          .fill(this.isSelected ? this.accentColor : AppColors.BORDER)
          .margin({ right: 10 })

        // 文字描述
        Column() {
          Text(this.title)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.isSelected ? this.accentColor : AppColors.TEXT_PRIMARY)
          Text(this.description)
            .fontSize(11)
            .fontColor(AppColors.TEXT_SECONDARY)
            .margin({ top: 4 })
            .maxLines(2)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        // 选中标识
        if (this.isSelected) {
          Text('运行中')
            .fontSize(10)
            .fontColor(this.accentColor)
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .borderRadius(8)
            .backgroundColor(AppColors.BG_PRIMARY)
        }
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .padding(16)
    .borderRadius(12)
    .backgroundColor(AppColors.BG_SECONDARY)
    .border({
      width: this.isSelected ? 1 : 0,
      color: this.isSelected ? this.accentColor : 'transparent',
      style: BorderStyle.Solid
    })
    .onClick(() => {
      this.onSelect()
    })
  }
}
