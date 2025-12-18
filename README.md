# 🎮 坦克大战 - 多元任务版

基于 HarmonyOS (鸿蒙) ArkTS 开发的经典坦克大战游戏，支持多种任务模式。

## 📖 项目简介

这是一款致敬经典的坦克大战游戏，在保留原版玩法的基础上，新增了多元化的任务系统，为玩家带来更丰富的游戏体验。

## ✨ 功能特性

### 🎯 多元任务系统

| 任务类型 | 描述 | 目标 |
|---------|------|------|
| 🎯 经典战役 | 消灭所有敌方坦克 | 击毁20辆敌方坦克 |
| 🚚 护送任务 | 护送补给车到达目的地 | 保护补给车安全抵达 |
| 🔐 情报破译 | 前往通讯站破译密码 | 在指定地点静止10秒完成破译 |
| ⛰️ 高地占领 | 占领战略高地并坚守 | 占领高地并坚守30秒 |
| ⏱️ 生存挑战 | 在敌军猛攻下坚持 | 存活指定时间 |
| 🎯 综合作战 | 完成多个战术目标 | 消灭敌人 + 破译密码 |

### 🎨 现代化界面

- 卡片式任务选择界面
- 实时任务进度显示
- 动态得分统计
- 流畅的动画效果

### 🕹️ 游戏操作

- **方向键**: 控制坦克移动
- **空格键**: 发射炮弹
- **数字键 2/4/6/8**: 上/左/右/下移动
- **数字键 5**: 射击

## 📁 项目结构

```
tankwar-master/
├── AppScope/                    # 应用配置
├── core/                        # 核心模块
│   └── src/main/ets/
│       ├── Sprite.ets          # 精灵基类
│       ├── Layer.ets           # 图层管理
│       └── TiledLayer.ets      # 瓦片图层
├── game/                        # 游戏模块
│   └── src/main/ets/
│       ├── actors/             # 游戏角色
│       │   ├── tank/           # 坦克类
│       │   │   ├── Tank.ets    # 坦克基类
│       │   │   ├── PlayerTank.ets
│       │   │   └── EnemyTank.ets
│       │   ├── actor/          # 其他角色
│       │   │   ├── SupplyTruck.ets    # 补给车
│       │   │   ├── DecryptPoint.ets   # 破译点
│       │   │   └── Highland.ets       # 高地
│       │   ├── BattleField.ets # 战场
│       │   └── Bullets.ets     # 子弹管理
│       ├── mission/            # 任务系统
│       │   ├── Mission.ets     # 任务类
│       │   └── MissionFactory.ets # 任务工厂
│       ├── screen/             # 游戏界面
│       │   ├── StartScreenNew.ets     # 开始界面
│       │   ├── MissionSelectScreen.ets # 任务选择
│       │   ├── GameSceneNew.ets       # 游戏场景
│       │   └── ScoreScreenNew.ets     # 得分界面
│       ├── components/         # UI组件
│       │   └── MissionBriefing.ets    # 任务简报
│       └── Resources.ets       # 资源管理
└── README.md
```

## 🚀 快速开始

### 环境要求

- DevEco Studio 4.0+
- HarmonyOS SDK API 9+
- Node.js 14+

### 安装步骤

1. 克隆项目
```bash
git clone http://210.47.218.168/202321012304/huaimin_first_project.git
cd tankwar-master
```

2. 安装依赖
```bash
ohpm install
```

3. 构建项目
```bash
hvigorw assembleHap
```

4. 运行项目
   - 在 DevEco Studio 中打开项目
   - 连接设备或启动模拟器
   - 点击运行按钮

## 🎮 游戏玩法

### 经典模式
消灭战场上的所有敌方坦克，同时保护基地不被摧毁。

### 护送任务
补给车会沿着预设路线前进，玩家需要消灭沿途的敌人，保护补给车安全到达目的地。

### 情报破译
战场上会出现密码破译点（紫色闪烁图标），玩家需要驾驶坦克到达该位置并保持静止10秒完成破译。

### 高地占领
战场上会出现战略高地（山形图标），玩家需要进入占领区域并坚守30秒。注意：如果敌人也进入区域，将进入争夺状态。

### 生存挑战
在敌军的猛烈进攻下坚持指定时间，时间到达后任务完成。

## 🛠️ 技术实现

- **开发框架**: HarmonyOS ArkTS
- **UI框架**: ArkUI 声明式开发
- **渲染**: Canvas 2D 绘图
- **状态管理**: @State 装饰器
- **路由**: @kit.ArkUI router

## 📝 更新日志

### v2.0 - 多元任务版
- 新增5种任务类型
- 新增任务选择界面
- 新增实时任务进度显示
- 优化坦克移动手感
- 修复碰撞检测问题
- 现代化UI设计

### v1.0 - 经典版
- 基础坦克大战玩法
- 敌方AI
- 道具系统

## 👨‍💻 作者

HuaiMin

## 📄 许可证

MIT License
