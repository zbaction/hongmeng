import { AppColors, CarDirection } from '../common/Constants'
import { Joystick } from '../components/Joystick'
import { SpeedSlider } from '../components/SpeedSlider'
import { BluetoothService } from '../services/BluetoothService'

@Component
export struct ControlPage {
  @Consume('isConnected') isConnected: boolean
  @State speed: number = 50
  @State directionText: string = '停止'
  @State directionCode: number = 0
  @State sendHz: number = 0
  @State latencyMs: number = 0
  private btService: BluetoothService = BluetoothService.getInstance()
  private statsTimer: number = -1

  aboutToAppear(): void {
    // 每秒更新一次统计数据
    this.statsTimer = setInterval(() => {
      this.sendHz = this.btService.getSendHz()
      this.latencyMs = this.btService.getLatencyMs()
    }, 1000)
  }

  aboutToDisappear(): void {
    if (this.statsTimer >= 0) {
      clearInterval(this.statsTimer)
      this.statsTimer = -1
    }
  }

  private getDirectionLabel(dir: number): string {
    if (dir === CarDirection.FORWARD) {
      return '前进'
    } else if (dir === CarDirection.BACKWARD) {
      return '后退'
    } else if (dir === CarDirection.LEFT) {
      return '左转'
    } else if (dir === CarDirection.RIGHT) {
      return '右转'
    }
    return '停止'
  }

  private handleDirection(dir: number, magnitude: number): void {
    this.directionCode = dir
    this.directionText = this.getDirectionLabel(dir)
    // 将百分比速度换算为 0-255 并发送蓝牙指令
    let speedValue: number = Math.round(this.speed * magnitude * 2.55)
    this.btService.sendMotion(dir, speedValue)
  }

  @Builder
  DirectionBtn(label: string, dir: number) {
    Button(label)
      .width(72)
      .height(40)
      .fontSize(14)
      .fontColor(AppColors.TEXT_PRIMARY)
      .backgroundColor(this.directionCode === dir ? AppColors.ACCENT_BLUE : AppColors.BG_CARD)
      .borderRadius(8)
      .type(ButtonType.Normal)
      .onClick(() => {
        this.handleDirection(dir, dir === CarDirection.STOP ? 0 : 1.0)
      })
  }

  build() {
    Column() {
      // 连接提示
      if (!this.isConnected) {
        Row() {
          Text('未连接蓝牙，请先在设置页连接小车')
            .fontSize(12)
            .fontColor(AppColors.ACCENT_ORANGE)
        }
        .width('100%')
        .padding(8)
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#1A1000')
        .borderRadius(8)
      }

      // 方向状态显示
      Text(this.directionText)
        .fontSize(32)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppColors.ACCENT_BLUE)
        .margin({ top: 20, bottom: 20 })

      // 摇杆 + 速度控制
      Row() {
        // 虚拟摇杆组件
        Joystick({
          onDirectionChange: (dir: number, magnitude: number) => {
            this.handleDirection(dir, magnitude)
          }
        })

        // 速度滑块组件
        SpeedSlider({
          speed: this.speed,
          onSpeedChange: (value: number) => {
            this.speed = value
          }
        })
          .margin({ left: 24 })
      }
      .justifyContent(FlexAlign.Center)
      .margin({ top: 10 })

      // 快捷方向键
      Column() {
        Text('快捷控制')
          .fontSize(12)
          .fontColor(AppColors.TEXT_SECONDARY)
          .margin({ bottom: 12 })

        this.DirectionBtn('前进', CarDirection.FORWARD)

        Row({ space: 12 }) {
          this.DirectionBtn('左转', CarDirection.LEFT)
          this.DirectionBtn('停止', CarDirection.STOP)
          this.DirectionBtn('右转', CarDirection.RIGHT)
        }
        .margin({ top: 8 })

        Row() {
          this.DirectionBtn('后退', CarDirection.BACKWARD)
        }
        .margin({ top: 8 })
      }
      .margin({ top: 30 })
      .padding(20)
      .borderRadius(16)
      .backgroundColor(AppColors.BG_SECONDARY)

      // 通信统计信息
      Row() {
        Column() {
          Text(`${this.sendHz} Hz`)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.ACCENT_BLUE)
          Text('发送频率')
            .fontSize(11)
            .fontColor(AppColors.TEXT_SECONDARY)
            .margin({ top: 2 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center)

        Divider()
          .vertical(true)
          .height(32)
          .color(AppColors.BORDER)

        Column() {
          Text(this.isConnected && this.latencyMs > 0 ? `${this.latencyMs} ms` : '-- ms')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(
              this.latencyMs < 100 ? AppColors.ACCENT_GREEN :
              this.latencyMs < 300 ? AppColors.ACCENT_ORANGE : AppColors.ACCENT_RED
            )
          Text('往返延迟')
            .fontSize(11)
            .fontColor(AppColors.TEXT_SECONDARY)
            .margin({ top: 2 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center)
      }
      .width('100%')
      .padding({ top: 14, bottom: 14 })
      .borderRadius(12)
      .backgroundColor(AppColors.BG_SECONDARY)
      .margin({ top: 12 })
    }
    .width('100%')
    .height('100%')
    .padding({ left: 16, right: 16, bottom: 16 })
  }
}
