import { socket, access, connection } from '@kit.ConnectivityKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { ProtocolService } from './ProtocolService'
import { CommandCode } from '../common/Constants'
import { SensorData } from '../model/SensorData'

// 蓝牙设备信息
export class BluetoothDeviceInfo {
  deviceId: string = ''
  deviceName: string = ''
  rssi: number = 0

  constructor(deviceId: string, deviceName: string, rssi: number) {
    this.deviceId = deviceId
    this.deviceName = deviceName
    this.rssi = rssi
  }
}

// 蓝牙连接与通信服务 (经典蓝牙 SPP)
export class BluetoothService {
  private static instance: BluetoothService | null = null
  private clientSocketId: number = -1
  private connected: boolean = false
  private connectedDeviceId: string = ''
  private connectedDeviceName: string = ''
  private receiveBuffer: number[] = []

  // 发送统计
  private sendCount: number = 0
  private sendWindowStart: number = 0
  private sendHz: number = 0
  private lastSendMs: number = 0
  private lastReceiveMs: number = 0
  private latencyMs: number = 0

  // 回调
  private onDeviceFoundCb: ((device: BluetoothDeviceInfo) => void) | null = null
  private onConnectionChangedCb: ((connected: boolean, deviceName: string) => void) | null = null
  private onSensorDataCb: ((data: SensorData) => void) | null = null
  private onRawDataCb: ((data: Uint8Array) => void) | null = null

  // 单例
  static getInstance(): BluetoothService {
    if (!BluetoothService.instance) {
      BluetoothService.instance = new BluetoothService()
    }
    return BluetoothService.instance
  }

  // ====== 扫描 ======

  startScan(): void {
    try {
      connection.on('bluetoothDeviceFind', (devices: Array<string>) => {
        for (let i = 0; i < devices.length; i++) {
          let deviceId: string = devices[i]
          let name: string = ''
          try {
            name = connection.getRemoteDeviceName(deviceId)
          } catch (e) {
            name = 'Unknown'
          }
          if (this.onDeviceFoundCb) {
            this.onDeviceFoundCb(new BluetoothDeviceInfo(deviceId, name, 0))
          }
        }
      })
      connection.startBluetoothDiscovery()
    } catch (err) {
      let e = err as BusinessError
      console.error(`[BT] startScan failed: ${e.code} - ${e.message}`)
    }
  }

  stopScan(): void {
    try {
      connection.stopBluetoothDiscovery()
      connection.off('bluetoothDeviceFind')
    } catch (err) {
      let e = err as BusinessError
      console.error(`[BT] stopScan failed: ${e.code} - ${e.message}`)
    }
  }

  // ====== 连接 ======

  connect(deviceId: string): void {
    if (this.connected) {
      this.disconnect()
    }
    try {
      let sppOption: socket.SppOptions = {
        uuid: '00001101-0000-1000-8000-00805F9B34FB', // SPP 标准 UUID
        secure: true,
        type: socket.SppType.SPP_RFCOMM
      }
      socket.sppConnect(deviceId, sppOption, (err: BusinessError, socketId: number) => {
        if (err) {
          console.error(`[BT] connect failed: ${err.code} - ${err.message}`)
          return
        }
        this.clientSocketId = socketId
        this.connected = true
        this.connectedDeviceId = deviceId
        try {
          this.connectedDeviceName = connection.getRemoteDeviceName(deviceId)
        } catch (e) {
          this.connectedDeviceName = deviceId
        }
        this.startListening()
        if (this.onConnectionChangedCb) {
          this.onConnectionChangedCb(true, this.connectedDeviceName)
        }
      })
    } catch (err) {
      let e = err as BusinessError
      console.error(`[BT] connect error: ${e.code} - ${e.message}`)
    }
  }

  disconnect(): void {
    try {
      if (this.clientSocketId >= 0) {
        socket.off('sppRead', this.clientSocketId)
        socket.sppCloseClientSocket(this.clientSocketId)
        this.clientSocketId = -1
      }
    } catch (err) {
      let e = err as BusinessError
      console.error(`[BT] disconnect error: ${e.code} - ${e.message}`)
    }
    this.connected = false
    this.connectedDeviceId = ''
    this.connectedDeviceName = ''
    this.receiveBuffer = []
    this.sendCount = 0
    this.sendHz = 0
    this.lastSendMs = 0
    this.lastReceiveMs = 0
    this.latencyMs = 0
    if (this.onConnectionChangedCb) {
      this.onConnectionChangedCb(false, '')
    }
  }

  // ====== 数据收发 ======

  private startListening(): void {
    if (this.clientSocketId < 0) {
      return
    }
    try {
    socket.on('sppRead', this.clientSocketId, (data: ArrayBuffer) => {
      let bytes: Uint8Array = new Uint8Array(data)
      // 原始数据回调
      if (this.onRawDataCb) {
        this.onRawDataCb(bytes)
      }
      // 协议解析
      for (let i = 0; i < bytes.length; i++) {
        this.receiveBuffer.push(bytes[i])
      }
      this.tryParseBuffer()
    })
    } catch (err) {
      let e = err as BusinessError
      console.error(`[BT] startListening failed: ${e.code} - ${e.message}`)
    }
  }

  // 尝试从缓冲区解析完整帧
  private tryParseBuffer(): void {
    while (this.receiveBuffer.length >= 5) {
      // 查找帧头
      if (this.receiveBuffer[0] !== 0xAA || this.receiveBuffer[1] !== 0x55) {
        this.receiveBuffer.shift()
        continue
      }
      let dataLen: number = this.receiveBuffer[3]
      let frameLen: number = 4 + dataLen + 1
      if (this.receiveBuffer.length < frameLen) {
        break // 数据不完整，等待更多数据
      }
      // 提取一帧
      let frameArray: number[] = this.receiveBuffer.splice(0, frameLen)
      let frame: Uint8Array = new Uint8Array(frameArray.length)
      for (let i = 0; i < frameArray.length; i++) {
        frame[i] = frameArray[i]
      }
      let result = ProtocolService.parseFrame(frame)
      if (result !== null && result.cmd === CommandCode.SENSOR_REPLY) {
        this.lastReceiveMs = Date.now()
        if (this.lastSendMs > 0) {
          this.latencyMs = this.lastReceiveMs - this.lastSendMs
        }
        let sensorData = ProtocolService.parseSensorReply(result.data)
        if (sensorData !== null && this.onSensorDataCb) {
          this.onSensorDataCb(sensorData)
        }
      }
    }
  }

  // 发送原始指令
  sendCommand(data: Uint8Array): void {
    if (!this.connected || this.clientSocketId < 0) {
      return
    }
    try {
      let buffer: ArrayBuffer = new ArrayBuffer(data.length)
      let view: Uint8Array = new Uint8Array(buffer)
      for (let i = 0; i < data.length; i++) {
        view[i] = data[i]
      }
      socket.sppWrite(this.clientSocketId, buffer)
      this.recordSend()
    } catch (err) {
      let e = err as BusinessError
      console.error(`[BT] send failed: ${e.code} - ${e.message}`)
    }
  }

  // 记录发送事件，计算频率
  private recordSend(): void {
    let now: number = Date.now()
    this.lastSendMs = now
    this.sendCount++
    let elapsed: number = now - this.sendWindowStart
    if (elapsed >= 1000) {
      this.sendHz = Math.round(this.sendCount * 1000 / elapsed)
      this.sendCount = 0
      this.sendWindowStart = now
    }
  }

  // 获取发送频率 (Hz)
  getSendHz(): number {
    return this.sendHz
  }

  // 获取往返延迟 ms（上次收到回复 - 上次发送时间）
  getLatencyMs(): number {
    return this.latencyMs
  }

  // 发送运动控制命令
  sendMotion(direction: number, speed: number): void {
    let cmd: Uint8Array = ProtocolService.buildMotionCommand(direction, speed)
    this.sendCommand(cmd)
  }

  // 发送模式切换命令
  sendModeSwitch(mode: number): void {
    let cmd: Uint8Array = ProtocolService.buildModeCommand(mode)
    this.sendCommand(cmd)
  }

  // 发送传感器查询
  sendQuerySensor(): void {
    let cmd: Uint8Array = ProtocolService.buildQuerySensorCommand()
    this.sendCommand(cmd)
  }

  // 发送巡线速度参数
  sendLineSpeed(speedPercent: number): void {
    let cmd: Uint8Array = ProtocolService.buildLineSpeedCommand(speedPercent)
    this.sendCommand(cmd)
  }

  // 发送避障距离阈值
  sendObstacleDist(distCm: number): void {
    let cmd: Uint8Array = ProtocolService.buildObstacleDistCommand(distCm)
    this.sendCommand(cmd)
  }

  // ====== 回调注册 ======

  onDeviceFound(cb: (device: BluetoothDeviceInfo) => void): void {
    this.onDeviceFoundCb = cb
  }

  onConnectionChanged(cb: (connected: boolean, deviceName: string) => void): void {
    this.onConnectionChangedCb = cb
  }

  onSensorData(cb: (data: SensorData) => void): void {
    this.onSensorDataCb = cb
  }

  onRawData(cb: (data: Uint8Array) => void): void {
    this.onRawDataCb = cb
  }

  // ====== 状态查询 ======

  isConnected(): boolean {
    return this.connected
  }

  getConnectedDeviceName(): string {
    return this.connectedDeviceName
  }

  getConnectedDeviceId(): string {
    return this.connectedDeviceId
  }
}
