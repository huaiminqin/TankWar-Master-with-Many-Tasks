# 坦克大战 - 代码修改记录

本文档记录了从原始代码到多元任务版本的所有修改内容。

---

## 一、新增文件

### 1. 任务系统核心文件

#### `game/src/main/ets/mission/Mission.ets`
任务系统的核心类，定义了任务类型、状态和目标管理。

```typescript
// 任务类型枚举
export enum MissionType {
  DESTROY_ALL_ENEMIES = 0,    // 消灭所有敌人
  ESCORT_SUPPLY_TRUCK = 1,    // 护送补给车
  DECRYPT_CODE = 2,           // 破译敌方密码
  CAPTURE_HIGHLAND = 3,       // 限时占领高地
  DEFEND_BASE = 4,            // 防守基地
  SURVIVAL = 5                // 生存模式
}

// 任务状态枚举
export enum MissionStatus {
  NOT_STARTED = 0,
  IN_PROGRESS = 1,
  COMPLETED = 2,
  FAILED = 3
}

// Mission 类提供：
// - addObjective(): 添加任务目标
// - updateObjectiveProgress(): 更新目标进度
// - failObjective(): 标记目标失败
// - startMission(): 开始任务
// - checkTimeouts(): 检查超时
// - getIsCompleted()/getIsFailed(): 获取任务状态
```

#### `game/src/main/ets/mission/MissionFactory.ets`
任务工厂类，用于创建各种预设任务。

```typescript
// 提供静态方法创建不同类型任务：
// - createClassicMission(): 经典模式 - 消灭20辆敌方坦克
// - createEscortMission(): 护送任务 - 护送补给车到达终点
// - createDecryptMission(): 破译任务 - 破译敌方密码
// - createCaptureMission(): 占领任务 - 占领高地并坚守30秒
// - createSurvivalMission(): 生存任务 - 坚持指定时间
// - createMixedMission(): 混合任务 - 多个目标组合
```

---

### 2. 特殊任务对象

#### `game/src/main/ets/actors/actor/SupplyTruck.ets`
补给车类，用于护送任务。

```typescript
// 主要功能：
// - 沿预设路径自动移动
// - 可被敌方子弹攻击，有血量系统
// - 到达终点时任务完成
// - 自定义绘制卡车图标和血量条

// 关键方法：
// - generateDefaultPath(): 生成默认路径
// - tick(): 更新移动和动画
// - takeDamage(): 受到伤害
// - paint(): 自定义绘制
```

#### `game/src/main/ets/actors/actor/DecryptPoint.ets`
密码破译点类，用于破译任务。

```typescript
// 主要功能：
// - 玩家需要在范围内静止10秒完成破译
// - 闪烁效果提示位置
// - 显示破译进度条

// 关键方法：
// - checkPlayer(): 检查玩家是否在范围内并静止
// - completeDecrypt(): 完成破译
// - paint(): 自定义绘制锁图标
```

#### `game/src/main/ets/actors/actor/Highland.ets`
高地类，用于占领任务。

```typescript
// 高地状态枚举
export enum HighlandStatus {
  NEUTRAL = 0,      // 中立
  CAPTURING = 1,    // 正在占领
  CAPTURED = 2,     // 已占领
  CONTESTED = 3     // 争夺中
}

// 主要功能：
// - 玩家进入区域开始占领
// - 占领完成后需要坚守30秒
// - 敌人进入区域会进入争夺状态
// - 玩家离开后进度会下降

// 关键方法：
// - checkCapture(): 检查占领状态
// - isFullyCaptured(): 是否完全占领
// - paint(): 自定义绘制山形图标
```

---

### 3. 新增界面

#### `game/src/main/ets/screen/StartScreenNew.ets`
现代化开始界面，卡片式设计。

```typescript
// 功能：
// - 开始游戏 -> 进入任务选择
// - 快速开始 -> 直接进入经典模式
// - 游戏设置 -> 音效、难度、关卡选择
// - 排行榜（预留）

// 修复的问题：
// - 设置面板中难度和关卡选择可点击切换
// - 按钮对比度增强
// - 设置实时生效
```

#### `game/src/main/ets/screen/MissionSelectScreen.ets`
任务选择界面。

```typescript
// 功能：
// - 显示5种任务类型卡片
// - 显示难度星级和奖励分数
// - 随机任务按钮
// - 选择后进入游戏场景
```

#### `game/src/main/ets/screen/GameSceneNew.ets`
新游戏场景，支持多元任务目标。

```typescript
// 新增功能：
// - 任务目标面板实时显示
// - 特殊任务对象管理（补给车、破译点、高地）
// - 任务完成/失败判断
// - 任务失败面板

// 新增状态变量：
@State private currentMission: Mission | null = null;
@State private missionType: string = 'classic';
@State private showMissionPanel: boolean = true;
@State private showFailPanel: boolean = false;
@State private truckProgress: number = 0;
@State private truckHealth: number = 3;
@State private highlandStatusText: string = '';
@State private decryptProgressList: number[] = [];
@State private survivalElapsed: number = 0;
@State private missionUpdateTrigger: number = 0;
```

#### `game/src/main/ets/screen/ScoreScreenNew.ets`
现代化得分界面。

```typescript
// 功能：
// - 动画显示分数
// - 击杀统计（按坦克类型）
// - 返回主页/下一关按钮
```

#### `game/src/main/ets/components/MissionBriefing.ets`
任务简报组件（预留，未集成到游戏场景）。

---

## 二、修改的文件

### 1. `game/src/main/ets/actors/tank/Tank.ets`

**修改内容：降低坦克移动速度**

```typescript
// 修改前
private minimumDrivePeriod: number = 40;
this.setSpeed(Resources.TILE_WIDTH/4);

// 修改后
private minimumDrivePeriod: number = 80;
this.setSpeed(Resources.TILE_WIDTH/6);
```

---

### 2. `game/src/main/ets/actors/tank/PlayerTank.ets`

**修改1：降低初始速度**
```typescript
// 修改前
this.setSpeed(Resources.TILE_WIDTH/4);

// 修改后
this.setSpeed(Resources.TILE_WIDTH/6);
```

**修改2：修复按键释放导致的漂移问题**
```typescript
// 修改前 - 有2秒延迟才停止移动
keyReleased(gameAction: number) {
  if(!this.isKeyRelease){
    this.keyPressTimerId = setInterval(async () => {
      this.setDirection(BattleField.NONE);
      clearInterval(this.keyPressTimerId);
      this.isKeyRelease = true;
    }, 2000)
  }
}

// 修改后 - 立即停止移动
keyReleased(gameAction: number) {
  if (gameAction == KeyCode.KEYCODE_DPAD_UP && this.getDirection() == BattleField.NORTH) {
    this.setDirection(BattleField.NONE);
  } else if (gameAction == KeyCode.KEYCODE_DPAD_RIGHT && this.getDirection() == BattleField.EAST) {
    this.setDirection(BattleField.NONE);
  } else if (gameAction == KeyCode.KEYCODE_DPAD_LEFT && this.getDirection() == BattleField.WEST) {
    this.setDirection(BattleField.NONE);
  } else if (gameAction == KeyCode.KEYCODE_DPAD_DOWN && this.getDirection() == BattleField.SOUTH) {
    this.setDirection(BattleField.NONE);
  } else if (gameAction == KeyCode.KEYCODE_DPAD_CENTER) {
    this.setShooting(false);
  }
}
```

---

### 3. `game/src/main/ets/actors/Tanks.ets`

**修改内容：降低默认速度**
```typescript
// 修改前
public static DEFAULT_SPEED: number = Resources.TILE_WIDTH / 4;

// 修改后
public static DEFAULT_SPEED: number = Resources.TILE_WIDTH / 6;
```

---

### 4. `game/src/main/ets/actors/BattleField.ets`

**修改内容：添加注释说明碰撞检测逻辑**
```typescript
// containsImpassableArea 方法中
// 水块(负数动画瓦片)、砖墙、混凝土墙都不能通过
if ((cell < 0) || (cell == this.BRICK_WALL) || (cell == this.CONCRETE_WALL)) {
  return true;
}
```

---

### 5. `game/src/main/resources/base/profile/main_pages.json`

**修改内容：添加新页面路由**
```json
{
  "src": [
    "screen/StartScreen",
    "screen/StartScreenNew",      // 新增
    "screen/SplashScreen",
    "screen/StageScreen",
    "screen/ScoreScreen",
    "screen/ScoreScreenNew",      // 新增
    "screen/GameScene",
    "screen/GameSceneNew",        // 新增
    "screen/MissionSelectScreen"  // 新增
  ]
}
```

---

## 三、关键修复记录

### 1. MissionFactory 静态方法中 this 引用问题
```typescript
// 修改前 - ArkTS 不支持静态方法中使用 this
return this.createClassicMission(level);

// 修改后
return MissionFactory.createClassicMission(level);
```

### 2. SupplyTruck 与 Sprite 父类属性冲突
```typescript
// 修改前 - speed 与父类 Sprite 的私有属性冲突
private speed: number = Resources.TILE_WIDTH / 8;

// 修改后
private truckSpeed: number = Resources.TILE_WIDTH / 8;
```

### 3. Highland 类型比较错误
```typescript
// 修改前 - 状态已经改变后再比较会出错
this.status = HighlandStatus.CONTESTED;
if (this.status === HighlandStatus.CAPTURED) { ... }

// 修改后 - 先保存状态再修改
const wasCaptured = this.status === HighlandStatus.CAPTURED;
this.status = HighlandStatus.CONTESTED;
if (wasCaptured) { ... }
```

### 4. GameSceneNew 索引访问问题
```typescript
// 修改前 - ArkTS 不支持对象索引访问
ForEach(objectives, (obj: Object) => {
  Text(obj['description'])
})

// 修改后 - 使用正确的类型
ForEach(objectives, (obj: MissionObjective) => {
  Text(obj.description)
})
```

### 5. 任务完成判断逻辑修复
```typescript
// Mission.checkMissionStatus() 修改
// 1. DEFEND_BASE 不参与完成判断（只是持续性目标）
// 2. 确保至少有一个主要目标才能标记完成
private checkMissionStatus(): void {
  let allCompleted = true;
  let hasMainObjective = false;
  
  for (let obj of this.objectives) {
    if (obj.status === MissionStatus.FAILED) {
      this.isFailed = true;
      return;
    }
    if (obj.type === MissionType.DEFEND_BASE) {
      continue;  // 跳过 DEFEND_BASE
    }
    hasMainObjective = true;
    if (obj.status !== MissionStatus.COMPLETED) {
      allCompleted = false;
    }
  }
  this.isCompleted = hasMainObjective && allCompleted;
}
```

### 6. 防止任务重复完成
```typescript
// GameSceneNew.missionComplete() 修改
missionComplete() {
  if (this.isGameover) return;  // 防止重复调用
  this.isGameover = true;
  // ...
}
```

### 7. 生存任务初始化时间修复
```typescript
// initMission() 中添加
this.survivalStartTime = Date.now();
this.survivalElapsed = 0;

// 防止 survivalStartTime 为 0 时计算出错误的 elapsed 值
```

---

## 四、文件清单

### 新增文件 (9个)
| 文件路径 | 说明 |
|---------|------|
| `game/src/main/ets/mission/Mission.ets` | 任务系统核心类 |
| `game/src/main/ets/mission/MissionFactory.ets` | 任务工厂 |
| `game/src/main/ets/actors/actor/SupplyTruck.ets` | 补给车 |
| `game/src/main/ets/actors/actor/DecryptPoint.ets` | 破译点 |
| `game/src/main/ets/actors/actor/Highland.ets` | 高地 |
| `game/src/main/ets/screen/StartScreenNew.ets` | 新开始界面 |
| `game/src/main/ets/screen/MissionSelectScreen.ets` | 任务选择界面 |
| `game/src/main/ets/screen/GameSceneNew.ets` | 新游戏场景 |
| `game/src/main/ets/screen/ScoreScreenNew.ets` | 新得分界面 |
| `game/src/main/ets/components/MissionBriefing.ets` | 任务简报组件 |

### 修改文件 (5个)
| 文件路径 | 修改内容 |
|---------|---------|
| `game/src/main/ets/actors/tank/Tank.ets` | 降低移动速度和间隔 |
| `game/src/main/ets/actors/tank/PlayerTank.ets` | 修复漂移问题 |
| `game/src/main/ets/actors/Tanks.ets` | 降低默认速度 |
| `game/src/main/ets/actors/BattleField.ets` | 添加注释 |
| `game/src/main/resources/base/profile/main_pages.json` | 添加新页面路由 |

---

## 六、v2.1 Bug修复更新 (2025年12月20日)

### 1. 经典模式击杀计数修复

**问题**: 经典模式击败敌人后不计数

**原因**: `EnemyTank.explode()` 只更新 `GameScene` 的静态变量，未更新 `GameSceneNew`

**修复文件**: `game/src/main/ets/actors/tank/EnemyTank.ets`

```typescript
// 修改前
GameScene.enemyTankRemains--;
GameScene.canPutPowerup = true;
GameScene.enemyTanksCount[this.getType()]++;

// 修改后 - 同时更新两个场景
GameScene.enemyTankRemains--;
GameSceneNew.enemyTankRemains--;
GameScene.canPutPowerup = true;
GameSceneNew.canPutPowerup = true;
const tankType = this.getType();
GameScene.enemyTanksCount[tankType]++;
GameSceneNew.enemyTanksCount[tankType]++;
```

### 2. 游戏帧率优化

**问题**: 游戏画面卡顿，帧率过低

**原因**: 游戏循环间隔设置为 200ms（约5fps）

**修复文件**: `game/src/main/ets/screen/GameSceneNew.ets`

```typescript
// 修改前
setInterval(async () => { this.run(); }, 200);

// 修改后 - 约30fps
setInterval(async () => { this.run(); }, 33);
```

### 3. 坦克速度平衡调整

**问题**: 玩家坦克移动过慢，敌人坦克过快

**修复文件**: 
- `game/src/main/ets/actors/tank/Tank.ets`
- `game/src/main/ets/actors/tank/EnemyTank.ets`
- `game/src/main/ets/actors/tank/PlayerTank.ets`
- `game/src/main/ets/actors/Tanks.ets`

```typescript
// Tank.ets - 降低移动间隔提高流畅度
private minimumDrivePeriod: number = 40; // 原80

// EnemyTank.ets - 降低敌人速度
case Tanks.TYPE_SIMPLE:
case Tanks.TYPE_SMART:
  this.setSpeed(Resources.TILE_WIDTH / 10); // 原 /6
case Tanks.TYPE_FAST:
  this.setSpeed(Resources.TILE_WIDTH / 5);  // 原 /2
case Tanks.TYPE_HEAVY:
  this.setSpeed(Resources.TILE_WIDTH / 12); // 原 /6

// PlayerTank.ets - 提高玩家速度
this.setSpeed(Resources.TILE_WIDTH / 4); // 原 /6

// Tanks.ets - 提高默认速度
public static DEFAULT_SPEED: number = Resources.TILE_WIDTH / 4; // 原 /6
```

### 4. 补给车地形碰撞修复

**问题**: 护送任务中补给车漂移、不受地形约束

**修复文件**: `game/src/main/ets/actors/actor/SupplyTruck.ets`

```typescript
// 修改后 - 添加地形碰撞检测
tick(): void {
  // ... 移动计算 ...
  
  // 检查地形碰撞
  let canMove = true;
  if (this.battleField) {
    const newX = this.getX() + moveX;
    const newY = this.getY() + moveY;
    if (this.battleField.containsImpassableArea(newX, newY, this.getWidth(), this.getHeight())) {
      canMove = false;
      // 尝试绕过障碍物 - 跳到下一个路径点
      if (this.currentWaypointIndex < this.waypoints.length - 2) {
        this.currentWaypointIndex++;
      }
    }
  }
  
  if (canMove) {
    this.move(moveX, moveY);
  }
}
```

### 5. 高地双进度条修复

**问题**: 占领高地时显示两个进度条

**修复文件**: `game/src/main/ets/actors/actor/Highland.ets`

```typescript
// 修改后 - 根据状态只显示一个进度条
paint(g: CanvasRenderingContext2D): void {
  // 占领中或争夺中显示占领进度条
  if (this.status === HighlandStatus.CAPTURING || this.status === HighlandStatus.CONTESTED) {
    // 绘制占领进度条
  } else if (this.status === HighlandStatus.CAPTURED) {
    // 已占领时只显示坚守时间进度条
    // 并显示坚守时间文字
    g.fillText(`${this.holdTime}/${this.requiredHoldTime}s`, centerX, y - 16);
  }
}
```

### 6. 修复文件汇总

| 文件路径 | 修复内容 |
|---------|---------|
| `game/src/main/ets/actors/tank/EnemyTank.ets` | 击杀计数、敌人速度 |
| `game/src/main/ets/actors/tank/Tank.ets` | 移动间隔优化 |
| `game/src/main/ets/actors/tank/PlayerTank.ets` | 玩家速度提升 |
| `game/src/main/ets/actors/Tanks.ets` | 默认速度调整 |
| `game/src/main/ets/screen/GameSceneNew.ets` | 帧率优化 |
| `game/src/main/ets/actors/actor/SupplyTruck.ets` | 地形碰撞检测 |
| `game/src/main/ets/actors/actor/Highland.ets` | 进度条显示修复 |

---

## 八、v2.2 性能与音效修复 (2025年12月20日)

### 1. 音效设置修复

**问题**: 关闭音效后仍有声音，退出关卡后音效继续播放

**修复**:
- `StartScreenNew.ets`: 初始化时从 `Resources.isPlayingSound` 读取音效状态
- `GameSceneNew.ets`: 退出时设置 `Resources.isPlayingSound = false`
- 添加 `aboutToDisappear` 生命周期清理定时器

### 2. 游戏性能优化

**问题**: 游戏运行卡顿

**修复**: 将游戏循环间隔从 33ms 调整为 50ms（约20fps），减少CPU负载

```typescript
// 修改前
setInterval(async () => { this.run(); }, 33);

// 修改后
setInterval(async () => { this.run(); }, 50);
```

### 3. 删除补给车地形碰撞

**问题**: 补给车地形碰撞导致卡顿

**修复**: 移除 `SupplyTruck.tick()` 中的地形碰撞检测代码

### 4. 定时器清理优化

**修复**: 在 `missionComplete`、`handleGameOver` 和 `aboutToDisappear` 中正确清理定时器，防止内存泄漏

---

## 九、v2.3 任务进度显示修复 (2025年12月20日)

### 1. 经典模式击杀计数显示修复

**问题**: 经典模式击败敌人后进度不显示

**原因**: ArkUI ForEach 组件在数组引用不变时不会重新渲染

**修复**:
- 添加 `@State killedEnemyCount` 状态变量直接跟踪击杀数
- 经典模式使用独立的 Row 组件显示进度，不依赖 ForEach
- `Mission.updateObjectiveProgress()` 改为创建新对象替换数组元素

```typescript
// GameSceneNew.ets - 新增状态变量
@State private killedEnemyCount: number = 0;

// MissionObjectivePanel - 经典模式直接显示
if (this.missionType === 'classic') {
  Row() {
    Text('🎯 ')
    Text('消灭敌方坦克')
    Text(`${this.killedEnemyCount}/20`)
  }
}
```

### 2. 生存模式进度显示修复

**问题**: 生存模式上方进度始终显示 0/120

**修复**: 生存模式使用独立的 Row 组件直接显示 `survivalElapsed` 状态变量

```typescript
// MissionObjectivePanel - 生存模式直接显示
if (this.missionType === 'survival') {
  Row() {
    Text('⏱️ ')
    Text('坚持生存')
    Text(`${this.survivalElapsed}/120秒`)
  }
}
```

### 3. 游戏帧率进一步优化

**修复**: 将游戏循环间隔从 50ms 调整为 40ms（约25fps），在流畅度和性能之间取得更好平衡

```typescript
setInterval(async () => { this.run(); }, 40); // ~25fps
```

### 4. Mission 类进度更新优化

**修复**: `updateObjectiveProgress` 方法改为创建新对象替换数组元素，确保 ArkUI 能检测到变化

```typescript
// 修改前 - 直接修改对象属性
obj.progress = Math.min(progress, obj.target);

// 修改后 - 创建新对象替换
this.objectives[i] = {
  type: obj.type,
  description: obj.description,
  progress: Math.min(progress, obj.target),
  // ...其他属性
};
```

---

## 十、v2.4 关卡数据重置修复 (2025年12月20日)

### 问题描述

退出关卡再进入时，游戏数据继承了上一次的状态，包括击杀数、敌人数量等。

### 原因分析

游戏使用了多个静态数组和变量来管理游戏对象（坦克、子弹、爆炸等），这些静态数据在退出关卡后不会自动清除，导致再次进入时数据累积。

### 修复内容

1. **GameSceneNew.aboutToAppear()** - 重置静态变量
```typescript
aboutToAppear() {
  // 重置静态变量，确保每次进入关卡都是新开始
  GameSceneNew.enemyTankRemains = GameSceneNew.TOTAL_ENEMY_TANKS;
  GameSceneNew.canPutPowerup = false;
  GameSceneNew.enemyTanksCount = [0, 0, 0, 0];
}
```

2. **GameSceneNew.initScene()** - 重置 LayerManager
```typescript
// 重置 LayerManager
this.layerManager = new LayerManager();
```

3. **Tanks.create()** - 清空数组后再创建
```typescript
public static create() {
  Tanks.TANKS = []; // 清空现有数组
  // ... 创建新坦克
}
```

4. **Bullets.create()** - 清空数组后再创建
```typescript
public static create() {
  Bullets.BULLETS = []; // 清空现有数组
  // ... 创建新子弹
}
```

5. **Explosions.create()** - 清空数组后再创建
```typescript
public static create() {
  Explosions.EXPLOSIONS = []; // 清空现有数组
  // ... 创建新爆炸效果
}
```

6. **Scores.create()** - 清空数组后再创建
```typescript
public static create() {
  Scores.SCORES = []; // 清空现有数组
  // ... 创建新分数显示
}
```

7. **Powerups.create()** - 清空数组后再创建
```typescript
public static create() {
  Powerups.POWERUPS = []; // 清空现有数组
  // ... 创建新道具
}
```

### 修改文件列表

| 文件路径 | 修改内容 |
|---------|---------|
| `game/src/main/ets/screen/GameSceneNew.ets` | aboutToAppear 重置静态变量，initScene 重置 LayerManager |
| `game/src/main/ets/actors/Tanks.ets` | create() 清空数组 |
| `game/src/main/ets/actors/Bullets.ets` | create() 清空数组 |
| `game/src/main/ets/actors/Explosions.ets` | create() 清空数组 |
| `game/src/main/ets/actors/Scores.ets` | create() 清空数组 |
| `game/src/main/ets/actors/Powerups.ets` | create() 清空数组 |

---

## 十一、v2.5 控制与导航修复 (2025年12月21日)

### 1. 坦克停不下来问题

**问题**: 使用4862键控制时，松开按键后坦克不停止

**原因**: KeyUp 事件中按键映射错误，`KEYCODE_2` 错误映射到 `DPAD_UP`，`KEYCODE_8` 错误映射到 `DPAD_DOWN`

**修复**: 修正 handleKeyEvent 中 KeyUp 的按键映射
```typescript
// 修复前（错误）
case KeyCode.KEYCODE_2: gameAction = KeyCode.KEYCODE_DPAD_UP;
case KeyCode.KEYCODE_8: gameAction = KeyCode.KEYCODE_DPAD_DOWN;

// 修复后（正确）
case KeyCode.KEYCODE_2: gameAction = KeyCode.KEYCODE_DPAD_DOWN;
case KeyCode.KEYCODE_8: gameAction = KeyCode.KEYCODE_DPAD_UP;
```

### 2. 页面导航问题

**问题**: 退出后反复弹出结算界面，点击下一关/返回主菜单没反应

**原因**: 使用 `router.pushUrl` 导致页面堆栈累积

**修复**: 所有页面跳转改用 `router.replaceUrl`
- `missionComplete()` → `replaceUrl`
- `handleGameOver()` → `replaceUrl`（并移除 setTimeout）
- `ScoreScreenNew` 按钮 → `replaceUrl`

### 3. 游戏性能优化

**修复**: 将游戏循环间隔从 40ms 调整为 60ms（约16fps），减少 CPU 负载

### 修改文件

| 文件路径 | 修改内容 |
|---------|---------|
| `game/src/main/ets/screen/GameSceneNew.ets` | 修复按键映射、页面导航、帧率 |
| `game/src/main/ets/screen/ScoreScreenNew.ets` | 修复页面导航 |

---

## 十二、版本信息

- **原始版本**: v1.0 经典版
- **v2.0版本**: 多元任务版
- **v2.1版本**: Bug修复版
- **v2.2版本**: 性能与音效修复版
- **v2.3版本**: 任务进度显示修复版
- **v2.4版本**: 关卡数据重置修复版
- **v2.5版本**: 控制与导航修复版 (2025年12月21日)
