// 游戏模型定义

// 方向枚举
export enum Direction {
  UP = 0,
  DOWN = 1,
  LEFT = 2,
  RIGHT = 3
}

// 任务类型枚举
export enum MissionType {
  ESCORT = 'escort',           // 护送补给车
  DECRYPT = 'decrypt',         // 破译密码
  CAPTURE = 'capture',         // 占领高地
  DESTROY = 'destroy'          // 歼灭敌军
}

// 任务状态
export enum MissionStatus {
  PENDING = 'pending',
  IN_PROGRESS = 'in_progress',
  COMPLETED = 'completed',
  FAILED = 'failed'
}

// 游戏状态
export enum GameStatus {
  MENU = 'menu',
  PLAYING = 'playing',
  PAUSED = 'paused',
  VICTORY = 'victory',
  DEFEAT = 'defeat'
}

// 坦克类型
export enum TankType {
  PLAYER = 'player',
  ENEMY = 'enemy',
  SUPPLY = 'supply'  // 补给车
}

// 位置接口
export interface Position {
  x: number;
  y: number;
}

// 坦克接口
export interface Tank {
  id: string;
  type: TankType;
  position: Position;
  direction: Direction;
  health: number;
  maxHealth: number;
  speed: number;
  isAlive: boolean;
}

// 子弹接口
export interface Bullet {
  id: string;
  ownerId: string;
  position: Position;
  direction: Direction;
  speed: number;
  isActive: boolean;
}

// 任务接口
export interface Mission {
  id: string;
  type: MissionType;
  title: string;
  description: string;
  status: MissionStatus;
  progress: number;
  maxProgress: number;
  timeLimit?: number;        // 时间限制（秒）
  remainingTime?: number;    // 剩余时间
  targetPosition?: Position; // 目标位置
  failCondition: string;     // 失败条件描述
}

// 地图块类型
export enum TileType {
  EMPTY = 0,
  WALL = 1,
  WATER = 2,
  GRASS = 3,
  BASE = 4,
  HIGHLAND = 5,    // 高地
  DECRYPT_POINT = 6 // 破译点
}

// 游戏配置
export class GameConfig {
  static readonly GRID_SIZE: number = 15;
  static readonly CELL_SIZE: number = 24;
  static readonly PLAYER_SPEED: number = 2;
  static readonly ENEMY_SPEED: number = 1.5;
  static readonly BULLET_SPEED: number = 4;
  static readonly DECRYPT_TIME: number = 10; // 破译需要10秒
  static readonly CAPTURE_TIME: number = 15; // 占领需要15秒
}
