/**
 * 补给车 - 护送任务的目标
 */
import { Sprite } from "@ohos/core";
import Resources from "../../Resources";
import { Actor } from "../Actor";
import { BattleField } from "../BattleField";
import { Explosion } from "./Explosion";
import { Explosions } from "../Explosions";
import { Bullet } from "./Bullet";

export class SupplyTruck extends Sprite implements Actor {
  private battleField: BattleField | null = null;
  private health: number = 3;
  private maxHealth: number = 3;
  private truckSpeed: number = Resources.TILE_WIDTH / 8;
  private progress: number = 0; // 0-100 路程进度
  private isDestroyed: boolean = false;
  private isArrived: boolean = false;
  
  // 路径点
  private waypoints: number[][] = [];
  private currentWaypointIndex: number = 0;
  
  private switchImage: boolean = false;
  private moveStartTime: number = 0;
  private movePeriod: number = 100;

  constructor() {
    // 使用玩家坦克图片的一部分作为补给车（绿色）
    let img: ImageBitmap = Resources.getImage(Resources.PLAYER);
    super(img, img.width / 9, img.height / 4, Resources.TILE_WIDTH, Resources.TILE_WIDTH);
    super.setBorder(Resources.SHOW_BORDER);
    this.setOffset(Resources.BATTLE_FIELD_X, Resources.BATTLE_FIELD_Y);
    this.setFrame(0);
    this.setVisible(false);
  }

  setBattleField(field: BattleField): void {
    this.battleField = field;
  }

  getBattleField(): BattleField | null {
    return this.battleField;
  }

  initTruck(): void {
    this.health = this.maxHealth;
    this.progress = 0;
    this.isDestroyed = false;
    this.isArrived = false;
    this.currentWaypointIndex = 0;
    this.setDirection(BattleField.SOUTH);
    this.setVisible(true);
  }

  setWaypoints(points: number[][]): void {
    this.waypoints = points;
    if (points.length > 0) {
      this.setPosition(points[0][0], points[0][1]);
    }
  }

  tick(): void {
    if (!this.isVisible() || this.isDestroyed || this.isArrived) {
      return;
    }

    const tickTime = Date.now();
    if (tickTime - this.moveStartTime < this.movePeriod) {
      return;
    }
    this.moveStartTime = tickTime;

    // 更新动画帧
    this.switchImage = !this.switchImage;
    const offset = this.switchImage ? 0 : 1;
    this.setFrame(this.getDirection() * 9 + offset);

    // 移动到下一个路径点
    if (this.currentWaypointIndex < this.waypoints.length - 1) {
      const targetX = this.waypoints[this.currentWaypointIndex + 1][0];
      const targetY = this.waypoints[this.currentWaypointIndex + 1][1];
      
      const dx = targetX - this.getX();
      const dy = targetY - this.getY();
      
      // 更新方向
      if (Math.abs(dx) > Math.abs(dy)) {
        this.setDirection(dx > 0 ? BattleField.EAST : BattleField.WEST);
      } else {
        this.setDirection(dy > 0 ? BattleField.SOUTH : BattleField.NORTH);
      }

      // 计算移动量
      const moveX = dx !== 0 ? (dx > 0 ? Math.min(this.truckSpeed, dx) : Math.max(-this.truckSpeed, dx)) : 0;
      const moveY = dy !== 0 ? (dy > 0 ? Math.min(this.truckSpeed, dy) : Math.max(-this.truckSpeed, dy)) : 0;
      
      this.move(moveX, moveY);

      // 检查是否到达当前路径点
      if (Math.abs(this.getX() - targetX) < this.truckSpeed && Math.abs(this.getY() - targetY) < this.truckSpeed) {
        this.currentWaypointIndex++;
        this.progress = Math.floor((this.currentWaypointIndex / (this.waypoints.length - 1)) * 100);
      }
    } else {
      // 到达终点
      this.isArrived = true;
      this.progress = 100;
    }
  }

  takeDamage(damage: number = 1): void {
    this.health -= damage;
    if (this.health <= 0) {
      this.explode();
    }
  }

  explode(): void {
    this.isDestroyed = true;
    this.setVisible(false);
    Explosions.explode(this.getX(), this.getY(), Explosion.BIG);
    if (Resources.isPlayingSound) {
      Resources.playSound(Resources.EXPLODE_SOUND);
    }
  }

  getHealth(): number {
    return this.health;
  }

  getMaxHealth(): number {
    return this.maxHealth;
  }

  getProgress(): number {
    return this.progress;
  }

  getIsDestroyed(): boolean {
    return this.isDestroyed;
  }

  getIsArrived(): boolean {
    return this.isArrived;
  }

  // 生成默认路径（从上到下）
  generateDefaultPath(battleField: BattleField): void {
    const xTiles = battleField.getXTiles();
    const yTiles = battleField.getYTiles();
    const startX = Math.floor(xTiles / 2) * Resources.TILE_WIDTH;
    
    this.waypoints = [];
    // 从顶部开始
    this.waypoints.push([startX, 0]);
    // 中间点
    this.waypoints.push([startX, Math.floor(yTiles / 3) * Resources.TILE_WIDTH]);
    this.waypoints.push([Math.floor(xTiles / 4) * Resources.TILE_WIDTH, Math.floor(yTiles / 2) * Resources.TILE_WIDTH]);
    this.waypoints.push([Math.floor(xTiles * 3 / 4) * Resources.TILE_WIDTH, Math.floor(yTiles * 2 / 3) * Resources.TILE_WIDTH]);
    // 终点（基地附近）
    this.waypoints.push([startX, (yTiles - 2) * Resources.TILE_WIDTH]);
    
    if (this.waypoints.length > 0) {
      this.setPosition(this.waypoints[0][0], this.waypoints[0][1]);
    }
  }

  // 自定义绘制卡车图标
  paint(g: CanvasRenderingContext2D): void {
    if (!this.isVisible()) return;

    const x = this.getX() + this.getOffsetX();
    const y = this.getY() + this.getOffsetY();
    const w = this.getWidth();
    const h = this.getHeight();

    // 绘制卡车车身（绿色）
    g.fillStyle = '#2e7d32';
    g.fillRect(x + w * 0.1, y + h * 0.2, w * 0.8, h * 0.5);

    // 绘制车头
    g.fillStyle = '#1b5e20';
    g.fillRect(x + w * 0.2, y + h * 0.1, w * 0.3, h * 0.2);

    // 绘制车轮
    g.fillStyle = '#333333';
    g.beginPath();
    g.arc(x + w * 0.25, y + h * 0.75, w * 0.12, 0, Math.PI * 2);
    g.fill();
    g.beginPath();
    g.arc(x + w * 0.75, y + h * 0.75, w * 0.12, 0, Math.PI * 2);
    g.fill();

    // 绘制红十字标志
    g.fillStyle = '#ff0000';
    g.fillRect(x + w * 0.45, y + h * 0.3, w * 0.1, h * 0.3);
    g.fillRect(x + w * 0.35, y + h * 0.4, w * 0.3, h * 0.1);

    // 绘制血量条
    const healthBarWidth = w * 0.8;
    const healthBarHeight = 4;
    const healthPercent = this.health / this.maxHealth;

    g.fillStyle = '#333333';
    g.fillRect(x + w * 0.1, y - 8, healthBarWidth, healthBarHeight);

    g.fillStyle = healthPercent > 0.5 ? '#4caf50' : (healthPercent > 0.25 ? '#ff9800' : '#f44336');
    g.fillRect(x + w * 0.1, y - 8, healthBarWidth * healthPercent, healthBarHeight);
  }
}
