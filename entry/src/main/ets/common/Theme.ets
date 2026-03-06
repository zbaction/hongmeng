import { AppColors } from './Constants'

// 主题样式常量
export class AppTheme {
  // 圆角
  static readonly RADIUS_LARGE: number = 16
  static readonly RADIUS_MEDIUM: number = 12
  static readonly RADIUS_SMALL: number = 8

  // 间距
  static readonly PADDING_PAGE: number = 16
  static readonly PADDING_CARD: number = 16
  static readonly SPACE_SECTION: number = 16
  static readonly SPACE_ITEM: number = 10

  // 字号
  static readonly FONT_TITLE: number = 20
  static readonly FONT_SUBTITLE: number = 16
  static readonly FONT_BODY: number = 14
  static readonly FONT_CAPTION: number = 12
  static readonly FONT_SMALL: number = 11

  // 卡片样式 Builder
  static readonly CARD_BG: string = AppColors.BG_SECONDARY
  static readonly CARD_RADIUS: number = 16
}
