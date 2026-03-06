// 主题颜色常量
export class AppColors {
  static readonly BG_PRIMARY: string = '#1A1A2E'
  static readonly BG_SECONDARY: string = '#16213E'
  static readonly BG_CARD: string = '#0F3460'
  static readonly ACCENT_BLUE: string = '#00D4FF'
  static readonly ACCENT_GREEN: string = '#00FF88'
  static readonly ACCENT_ORANGE: string = '#FF6B35'
  static readonly ACCENT_RED: string = '#FF3366'
  static readonly TEXT_PRIMARY: string = '#FFFFFF'
  static readonly TEXT_SECONDARY: string = '#8892B0'
  static readonly BORDER: string = '#233554'
  static readonly TAB_BAR_BG: string = '#0D1117'
}

// 命令码
export class CommandCode {
  static readonly MOTION: number = 0x01
  static readonly SPEED: number = 0x02
  static readonly MODE: number = 0x03
  static readonly QUERY_SENSOR: number = 0x04
  static readonly SENSOR_REPLY: number = 0x84
  static readonly LINE_SPEED: number = 0x05   // 巡线速度参数
  static readonly OBSTACLE_DIST: number = 0x06 // 避障距离阈值
}

// 方向
export class CarDirection {
  static readonly STOP: number = 0
  static readonly FORWARD: number = 1
  static readonly BACKWARD: number = 2
  static readonly LEFT: number = 3
  static readonly RIGHT: number = 4
}

// 模式
export class CarMode {
  static readonly MANUAL: number = 0
  static readonly LINE_FOLLOW: number = 1
  static readonly OBSTACLE_AVOID: number = 2
}
