// 传感器数据模型
@Observed
export class SensorData {
  ultrasonicDistance: number = 0   // 超声波距离 cm
  infraredLeft: boolean = false    // 左红外检测
  infraredRight: boolean = false   // 右红外检测
  batteryLevel: number = 0        // 电池电量 0-100
  lastUpdate: string = '--:--:--' // 上次更新时间
}
