# 鸿蒙小车智能控制 App — 实现规划

基于 HarmonyOS 5 (ArkTS + Stage 模型) 开发一款智能小车控制应用，支持蓝牙连接、遥控操控、传感器数据监控和自动巡线等功能。

------

## User Review Required

IMPORTANT

**通信方式选择**：本方案默认使用 **经典蓝牙 SPP (串口)** 与小车 MCU 通信。如果您的小车使用 Wi-Fi / BLE / UDP 等方式，请告知我进行调整。

IMPORTANT

**MCU 通信协议**：方案中定义了简易帧协议（见下文），请确认是否与您的小车固件兼容，或者需要适配您现有的协议格式。

WARNING

**硬件依赖**：蓝牙功能需要在真机上调试，模拟器无法测试蓝牙连接。请确认您有可用的鸿蒙真机设备。

------

## 一、功能规划

| 功能模块     | 描述                                          |
| :----------- | :-------------------------------------------- |
| 🔗 蓝牙连接   | 扫描、配对、连接小车蓝牙模块 (HC-05/06 等)    |
| 🎮 遥控操控   | 虚拟摇杆控制前进/后退/左转/右转，支持速度调节 |
| 📊 传感器面板 | 实时显示超声波距离、红外循迹、电池电量等      |
| 🤖 智能模式   | 自动巡线、避障、自定义路径等模式切换          |
| ⚙️ 设置       | 速度上限、灵敏度、蓝牙参数配置                |

------

## 二、技术架构

```
App EntryMainPage (TabBar)遥控页 ControlPage传感器页 SensorPage智能模式页 SmartModePage设置页 SettingsPageBluetoothServiceMCU (小车)
```

------

## 三、项目结构

```
SmartCarController/

├── AppScope/                        # 应用全局配置

│   └── app.json5

├── entry/

│   └── src/main/

│       ├── ets/

│       │   ├── entryability/

│       │   │   └── EntryAbility.ets         # 应用入口 Ability

│       │   ├── pages/

│       │   │   ├── Index.ets                # 主页 (TabBar 容器)

│       │   │   ├── ControlPage.ets          # 遥控操控页

│       │   │   ├── SensorPage.ets           # 传感器数据页

│       │   │   ├── SmartModePage.ets         # 智能模式页

│       │   │   └── SettingsPage.ets         # 设置页

│       │   ├── components/

│       │   │   ├── Joystick.ets             # 虚拟摇杆组件

│       │   │   ├── SpeedSlider.ets          # 速度滑块组件

│       │   │   ├── SensorCard.ets           # 传感器卡片组件

│       │   │   ├── ConnectionStatus.ets     # 连接状态指示器

│       │   │   └── ModeCard.ets             # 模式选择卡片

│       │   ├── services/

│       │   │   ├── BluetoothService.ets     # 蓝牙连接与通信

│       │   │   └── ProtocolService.ets      # 通信协议编解码

│       │   ├── model/

│       │   │   ├── CarState.ets             # 小车状态数据模型

│       │   │   └── SensorData.ets           # 传感器数据模型

│       │   └── common/

│       │       ├── Constants.ets            # 常量定义

│       │       └── Theme.ets                # 主题色与样式

│       ├── resources/                       # 图片、国际化等资源

│       └── module.json5                     # 模块配置（权限声明等）
```

------

## 四、通信协议设计

使用简易帧格式（可根据您的固件调整）：

| 字段     | 长度    | 说明                   |
| :------- | :------ | :--------------------- |
| 帧头     | 2B      | `0xAA 0x55`            |
| 命令码   | 1B      | 控制 / 查询 / 模式切换 |
| 数据长度 | 1B      | 后续数据字节数         |
| 数据     | N Bytes | 参数                   |
| 校验     | 1B      | XOR 校验               |

**命令码定义：**

| 命令码 | 功能       | 数据内容                                   |
| :----- | :--------- | :----------------------------------------- |
| `0x01` | 运动控制   | `[方向, 速度]` - 方向: 0停 1前 2后 3左 4右 |
| `0x02` | 速度设置   | `[速度值 0-255]`                           |
| `0x03` | 模式切换   | `[模式: 0手动 1巡线 2避障]`                |
| `0x04` | 查询传感器 | 无                                         |
| `0x84` | 传感器回复 | `[超声波H, 超声波L, 红外L, 红外R, 电量]`   |

------

## 五、各页面详细设计

### 1. 主页 `Index.ets`

- 底部 **TabBar** 导航：遥控 / 传感器 / 智能模式 / 设置
- 顶部状态栏显示蓝牙连接状态

### 2. 遥控页 `ControlPage.ets`

- 中心区域：**虚拟摇杆**（拖拽操控方向）
- 右侧：速度百分比显示 + 滑块
- 底部：快捷按钮（前 / 后 / 左 / 右 / 停）
- 实时显示发送频率和连接延迟

### 3. 传感器页 `SensorPage.ets`

- 卡片式布局展示各传感器数值
- 超声波距离仪表盘（半圆表盘动画）
- 红外循迹状态指示灯
- 电池电量图标 + 百分比
- 数据 1 秒自动刷新

### 4. 智能模式页 `SmartModePage.ets`

- 模式选择卡片（手动/巡线/避障）
- 当前模式状态展示
- 每种模式的参数可调（如巡线速度、避障距离阈值）

### 5. 设置页 `SettingsPage.ets`

- 蓝牙设备扫描与连接管理
- 最大速度限制
- 摇杆灵敏度调节
- 通信超时设置
- 关于信息

------

## 六、Proposed Changes

### Core Infrastructure

#### [NEW] app.json5

应用全局配置：bundleName、版本号等。

#### [NEW] module.json5

模块配置，声明蓝牙权限 `ohos.permission.USE_BLUETOOTH`、`ohos.permission.DISCOVER_BLUETOOTH`。

------

### Services Layer

#### [NEW] BluetoothService.ets

封装蓝牙扫描、连接、数据收发，对外提供：

- `startScan()` / `stopScan()` — 扫描设备
- `connect(deviceId)` / `disconnect()` — 连接管理
- `sendCommand(cmd: Uint8Array)` — 发送指令
- `onDataReceived(callback)` — 接收回调

#### [NEW] ProtocolService.ets

协议编解码：组帧、校验、解析传感器回复。

------

### Data Models

#### [NEW] CarState.ets

小车状态：连接状态、当前模式、速度、方向。

#### [NEW] SensorData.ets

传感器数据模型：超声波、红外、电量等。

------

### UI Components

#### [NEW] Joystick.ets

自定义虚拟摇杆组件，支持触摸拖拽，回调方向和力度。

#### [NEW] SpeedSlider.ets

速度调节滑块，带百分比显示和动画反馈。

#### [NEW] SensorCard.ets

传感器数据展示卡片，统一样式。

#### [NEW] ConnectionStatus.ets

蓝牙连接状态指示器（动画呼吸灯效果）。

#### [NEW] ModeCard.ets

智能模式选择卡片。

------

### Pages

#### [NEW] Index.ets

主页 TabBar 容器，管理四个子页面切换。

#### [NEW] ControlPage.ets

遥控操控页面：摇杆 + 速度控制 + 快捷方向键。

#### [NEW] SensorPage.ets

传感器数据监控页面：仪表盘 + 卡片。

#### [NEW] SmartModePage.ets

智能模式切换与参数配置。

#### [NEW] SettingsPage.ets

应用设置与蓝牙设备管理。

------

### Common

#### [NEW] Constants.ets

全局常量：命令码、默认速度、超时时间等。

#### [NEW] Theme.ets

主题配置：科技感深色主题色值、圆角、阴影等。

------

## 七、UI 设计风格

- **科技感深色主题**：深蓝/深灰背景 + 霓虹蓝/绿色高亮
- **玻璃拟态 (Glassmorphism)** 卡片
- **流畅动画**：摇杆回弹、数据刷新过渡、连接状态呼吸灯
- **响应式布局**：适配手机与平板

------

## Verification Plan

### 编译构建

```
bash






# 在 DevEco Studio 中执行构建，或使用命令行：

hvigorw assembleHap --mode module -p module=entry
```

确认零编译错误。

### 模拟器验证

- 在 DevEco Studio Previewer 中预览各页面 UI 布局
- 验证 TabBar 切换、摇杆拖拽交互、滑块调节等 UI 功能

### 真机测试（需用户配合）

- 蓝牙扫描 → 设备列表显示
- 连接小车蓝牙模块 → 状态指示器变绿
- 操控摇杆 → 小车响应运动
- 切换智能模式 → 小车执行巡线/避障
- 传感器数据实时刷新

NOTE

因蓝牙相关功能必须在真机上测试，UI 和协议逻辑层可先在模拟器/Previewer 中验证。真机联调部分需要您配合测试。