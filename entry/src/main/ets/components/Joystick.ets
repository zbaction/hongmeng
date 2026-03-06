import { AppColors } from '../common/Constants'

// 虚拟摇杆组件
// 支持触摸拖拽操控，回调方向和力度
@Component
export struct Joystick {
  @State thumbX: number = 0
  @State thumbY: number = 0
  joystickSize: number = 200
  thumbSize: number = 50
  // 回调：方向码 (0停 1前 2后 3左 4右)，力度 (0-1)
  onDirectionChange: (direction: number, magnitude: number) => void = () => {}

  private calcDirection(dx: number, dy: number): number {
    let distance: number = Math.sqrt(dx * dx + dy * dy)
    if (distance < 20) {
      return 0 // 停止
    }
    let angle: number = Math.atan2(-dy, dx) * 180 / Math.PI
    if (angle >= -45 && angle < 45) {
      return 4 // 右
    } else if (angle >= 45 && angle < 135) {
      return 1 // 前
    } else if (angle >= -135 && angle < -45) {
      return 2 // 后
    } else {
      return 3 // 左
    }
  }

  build() {
    Stack() {
      // 外圈底盘
      Circle()
        .width(this.joystickSize)
        .height(this.joystickSize)
        .fill(AppColors.BG_SECONDARY)
        .stroke(AppColors.BORDER)
        .strokeWidth(2)

      // 水平参考线
      Row()
        .width(this.joystickSize - 60)
        .height(1)
        .backgroundColor(AppColors.BORDER)

      // 垂直参考线
      Column()
        .width(1)
        .height(this.joystickSize - 60)
        .backgroundColor(AppColors.BORDER)

      // 中心原点
      Circle()
        .width(10)
        .height(10)
        .fill(AppColors.BORDER)

      // 摇杆滑块
      Circle()
        .width(this.thumbSize)
        .height(this.thumbSize)
        .fill(AppColors.ACCENT_BLUE)
        .opacity(0.85)
        .offset({ x: this.thumbX, y: this.thumbY })
        .shadow({ radius: 12, color: '#6600D4FF', offsetX: 0, offsetY: 0 })
    }
    .width(this.joystickSize)
    .height(this.joystickSize)
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down || event.type === TouchType.Move) {
        let touch: TouchObject = event.touches[0]
        let centerX: number = this.joystickSize / 2
        let centerY: number = this.joystickSize / 2
        let dx: number = touch.x - centerX
        let dy: number = touch.y - centerY
        let distance: number = Math.sqrt(dx * dx + dy * dy)
        let maxOffset: number = (this.joystickSize - this.thumbSize) / 2

        if (distance > maxOffset) {
          dx = dx * maxOffset / distance
          dy = dy * maxOffset / distance
          distance = maxOffset
        }
        this.thumbX = dx
        this.thumbY = dy

        let direction: number = this.calcDirection(dx, dy)
        let magnitude: number = Math.min(distance / maxOffset, 1.0)
        this.onDirectionChange(direction, magnitude)
      } else {
        this.getUIContext()?.animateTo({ duration: 200, curve: Curve.EaseOut }, () => {
          this.thumbX = 0
          this.thumbY = 0
        })
        this.onDirectionChange(0, 0)
      }
    })
  }
}
