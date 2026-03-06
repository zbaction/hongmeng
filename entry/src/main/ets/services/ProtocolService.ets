import { CommandCode } from '../common/Constants'
import { SensorData } from '../model/SensorData'

// 通信协议编解码服务
// 帧格式: [帧头 0xAA 0x55] [命令码 1B] [数据长度 1B] [数据 NB] [XOR校验 1B]
export class ProtocolService {
  private static readonly HEADER_0: number = 0xAA
  private static readonly HEADER_1: number = 0x55

  // 构建通用帧
  static buildFrame(cmd: number, data: number[]): Uint8Array {
    let frameLen: number = 2 + 1 + 1 + data.length + 1
    let frame: Uint8Array = new Uint8Array(frameLen)
    frame[0] = ProtocolService.HEADER_0
    frame[1] = ProtocolService.HEADER_1
    frame[2] = cmd
    frame[3] = data.length
    for (let i = 0; i < data.length; i++) {
      frame[4 + i] = data[i]
    }
    // XOR 校验
    let checksum: number = 0
    for (let i = 0; i < frameLen - 1; i++) {
      checksum ^= frame[i]
    }
    frame[frameLen - 1] = checksum
    return frame
  }

  // 解析接收帧，返回 null 表示校验失败
  static parseFrame(buffer: Uint8Array): FrameResult | null {
    if (buffer.length < 5) {
      return null
    }
    if (buffer[0] !== ProtocolService.HEADER_0 || buffer[1] !== ProtocolService.HEADER_1) {
      return null
    }
    let cmd: number = buffer[2]
    let dataLen: number = buffer[3]
    if (buffer.length < 4 + dataLen + 1) {
      return null
    }
    // XOR 校验验证
    let checksum: number = 0
    for (let i = 0; i < 4 + dataLen; i++) {
      checksum ^= buffer[i]
    }
    if (checksum !== buffer[4 + dataLen]) {
      return null
    }
    let data: number[] = []
    for (let i = 0; i < dataLen; i++) {
      data.push(buffer[4 + i])
    }
    let result: FrameResult = new FrameResult()
    result.cmd = cmd
    result.data = data
    return result
  }

  // ====== 快捷命令构建 ======

  // 运动控制: 方向 + 速度
  static buildMotionCommand(direction: number, speed: number): Uint8Array {
    return ProtocolService.buildFrame(CommandCode.MOTION, [direction, speed])
  }

  // 速度设置
  static buildSpeedCommand(speed: number): Uint8Array {
    return ProtocolService.buildFrame(CommandCode.SPEED, [speed])
  }

  // 模式切换
  static buildModeCommand(mode: number): Uint8Array {
    return ProtocolService.buildFrame(CommandCode.MODE, [mode])
  }

  // 查询传感器
  static buildQuerySensorCommand(): Uint8Array {
    return ProtocolService.buildFrame(CommandCode.QUERY_SENSOR, [])
  }

  // 巡线速度参数下发 (0x05)
  static buildLineSpeedCommand(speedPercent: number): Uint8Array {
    return ProtocolService.buildFrame(CommandCode.LINE_SPEED, [Math.round(speedPercent)])
  }

  // 避障距离阈值下发 (0x06)
  static buildObstacleDistCommand(distCm: number): Uint8Array {
    return ProtocolService.buildFrame(CommandCode.OBSTACLE_DIST, [Math.round(distCm)])
  }

  // 解析传感器回复: [超声波H, 超声波L, 红外L, 红外R, 电量]
  static parseSensorReply(data: number[]): SensorData | null {
    if (data.length < 5) {
      return null
    }
    let sensor: SensorData = new SensorData()
    sensor.ultrasonicDistance = (data[0] << 8) | data[1]
    sensor.infraredLeft = data[2] === 1
    sensor.infraredRight = data[3] === 1
    sensor.batteryLevel = data[4]
    let now: Date = new Date()
    sensor.lastUpdate = `${now.getHours().toString().padStart(2, '0')}:${now.getMinutes().toString().padStart(2, '0')}:${now.getSeconds().toString().padStart(2, '0')}`
    return sensor
  }
}

// 帧解析结果
export class FrameResult {
  cmd: number = 0
  data: number[] = []
}
