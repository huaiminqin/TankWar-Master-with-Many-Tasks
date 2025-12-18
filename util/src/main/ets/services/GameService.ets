// 游戏服务 - 核心逻辑
import {
  Direction, MissionType, MissionStatus, GameStatus, TankType, TileType,
  Position, Tank, Bullet, Mission, GameConfig
} from '../models/GameModels';

export class GameService {
  // 生成唯一ID
  static generateId(): string {
    return Date.now().toString(36) + Math.random().toString(36).substr(2);
  }

  // 创建玩家坦克
  static createPlayerTank(): Tank {
    return {
      id: 'player',
      type: TankType.PLAYER,
      position: { x: 7, y: 13 },
      direction: Direction.UP,
      health: 100,
      maxHealth: 100,
      speed: GameConfig.PLAYER_SPEED,
      isAlive: true
    };
  }

  // 创建敌方坦克
  static createEnemyTank(x: number, y: number): Tank {
    return {
      id: this.generateId(),
      type: TankType.ENEMY,
      position: { x, y },
      direction: Direction.DOWN,
      health: 50,
      maxHealth: 50,
      speed: GameConfig.ENEMY_SPEED,
      isAlive: true
    };
  }

  // 创建补给车
  static createSupplyTruck(x: number, y: number): Tank {
    return {
      id: 'supply',
      type: TankType.SUPPLY,
      position: { x, y },
      direction: Direction.UP,
      health: 80,
      maxHealth: 80,
      speed: 1,
      isAlive: true
    };
  }

  // 创建子弹
  static createBullet(tank: Tank): Bullet {
    let bulletPos: Position = { ...tank.position };
    switch (tank.direction) {
      case Direction.UP: bulletPos.y -= 1; break;
      case Direction.DOWN: bulletPos.y += 1; break;
      case Direction.LEFT: bulletPos.x -= 1; break;
      case Direction.RIGHT: bulletPos.x += 1; break;
    }
    return {
      id: this.generateId(),
      ownerId: tank.id,
      position: bulletPos,
      direction: tank.direction,
      speed: GameConfig.BULLET_SPEED,
      isActive: true
    };
  }

  // 生成任务列表
  static generateMissions(level: number): Mission[] {
    const missions: Mission[] = [];

    // 根据关卡生成不同任务组合
    if (level === 1) {
      missions.push({
        id: 'm1',
        type: MissionType.ESCORT,
        title: '护送补给车',
        description: '保护补给车安全抵达基地',
        status: MissionStatus.IN_PROGRESS,
        progress: 0,
        maxProgress: 100,
        failCondition: '补给车被摧毁则任务失败',
        targetPosition: { x: 7, y: 1 }
      });
    } else if (level === 2) {
      missions.push({
        id: 'm2',
        type: MissionType.DECRYPT,
        title: '破译敌方密码',
        description: '在破译点静止10秒完成破译',
        status: MissionStatus.IN_PROGRESS,
        progress: 0,
        maxProgress: GameConfig.DECRYPT_TIME,
        timeLimit: 60,
        remainingTime: 60,
        failCondition: '超时或玩家被击毁则失败',
        targetPosition: { x: 3, y: 3 }
      });
    } else if (level === 3) {
      missions.push({
        id: 'm3',
        type: MissionType.CAPTURE,
        title: '限时占领高地',
        description: '在30秒内占领并守住高地15秒',
        status: MissionStatus.IN_PROGRESS,
        progress: 0,
        maxProgress: GameConfig.CAPTURE_TIME,
        timeLimit: 45,
        remainingTime: 45,
        failCondition: '超时或被敌军击退则失败',
        targetPosition: { x: 7, y: 5 }
      });
    } else {
      missions.push({
        id: 'm4',
        type: MissionType.DESTROY,
        title: '歼灭敌军',
        description: '消灭所有敌方坦克',
        status: MissionStatus.IN_PROGRESS,
        progress: 0,
        maxProgress: 5,
        failCondition: '基地被摧毁则失败'
      });
    }

    return missions;
  }


  // 生成地图
  static generateMap(level: number): number[][] {
    const size = GameConfig.GRID_SIZE;
    const map: number[][] = [];

    // 初始化空地图
    for (let y = 0; y < size; y++) {
      map[y] = [];
      for (let x = 0; x < size; x++) {
        map[y][x] = TileType.EMPTY;
      }
    }

    // 添加边界墙
    for (let i = 0; i < size; i++) {
      map[0][i] = TileType.WALL;
      map[size - 1][i] = TileType.WALL;
      map[i][0] = TileType.WALL;
      map[i][size - 1] = TileType.WALL;
    }

    // 根据关卡添加特殊地形
    if (level === 1) {
      // 护送任务 - 添加路障
      map[5][3] = TileType.WALL;
      map[5][4] = TileType.WALL;
      map[5][10] = TileType.WALL;
      map[5][11] = TileType.WALL;
      map[9][5] = TileType.WALL;
      map[9][6] = TileType.WALL;
      map[9][8] = TileType.WALL;
      map[9][9] = TileType.WALL;
      // 基地位置
      map[1][7] = TileType.BASE;
    } else if (level === 2) {
      // 破译任务 - 添加破译点和掩体
      map[3][3] = TileType.DECRYPT_POINT;
      map[2][2] = TileType.WALL;
      map[2][4] = TileType.WALL;
      map[4][2] = TileType.WALL;
      map[4][4] = TileType.WALL;
      map[6][6] = TileType.GRASS;
      map[6][7] = TileType.GRASS;
      map[6][8] = TileType.GRASS;
    } else if (level === 3) {
      // 占领任务 - 添加高地
      map[5][6] = TileType.HIGHLAND;
      map[5][7] = TileType.HIGHLAND;
      map[5][8] = TileType.HIGHLAND;
      map[6][6] = TileType.HIGHLAND;
      map[6][7] = TileType.HIGHLAND;
      map[6][8] = TileType.HIGHLAND;
      map[4][5] = TileType.WALL;
      map[4][9] = TileType.WALL;
      map[7][5] = TileType.WALL;
      map[7][9] = TileType.WALL;
    } else {
      // 歼灭任务 - 复杂地形
      map[3][3] = TileType.WALL;
      map[3][11] = TileType.WALL;
      map[7][5] = TileType.WATER;
      map[7][6] = TileType.WATER;
      map[7][8] = TileType.WATER;
      map[7][9] = TileType.WATER;
      map[11][3] = TileType.WALL;
      map[11][11] = TileType.WALL;
      map[13][7] = TileType.BASE;
    }

    return map;
  }

  // 检查位置是否可通行
  static isPassable(map: number[][], x: number, y: number): boolean {
    if (x < 0 || x >= GameConfig.GRID_SIZE || y < 0 || y >= GameConfig.GRID_SIZE) {
      return false;
    }
    const tile = map[y][x];
    return tile !== TileType.WALL && tile !== TileType.WATER;
  }

  // 检查碰撞
  static checkCollision(pos1: Position, pos2: Position): boolean {
    return Math.abs(pos1.x - pos2.x) < 1 && Math.abs(pos1.y - pos2.y) < 1;
  }

  // 移动坦克
  static moveTank(tank: Tank, direction: Direction, map: number[][]): Tank {
    const newTank = { ...tank, direction };
    let newX = tank.position.x;
    let newY = tank.position.y;

    switch (direction) {
      case Direction.UP: newY -= 0.5; break;
      case Direction.DOWN: newY += 0.5; break;
      case Direction.LEFT: newX -= 0.5; break;
      case Direction.RIGHT: newX += 0.5; break;
    }

    if (this.isPassable(map, Math.floor(newX), Math.floor(newY))) {
      newTank.position = { x: newX, y: newY };
    }

    return newTank;
  }

  // 更新子弹位置
  static updateBullet(bullet: Bullet, map: number[][]): Bullet {
    const newBullet = { ...bullet };
    switch (bullet.direction) {
      case Direction.UP: newBullet.position.y -= bullet.speed * 0.1; break;
      case Direction.DOWN: newBullet.position.y += bullet.speed * 0.1; break;
      case Direction.LEFT: newBullet.position.x -= bullet.speed * 0.1; break;
      case Direction.RIGHT: newBullet.position.x += bullet.speed * 0.1; break;
    }

    // 检查是否撞墙
    const tileX = Math.floor(newBullet.position.x);
    const tileY = Math.floor(newBullet.position.y);
    if (tileX < 0 || tileX >= GameConfig.GRID_SIZE ||
        tileY < 0 || tileY >= GameConfig.GRID_SIZE ||
        map[tileY][tileX] === TileType.WALL) {
      newBullet.isActive = false;
    }

    return newBullet;
  }

  // 获取任务状态颜色
  static getMissionStatusColor(status: MissionStatus): string {
    switch (status) {
      case MissionStatus.COMPLETED: return '#4CAF50';
      case MissionStatus.FAILED: return '#F44336';
      case MissionStatus.IN_PROGRESS: return '#2196F3';
      default: return '#9E9E9E';
    }
  }

  // 获取任务类型图标
  static getMissionTypeIcon(type: MissionType): string {
    switch (type) {
      case MissionType.ESCORT: return '🚚';
      case MissionType.DECRYPT: return '🔐';
      case MissionType.CAPTURE: return '⛰️';
      case MissionType.DESTROY: return '💥';
      default: return '🎯';
    }
  }
}
