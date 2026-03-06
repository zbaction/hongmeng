import { AppColors } from '../common/Constants'
import { BluetoothService } from '../services/BluetoothService'
import { SensorData } from '../model/SensorData'

@Component
export struct SensorPage {
  @Consume('isConnected') isConnected: boolean
  @State ultrasonicDistance: number = 0
  @State infraredLeft: boolean = false
  @State infraredRight: boolean = false
  @State batteryLevel: number = 0
  @State lastUpdateTime: string = '--:--:--'
  @State isAutoRefresh: boolean = false
  private btService: BluetoothService = BluetoothService.getInstance()
  private refreshTimer: number = -1
  private watchTimer: number = -1
  private lastConnected: boolean = false

  aboutToAppear(): void {
    this.btService.onSensorData((data: SensorData) => {
      this.ultrasonicDistance = data.ultrasonicDistance
      this.infraredLeft = data.infraredLeft
      this.infraredRight = data.infraredRight
      this.batteryLevel = data.batteryLevel
      this.lastUpdateTime = data.lastUpdate
    })
    // 监听连接状态变化，连接后自动启动刷新
    this.watchTimer = setInterval(() => {
      if (this.isConnected && !this.lastConnected) {
        this.startAutoRefresh()
      } else if (!this.isConnected && this.lastConnected) {
        this.stopAutoRefresh()
      }
      this.lastConnected = this.isConnected
    }, 500)
  }

  aboutToDisappear(): void {
    this.stopAutoRefresh()
    if (this.watchTimer >= 0) {
      clearInterval(this.watchTimer)
      this.watchTimer = -1
    }
  }

  private startAutoRefresh(): void {
    if (this.refreshTimer >= 0) {
      clearInterval(this.refreshTimer)
    }
    this.isAutoRefresh = true
    this.refreshTimer = setInterval(() => {
      if (this.isConnected) {
        this.btService.sendQuerySensor()
      }
    }, 1000)
  }

  private stopAutoRefresh(): void {
    if (this.refreshTimer >= 0) {
      clearInterval(this.refreshTimer)
      this.refreshTimer = -1
    }
    this.isAutoRefresh = false
  }

  private getBatteryColor(): string {
    if (this.batteryLevel > 60) {
      return AppColors.ACCENT_GREEN
    } else if (this.batteryLevel > 20) {
      return AppColors.ACCENT_ORANGE
    } else {
      return AppColors.ACCENT_RED
    }
  }

  private getDistanceColor(): string {
    if (this.ultrasonicDistance > 100) {
      return AppColors.ACCENT_GREEN
    } else if (this.ultrasonicDistance > 30) {
      return AppColors.ACCENT_ORANGE
    } else {
      return AppColors.ACCENT_RED
    }
  }

  build() {
    Scroll() {
      Column() {
        // 未连接提示
        if (!this.isConnected) {
          Column() {
            Text('未连接到小车')
              .fontSize(16)
              .fontColor(AppColors.TEXT_SECONDARY)
              .margin({ bottom: 8 })
            Text('请在设置页面连接蓝牙设备后查看传感器数据')
              .fontSize(12)
              .fontColor(AppColors.TEXT_SECONDARY)
          }
          .width('100%')
          .padding(24)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .borderRadius(12)
          .backgroundColor(AppColors.BG_SECONDARY)
          .margin({ bottom: 16 })
        }

        // 超声波距离 - 大卡片
        Column() {
          Text('超声波测距')
            .fontSize(14)
            .fontColor(AppColors.TEXT_SECONDARY)
            .margin({ bottom: 16 })

          Stack() {
            Progress({ value: 0, total: 400, type: ProgressType.Ring })
              .width(160)
              .height(160)
              .color(AppColors.BORDER)
              .style({ strokeWidth: 12 })

            Progress({ value: this.ultrasonicDistance, total: 400, type: ProgressType.Ring })
              .width(160)
              .height(160)
              .color(this.getDistanceColor())
              .style({ strokeWidth: 12 })

            Column() {
              Text(`${this.ultrasonicDistance}`)
                .fontSize(40)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.getDistanceColor())
              Text('cm')
                .fontSize(14)
                .fontColor(AppColors.TEXT_SECONDARY)
            }
          }

          Row() {
            Text(this.ultrasonicDistance > 100 ? '安全' :
              this.ultrasonicDistance > 30 ? '注意' : '危险')
              .fontSize(12)
              .fontColor(this.getDistanceColor())
              .padding({ left: 12, right: 12, top: 4, bottom: 4 })
              .borderRadius(10)
              .backgroundColor(AppColors.BG_PRIMARY)
          }
          .margin({ top: 12 })
        }
        .width('100%')
        .padding(20)
        .borderRadius(16)
        .backgroundColor(AppColors.BG_SECONDARY)
        .alignItems(HorizontalAlign.Center)
        .margin({ bottom: 12 })

        // 红外循迹传感器
        Row({ space: 12 }) {
          Column() {
            Text('红外 · 左')
              .fontSize(12)
              .fontColor(AppColors.TEXT_SECONDARY)
              .margin({ bottom: 12 })
            Circle()
              .width(40)
              .height(40)
              .fill(this.infraredLeft ? AppColors.ACCENT_GREEN : AppColors.BORDER)
              .shadow({
                radius: this.infraredLeft ? 12 : 0,
                color: this.infraredLeft ? AppColors.ACCENT_GREEN : 'transparent',
                offsetX: 0,
                offsetY: 0
              })
            Text(this.infraredLeft ? '检测到' : '未检测')
              .fontSize(11)
              .fontColor(this.infraredLeft ? AppColors.ACCENT_GREEN : AppColors.TEXT_SECONDARY)
              .margin({ top: 8 })
          }
          .layoutWeight(1)
          .padding(16)
          .borderRadius(12)
          .backgroundColor(AppColors.BG_SECONDARY)
          .alignItems(HorizontalAlign.Center)

          Column() {
            Text('红外 · 右')
              .fontSize(12)
              .fontColor(AppColors.TEXT_SECONDARY)
              .margin({ bottom: 12 })
            Circle()
              .width(40)
              .height(40)
              .fill(this.infraredRight ? AppColors.ACCENT_GREEN : AppColors.BORDER)
              .shadow({
                radius: this.infraredRight ? 12 : 0,
                color: this.infraredRight ? AppColors.ACCENT_GREEN : 'transparent',
                offsetX: 0,
                offsetY: 0
              })
            Text(this.infraredRight ? '检测到' : '未检测')
              .fontSize(11)
              .fontColor(this.infraredRight ? AppColors.ACCENT_GREEN : AppColors.TEXT_SECONDARY)
              .margin({ top: 8 })
          }
          .layoutWeight(1)
          .padding(16)
          .borderRadius(12)
          .backgroundColor(AppColors.BG_SECONDARY)
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
        .margin({ bottom: 12 })

        // 电池电量
        Column() {
          Row() {
            Text('电池电量')
              .fontSize(14)
              .fontColor(AppColors.TEXT_SECONDARY)
            Blank()
            Text(`${this.batteryLevel}%`)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.getBatteryColor())
          }
          .width('100%')
          .margin({ bottom: 12 })

          Progress({ value: this.batteryLevel, total: 100, type: ProgressType.Linear })
            .width('100%')
            .color(this.getBatteryColor())
            .backgroundColor(AppColors.BORDER)
            .style({ strokeWidth: 10 })
        }
        .width('100%')
        .padding(16)
        .borderRadius(12)
        .backgroundColor(AppColors.BG_SECONDARY)
        .margin({ bottom: 12 })

        // 刷新控制
        Row() {
          Column() {
            Text(`上次更新: ${this.lastUpdateTime}`)
              .fontSize(11)
              .fontColor(AppColors.TEXT_SECONDARY)
            if (this.isAutoRefresh) {
              Text('自动刷新中…')
                .fontSize(10)
                .fontColor(AppColors.ACCENT_GREEN)
                .margin({ top: 2 })
            }
          }
          .alignItems(HorizontalAlign.Start)

          Blank()

          Button('手动刷新')
            .height(32)
            .fontSize(12)
            .fontColor(AppColors.TEXT_PRIMARY)
            .backgroundColor(AppColors.BG_CARD)
            .borderRadius(8)
            .type(ButtonType.Normal)
            .enabled(this.isConnected)
            .onClick(() => {
              this.btService.sendQuerySensor()
            })

          Button(this.isAutoRefresh ? '停止自动' : '自动刷新')
            .height(32)
            .fontSize(12)
            .fontColor(this.isAutoRefresh ? AppColors.ACCENT_ORANGE : AppColors.ACCENT_BLUE)
            .backgroundColor(AppColors.BG_CARD)
            .borderRadius(8)
            .type(ButtonType.Normal)
            .margin({ left: 8 })
            .enabled(this.isConnected)
            .onClick(() => {
              if (this.isAutoRefresh) {
                this.stopAutoRefresh()
              } else {
                this.startAutoRefresh()
              }
            })
        }
        .width('100%')
        .padding({ left: 4, right: 4 })
      }
      .padding(16)
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }
}
