import { AppColors } from '../common/Constants'
import { BluetoothService, BluetoothDeviceInfo } from '../services/BluetoothService'

@Component
export struct SettingsPage {
  @Consume('isConnected') isConnected: boolean
  @State isScanning: boolean = false
  @State connectedDeviceName: string = ''
  @State deviceList: BluetoothDeviceInfo[] = []
  @State maxSpeed: number = 80
  @State sensitivity: number = 50
  @State commTimeout: number = 3
  private btService: BluetoothService = BluetoothService.getInstance()

  aboutToAppear(): void {
    // 注册蓝牙回调
    this.btService.onDeviceFound((device: BluetoothDeviceInfo) => {
      // 去重
      for (let i = 0; i < this.deviceList.length; i++) {
        if (this.deviceList[i].deviceId === device.deviceId) {
          return
        }
      }
      this.deviceList = [...this.deviceList, device]
    })
    this.btService.onConnectionChanged((connected: boolean, deviceName: string) => {
      this.isConnected = connected
      this.connectedDeviceName = deviceName
      if (connected) {
        this.isScanning = false
      }
    })
  }

  private startScan(): void {
    this.isScanning = true
    this.deviceList = []
    this.btService.startScan()
    // 10 秒后自动停止扫描
    setTimeout(() => {
      if (this.isScanning) {
        this.btService.stopScan()
        this.isScanning = false
      }
    }, 10000)
  }

  private connectDevice(device: BluetoothDeviceInfo): void {
    this.btService.stopScan()
    this.isScanning = false
    this.btService.connect(device.deviceId)
  }

  private disconnect(): void {
    this.btService.disconnect()
  }

  private getRssiLevel(rssi: number): string {
    if (rssi > -50) {
      return '强'
    } else if (rssi > -70) {
      return '中'
    } else {
      return '弱'
    }
  }

  private getRssiColor(rssi: number): string {
    if (rssi > -50) {
      return AppColors.ACCENT_GREEN
    } else if (rssi > -70) {
      return AppColors.ACCENT_ORANGE
    } else {
      return AppColors.ACCENT_RED
    }
  }

  @Builder
  SectionTitle(title: string) {
    Text(title)
      .fontSize(14)
      .fontColor(AppColors.TEXT_SECONDARY)
      .fontWeight(FontWeight.Bold)
      .width('100%')
      .margin({ top: 20, bottom: 10 })
  }

  @Builder
  SettingRow(label: string) {
    Text(label)
      .fontSize(14)
      .fontColor(AppColors.TEXT_PRIMARY)
  }

  build() {
    Scroll() {
      Column() {
        // ========== 蓝牙连接区 ==========
        this.SectionTitle('蓝牙连接')

        // 当前连接状态
        Column() {
          if (this.isConnected) {
            Row() {
              Circle()
                .width(10)
                .height(10)
                .fill(AppColors.ACCENT_GREEN)
                .margin({ right: 8 })
              Column() {
                Text(this.connectedDeviceName)
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppColors.TEXT_PRIMARY)
                Text('已连接')
                  .fontSize(12)
                  .fontColor(AppColors.ACCENT_GREEN)
                  .margin({ top: 2 })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              Button('断开')
                .height(32)
                .fontSize(12)
                .fontColor(AppColors.ACCENT_RED)
                .backgroundColor(AppColors.BG_PRIMARY)
                .borderRadius(8)
                .type(ButtonType.Normal)
                .onClick(() => {
                  this.disconnect()
                })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
          } else {
            Row() {
              Circle()
                .width(10)
                .height(10)
                .fill(AppColors.TEXT_SECONDARY)
                .margin({ right: 8 })
              Text('未连接设备')
                .fontSize(14)
                .fontColor(AppColors.TEXT_SECONDARY)
                .layoutWeight(1)
            }
          }
        }
        .width('100%')
        .padding(16)
        .borderRadius(12)
        .backgroundColor(AppColors.BG_SECONDARY)

        // 扫描按钮
        Button(this.isScanning ? '扫描中...' : '扫描蓝牙设备')
          .width('100%')
          .height(44)
          .fontSize(14)
          .fontColor(AppColors.TEXT_PRIMARY)
          .backgroundColor(AppColors.BG_CARD)
          .borderRadius(10)
          .type(ButtonType.Normal)
          .margin({ top: 10 })
          .enabled(!this.isScanning && !this.isConnected)
          .onClick(() => {
            this.startScan()
          })

        // 设备列表
        if (this.deviceList.length > 0) {
          Column() {
            ForEach(this.deviceList, (device: BluetoothDeviceInfo) => {
              Row() {
                Column() {
                  Text(device.deviceName)
                    .fontSize(14)
                    .fontColor(AppColors.TEXT_PRIMARY)
                  Text(device.deviceId)
                    .fontSize(11)
                    .fontColor(AppColors.TEXT_SECONDARY)
                    .margin({ top: 2 })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Text(`信号: ${this.getRssiLevel(device.rssi)}`)
                  .fontSize(11)
                  .fontColor(this.getRssiColor(device.rssi))
                  .margin({ right: 12 })

                Button('连接')
                  .height(30)
                  .fontSize(12)
                  .fontColor(AppColors.ACCENT_BLUE)
                  .backgroundColor(AppColors.BG_PRIMARY)
                  .borderRadius(6)
                  .type(ButtonType.Normal)
                  .enabled(!this.isConnected)
                  .onClick(() => {
                    this.connectDevice(device)
                  })
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 12, bottom: 12 })
              .alignItems(VerticalAlign.Center)

              Divider()
                .color(AppColors.BORDER)
                .margin({ left: 16, right: 16 })
            }, (device: BluetoothDeviceInfo) => device.deviceId)
          }
          .width('100%')
          .borderRadius(12)
          .backgroundColor(AppColors.BG_SECONDARY)
          .margin({ top: 10 })
          .clip(true)
        }

        // ========== 控制参数区 ==========
        this.SectionTitle('控制参数')

        Column() {
          Row() {
            this.SettingRow('最大速度限制')
            Blank()
            Text(`${Math.round(this.maxSpeed)}%`)
              .fontSize(13)
              .fontColor(AppColors.ACCENT_BLUE)
          }
          .width('100%')

          Slider({
            value: this.maxSpeed,
            min: 10,
            max: 100,
            step: 5,
            style: SliderStyle.InSet
          })
            .width('100%')
            .selectedColor(AppColors.ACCENT_BLUE)
            .trackColor(AppColors.BORDER)
            .margin({ top: 4, bottom: 16 })
            .onChange((value: number) => {
              this.maxSpeed = value
            })

          Divider().color(AppColors.BORDER)

          Row() {
            this.SettingRow('摇杆灵敏度')
            Blank()
            Text(`${Math.round(this.sensitivity)}%`)
              .fontSize(13)
              .fontColor(AppColors.ACCENT_GREEN)
          }
          .width('100%')
          .margin({ top: 16 })

          Slider({
            value: this.sensitivity,
            min: 10,
            max: 100,
            step: 5,
            style: SliderStyle.InSet
          })
            .width('100%')
            .selectedColor(AppColors.ACCENT_GREEN)
            .trackColor(AppColors.BORDER)
            .margin({ top: 4, bottom: 16 })
            .onChange((value: number) => {
              this.sensitivity = value
            })

          Divider().color(AppColors.BORDER)

          Row() {
            this.SettingRow('通信超时')
            Blank()
            Text(`${this.commTimeout} 秒`)
              .fontSize(13)
              .fontColor(AppColors.ACCENT_ORANGE)
          }
          .width('100%')
          .margin({ top: 16 })

          Slider({
            value: this.commTimeout,
            min: 1,
            max: 10,
            step: 1,
            style: SliderStyle.InSet
          })
            .width('100%')
            .selectedColor(AppColors.ACCENT_ORANGE)
            .trackColor(AppColors.BORDER)
            .margin({ top: 4 })
            .onChange((value: number) => {
              this.commTimeout = value
            })
        }
        .width('100%')
        .padding(16)
        .borderRadius(12)
        .backgroundColor(AppColors.BG_SECONDARY)

        // ========== 关于区 ==========
        this.SectionTitle('关于')

        Column() {
          Row() {
            Text('应用名称')
              .fontSize(13)
              .fontColor(AppColors.TEXT_SECONDARY)
            Blank()
            Text('鸿蒙小车智能控制')
              .fontSize(13)
              .fontColor(AppColors.TEXT_PRIMARY)
          }
          .width('100%')
          .padding({ top: 6, bottom: 6 })

          Divider().color(AppColors.BORDER).margin({ top: 4, bottom: 4 })

          Row() {
            Text('版本号')
              .fontSize(13)
              .fontColor(AppColors.TEXT_SECONDARY)
            Blank()
            Text('1.0.0')
              .fontSize(13)
              .fontColor(AppColors.TEXT_PRIMARY)
          }
          .width('100%')
          .padding({ top: 6, bottom: 6 })

          Divider().color(AppColors.BORDER).margin({ top: 4, bottom: 4 })

          Row() {
            Text('通信协议')
              .fontSize(13)
              .fontColor(AppColors.TEXT_SECONDARY)
            Blank()
            Text('蓝牙 SPP (串口)')
              .fontSize(13)
              .fontColor(AppColors.TEXT_PRIMARY)
          }
          .width('100%')
          .padding({ top: 6, bottom: 6 })
        }
        .width('100%')
        .padding(16)
        .borderRadius(12)
        .backgroundColor(AppColors.BG_SECONDARY)
        .margin({ bottom: 20 })
      }
      .padding(16)
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }
}
