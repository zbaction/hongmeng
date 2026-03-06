import { ControlPage } from './ControlPage'
import { SensorPage } from './SensorPage'
import { SmartModePage } from './SmartModePage'
import { SettingsPage } from './SettingsPage'
import { AppColors } from '../common/Constants'
import { ConnectionStatus } from '../components/ConnectionStatus'

@Entry
@Component
struct Index {
  @State currentIndex: number = 0
  @Provide('isConnected') isConnected: boolean = false

  private readonly TAB_ICONS: string[] = ['🎮', '📊', '🤖', '⚙️']

  @Builder
  TabItem(title: string, index: number) {
    Column() {
      Text(this.TAB_ICONS[index])
        .fontSize(this.currentIndex === index ? 22 : 18)
        .margin({ bottom: 2 })
      Text(title)
        .fontSize(11)
        .fontWeight(this.currentIndex === index ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.currentIndex === index ? AppColors.ACCENT_BLUE : '#5A6987')
      if (this.currentIndex === index) {
        Row()
          .width(20)
          .height(2)
          .borderRadius(1)
          .backgroundColor(AppColors.ACCENT_BLUE)
          .margin({ top: 3 })
      }
    }
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .width('100%')
    .height('100%')
  }

  build() {
    Column() {
      // 顶部状态栏
      Row() {
        Text('SmartCar')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.TEXT_PRIMARY)
          .letterSpacing(1)
        Blank()
        ConnectionStatus({ isConnected: this.isConnected })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 12, bottom: 8 })

      // Tab 内容区
      Tabs({ barPosition: BarPosition.End }) {
        TabContent() {
          ControlPage()
        }
        .tabBar(this.TabItem('遥控', 0))

        TabContent() {
          SensorPage()
        }
        .tabBar(this.TabItem('传感器', 1))

        TabContent() {
          SmartModePage()
        }
        .tabBar(this.TabItem('智能模式', 2))

        TabContent() {
          SettingsPage()
        }
        .tabBar(this.TabItem('设置', 3))
      }
      .scrollable(false)
      .barBackgroundColor(AppColors.TAB_BAR_BG)
      .barHeight(56)
      .onChange((index: number) => {
        this.currentIndex = index
      })
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG_PRIMARY)
  }
}
