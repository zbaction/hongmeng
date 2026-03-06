// 小车状态数据模型
@Observed
export class CarState {
  isConnected: boolean = false
  currentMode: number = 0   // 0=手动, 1=巡线, 2=避障
  speed: number = 0         // 当前速度 0-255
  direction: number = 0     // 0=停, 1=前, 2=后, 3=左, 4=右
  connectedDeviceName: string = ''
  connectedDeviceId: string = ''
}
