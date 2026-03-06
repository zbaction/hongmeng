import { AppColors, CarMode } from '../common/Constants'
import { ModeCard } from '../components/ModeCard'
import { BluetoothService } from '../services/BluetoothService'

@Component
export struct SmartModePage {
  @Consume('isConnected') isConnected: boolean
  @State currentMode: number = CarMode.MANUAL
  @State lineFollowSpeed: number = 40
  @State obstacleDistance: number = 30
  private btService: BluetoothService = BluetoothService.getInstance()

  private getModeTitle(mode: number): string {
    if (mode === CarMode.MANUAL) {
      return '手动模式'
    } else if (mode === CarMode.LINE_FOLLOW) {
      return '自动巡线'
    } else {
      return '智能避障'
    }
  }

  private getModeColor(mode: number): string {
    if (mode === CarMode.MANUAL) {
      return AppColors.ACCENT_BLUE
    } else if (mode === CarMode.LINE_FOLLOW) {
      return AppColors.ACCENT_GREEN
    } else {
      return AppColors.ACCENT_ORANGE
    }
  }

  private switchMode(mode: number): void {
    if (!this.isConnected) {
      return
    }
    this.currentMode = mode
    this.btService.sendModeSwitch(mode)
  }

  build() {
    Scroll() {
      Column() {
        // 当前模式状态
        Column() {
          Text('当前模式')
            .fontSize(12)
            .fontColor(AppColors.TEXT_SECONDARY)
            .margin({ bottom: 8 })
          Text(this.getModeTitle(this.currentMode))
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.getModeColor(this.currentMode))
          Circle()
            .width(60)
            .height(60)
            .fill('transparent')
            .stroke(this.getModeColor(this.currentMode))
            .strokeWidth(3)
            .margin({ top: 12 })
            .shadow({
              radius: 16,
              color: this.getModeColor(this.currentMode),
              offsetX: 0,
              offsetY: 0
            })
        }
        .width('100%')
        .padding(24)
        .borderRadius(16)
        .backgroundColor(AppColors.BG_SECONDARY)
        .alignItems(HorizontalAlign.Center)
        .margin({ bottom: 16 })

        // 未连接提示
        if (!this.isConnected) {
          Text('请先连接蓝牙设备以切换模式')
            .fontSize(12)
            .fontColor(AppColors.ACCENT_ORANGE)
            .width('100%')
            .textAlign(TextAlign.Center)
            .padding(8)
            .borderRadius(8)
            .backgroundColor('#1A1000')
            .margin({ bottom: 12 })
        }

        // 模式选择
        Text('模式选择')
          .fontSize(14)
          .fontColor(AppColors.TEXT_SECONDARY)
          .width('100%')
          .margin({ bottom: 8 })

        ModeCard({
          title: '手动模式',
          description: '通过摇杆和方向键手动控制小车运动',
          accentColor: AppColors.ACCENT_BLUE,
          isSelected: this.currentMode === CarMode.MANUAL,
          onSelect: () => { this.switchMode(CarMode.MANUAL) }
        })

        Row().height(10)

        ModeCard({
          title: '自动巡线',
          description: '小车沿黑线自动行驶，红外传感器实时检测',
          accentColor: AppColors.ACCENT_GREEN,
          isSelected: this.currentMode === CarMode.LINE_FOLLOW,
          onSelect: () => { this.switchMode(CarMode.LINE_FOLLOW) }
        })

        Row().height(10)

        ModeCard({
          title: '智能避障',
          description: '超声波检测障碍物并自动规避，保持安全距离',
          accentColor: AppColors.ACCENT_ORANGE,
          isSelected: this.currentMode === CarMode.OBSTACLE_AVOID,
          onSelect: () => { this.switchMode(CarMode.OBSTACLE_AVOID) }
        })

        // 参数调节区
        Column() {
          Text('参数调节')
            .fontSize(14)
            .fontColor(AppColors.TEXT_SECONDARY)
            .width('100%')
            .margin({ bottom: 16 })

          // 巡线速度（所有模式下均可预设，切换到巡线模式时生效）
          Column() {
            Row() {
              Text('巡线速度')
                .fontSize(13)
                .fontColor(AppColors.TEXT_PRIMARY)
              Blank()
              Text(`${Math.round(this.lineFollowSpeed)}%`)
                .fontSize(13)
                .fontColor(AppColors.ACCENT_GREEN)
            }
            .width('100%')

            Slider({
              value: this.lineFollowSpeed,
              min: 10,
              max: 80,
              step: 5,
              style: SliderStyle.InSet
            })
              .width('100%')
              .selectedColor(AppColors.ACCENT_GREEN)
              .trackColor(AppColors.BORDER)
              .onChange((value: number) => {
                this.lineFollowSpeed = value
                if (this.isConnected) {
                  this.btService.sendLineSpeed(value)
                }
              })
          }
          .margin({ bottom: 16 })
          .opacity(this.currentMode === CarMode.LINE_FOLLOW ? 1.0 : 0.5)

          // 避障距离阈值
          Column() {
            Row() {
              Text('避障距离阈值')
                .fontSize(13)
                .fontColor(AppColors.TEXT_PRIMARY)
              Blank()
              Text(`${Math.round(this.obstacleDistance)} cm`)
                .fontSize(13)
                .fontColor(AppColors.ACCENT_ORANGE)
            }
            .width('100%')

            Slider({
              value: this.obstacleDistance,
              min: 10,
              max: 100,
              step: 5,
              style: SliderStyle.InSet
            })
              .width('100%')
              .selectedColor(AppColors.ACCENT_ORANGE)
              .trackColor(AppColors.BORDER)
              .onChange((value: number) => {
                this.obstacleDistance = value
                if (this.isConnected) {
                  this.btService.sendObstacleDist(value)
                }
              })
          }
          .opacity(this.currentMode === CarMode.OBSTACLE_AVOID ? 1.0 : 0.5)
        }
        .width('100%')
        .padding(16)
        .borderRadius(16)
        .backgroundColor(AppColors.BG_SECONDARY)
        .margin({ top: 16 })
      }
      .padding(16)
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }
}
