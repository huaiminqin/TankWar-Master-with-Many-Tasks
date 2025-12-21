/**
 * 高地 - 限时占领目标
 */
import { Sprite } from "@ohos/core";
import Resources from "../../Resources";
import { Actor } from "../Actor";
import { BattleField } from "../BattleField";
import { PlayerTank } from "../tank/PlayerTank";
import { EnemyTank } from "../tank/EnemyTank";
import { Tanks } from "../Tanks";

export enum HighlandStatus {
  NEUTRAL = 0,      // 中立
  CAPTURING = 1,    // 正在占领
  CAPTURED = 2,     // 已占领
  CONTESTED = 3     // 争夺中
}

export class Highland extends Sprite implements Actor {
  private battleField: BattleField | null = null;
  private status: HighlandStatus = HighlandStatus.NEUTRAL;
  private captureProgress: number = 0; // 0-100
  private holdTime: number = 0; // 已坚守时间（秒）
  private requiredHoldTime: number = 30; // 需要坚守30秒
  private captureStartTime: number = 0;
  private holdStartTime: number = 0;
  
  private playerInZone: boolean = false;
  private enemyInZone: boolean = false;
  
  private blinkTimer: number = 0;
  private captureZoneRadius: number = Resources.TILE_WIDTH * 1.5;

  constructor() {
    let bonus: ImageBitmap = Resources.getImage(Resources.BONUS);
    super(bonus, bonus.width / 11, bonus.height, Resources.TILE_WIDTH * 2, Resources.TILE_WIDTH * 2);
    super.setBorder(Resources.SHOW_BORDER);
    this.setOffset(Resources.BATTLE_FIELD_X, Resources.BATTLE_FIELD_Y);
    this.setFrame(6); // 使用炸弹图标代表高地
    this.setVisible(false);
  }

  setBattleField(field: BattleField): void {
    this.battleField = field;
  }

  getBattleField(): BattleField | null {
    return this.battleField;
  }

  initHighland(x: number, y: number): void {
    this.setPosition(x, y);
    this.status = HighlandStatus.NEUTRAL;
    this.captureProgress = 0;
    this.holdTime = 0;
    this.playerInZone = false;
    this.enemyInZone = false;
    this.setVisible(true);
  }

  tick(): void {
    if (!this.isVisible()) {
      return;
    }

    // 闪烁效果根据状态变化
    this.blinkTimer++;
    if (this.blinkTimer > 3) {
      this.blinkTimer = 0;
      this.updateVisual();
    }

    // 更新坚守时间 - 只有玩家在区域内且已占领时才累计
    if (this.status === HighlandStatus.CAPTURED && this.holdStartTime > 0 && this.playerInZone && !this.enemyInZone) {
      this.holdTime = Math.floor((Date.now() - this.holdStartTime) / 1000);
    }
  }

  private updateVisual(): void {
    switch (this.status) {
      case HighlandStatus.NEUTRAL:
        this.setFrame(6);
        break;
      case HighlandStatus.CAPTURING:
        // 闪烁效果
        this.setFrame(this.blinkTimer % 2 === 0 ? 6 : 10);
        break;
      case HighlandStatus.CAPTURED:
        this.setFrame(8); // 星星表示已占领
        break;
      case HighlandStatus.CONTESTED:
        this.setFrame(7); // 炸弹表示争夺中
        break;
    }
  }

  // 检查占领状态
  checkCapture(player: PlayerTank): void {
    if (!this.isVisible()) {
      return;
    }

    // 检查玩家是否在区域内
    this.playerInZone = this.isInCaptureZone(player.getX(), player.getY());
    
    // 检查是否有敌人在区域内
    this.enemyInZone = false;
    for (let i = 1; i < Tanks.TANKS.length; i++) {
      const tank = Tanks.TANKS[i];
      if (tank.isVisible() && this.isInCaptureZone(tank.getX(), tank.getY())) {
        this.enemyInZone = true;
        break;
      }
    }

    const now = Date.now();

    // 更新状态
    if (this.playerInZone && this.enemyInZone) {
      // 双方都在，争夺状态，暂停坚守计时
      this.status = HighlandStatus.CONTESTED;
      // 争夺时进度缓慢下降
      this.captureProgress = Math.max(0, this.captureProgress - 1);
    } else if (this.playerInZone && !this.enemyInZone) {
      if (this.status === HighlandStatus.CAPTURED) {
        // 已占领，继续坚守 - 更新坚守开始时间以累计时间
        if (this.holdStartTime === 0) {
          // 重新开始计时（从已累计的时间继续）
          this.holdStartTime = now - this.holdTime * 1000;
        }
      } else {
        // 玩家正在占领
        this.status = HighlandStatus.CAPTURING;
        if (this.captureStartTime === 0) {
          this.captureStartTime = now;
        }
        // 每100ms增加1%进度
        const elapsed = now - this.captureStartTime;
        this.captureProgress = Math.min(100, Math.floor(elapsed / 100));

        if (this.captureProgress >= 100) {
          this.status = HighlandStatus.CAPTURED;
          this.holdStartTime = now;
          this.holdTime = 0;
          if (Resources.isPlayingSound) {
            Resources.playSound(Resources.SCORE_SOUND);
          }
        }
      }
    } else if (!this.playerInZone) {
      // 玩家离开
      if (this.status === HighlandStatus.CAPTURING) {
        // 占领中离开，进度下降
        this.captureProgress = Math.max(0, this.captureProgress - 2);
        if (this.captureProgress === 0) {
          this.status = HighlandStatus.NEUTRAL;
          this.captureStartTime = 0;
        }
      } else if (this.status === HighlandStatus.CAPTURED) {
        // 已占领但玩家离开，暂停坚守计时（保留已累计的时间）
        this.holdStartTime = 0; // 暂停计时，但保留 holdTime
        // 进度缓慢下降
        this.captureProgress = Math.max(0, this.captureProgress - 0.5);
        if (this.captureProgress < 30) {
          // 进度太低，失去控制
          this.status = HighlandStatus.NEUTRAL;
          this.holdTime = 0;
          this.captureStartTime = 0;
        }
      }
    }
  }

  private isInCaptureZone(x: number, y: number): boolean {
    const centerX = this.getX() + this.getWidth() / 2;
    const centerY = this.getY() + this.getHeight() / 2;
    const dx = x + Resources.TILE_WIDTH / 2 - centerX;
    const dy = y + Resources.TILE_WIDTH / 2 - centerY;
    return Math.sqrt(dx * dx + dy * dy) <= this.captureZoneRadius;
  }

  getStatus(): HighlandStatus {
    return this.status;
  }

  getCaptureProgress(): number {
    return this.captureProgress;
  }

  getHoldTime(): number {
    return this.holdTime;
  }

  getRequiredHoldTime(): number {
    return this.requiredHoldTime;
  }

  isFullyCaptured(): boolean {
    return this.status === HighlandStatus.CAPTURED && this.holdTime >= this.requiredHoldTime;
  }

  getPlayerInZone(): boolean {
    return this.playerInZone;
  }

  // 随机生成位置
  generateRandomPosition(battleField: BattleField): void {
    const xTiles = battleField.getXTiles();
    const yTiles = battleField.getYTiles();
    
    // 放在战场中上部
    let x = (2 + Math.floor(Math.random() * (xTiles - 4))) * Resources.TILE_WIDTH;
    let y = (2 + Math.floor(Math.random() * Math.floor(yTiles / 2))) * Resources.TILE_WIDTH;
    
    this.initHighland(x, y);
  }

  // 自定义绘制高地
  paint(g: CanvasRenderingContext2D): void {
    if (!this.isVisible()) return;

    const x = this.getX() + this.getOffsetX();
    const y = this.getY() + this.getOffsetY();
    const w = this.getWidth();
    const h = this.getHeight();
    const centerX = x + w / 2;
    const centerY = y + h / 2;

    // 绘制占领区域圆圈
    g.strokeStyle = this.getStatusColor();
    g.lineWidth = 2;
    g.setLineDash([5, 5]);
    g.beginPath();
    g.arc(centerX, centerY, this.captureZoneRadius, 0, Math.PI * 2);
    g.stroke();
    g.setLineDash([]);

    // 绘制高地山形图标
    g.fillStyle = this.getStatusColor();
    g.beginPath();
    g.moveTo(x + w * 0.1, y + h * 0.8);
    g.lineTo(x + w * 0.35, y + h * 0.3);
    g.lineTo(x + w * 0.5, y + h * 0.5);
    g.lineTo(x + w * 0.65, y + h * 0.2);
    g.lineTo(x + w * 0.9, y + h * 0.8);
    g.closePath();
    g.fill();

    // 绘制山顶旗帜
    if (this.status === HighlandStatus.CAPTURED) {
      g.fillStyle = '#4caf50';
      g.fillRect(x + w * 0.62, y + h * 0.1, 3, h * 0.15);
      g.fillStyle = '#f44336';
      g.beginPath();
      g.moveTo(x + w * 0.65, y + h * 0.1);
      g.lineTo(x + w * 0.85, y + h * 0.15);
      g.lineTo(x + w * 0.65, y + h * 0.2);
      g.closePath();
      g.fill();
    }

    // 绘制占领进度条（仅在占领中或争夺中显示）
    if (this.status === HighlandStatus.CAPTURING || this.status === HighlandStatus.CONTESTED) {
      const progressBarWidth = w * 0.8;
      const progressBarHeight = 6;

      g.fillStyle = '#333333';
      g.fillRect(x + w * 0.1, y - 12, progressBarWidth, progressBarHeight);

      g.fillStyle = this.status === HighlandStatus.CONTESTED ? '#ff9800' : '#4fc3f7';
      g.fillRect(x + w * 0.1, y - 12, progressBarWidth * (this.captureProgress / 100), progressBarHeight);
    } else if (this.status === HighlandStatus.CAPTURED) {
      // 已占领时只显示坚守时间进度条
      const holdProgressWidth = w * 0.8;
      const holdProgressHeight = 6;

      g.fillStyle = '#333333';
      g.fillRect(x + w * 0.1, y - 12, holdProgressWidth, holdProgressHeight);

      g.fillStyle = '#4caf50';
      g.fillRect(x + w * 0.1, y - 12, holdProgressWidth * Math.min(1, this.holdTime / this.requiredHoldTime), holdProgressHeight);
      
      // 显示坚守时间文字
      g.fillStyle = '#ffffff';
      g.font = '10px sans-serif';
      g.textAlign = 'center';
      g.fillText(`${this.holdTime}/${this.requiredHoldTime}s`, centerX, y - 16);
    }
  }

  private getStatusColor(): string {
    switch (this.status) {
      case HighlandStatus.NEUTRAL:
        return '#9e9e9e';
      case HighlandStatus.CAPTURING:
        return '#2196f3';
      case HighlandStatus.CAPTURED:
        return '#4caf50';
      case HighlandStatus.CONTESTED:
        return '#ff9800';
      default:
        return '#9e9e9e';
    }
  }
}
