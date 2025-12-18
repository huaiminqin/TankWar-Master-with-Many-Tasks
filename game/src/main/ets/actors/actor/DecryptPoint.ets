/**
 * 密码破译点 - 玩家需要在此静止10秒完成破译
 */
import { Sprite } from "@ohos/core";
import Resources from "../../Resources";
import { Actor } from "../Actor";
import { BattleField } from "../BattleField";
import { PlayerTank } from "../tank/PlayerTank";

export class DecryptPoint extends Sprite implements Actor {
  private battleField: BattleField | null = null;
  private isDecrypted: boolean = false;
  private decryptProgress: number = 0; // 0-100
  private requiredTime: number = 10000; // 10秒
  private playerInRange: boolean = false;
  private playerStayStartTime: number = 0;
  private lastPlayerX: number = -1;
  private lastPlayerY: number = -1;
  private moveTolerance: number = Resources.TILE_WIDTH / 4; // 允许的微小移动
  
  private blinkTimer: number = 0;
  private showFrame: boolean = true;

  constructor() {
    // 使用bonus图片
    let bonus: ImageBitmap = Resources.getImage(Resources.BONUS);
    super(bonus, bonus.width / 11, bonus.height, Resources.TILE_WIDTH, Resources.TILE_WIDTH);
    super.setBorder(Resources.SHOW_BORDER);
    this.setOffset(Resources.BATTLE_FIELD_X, Resources.BATTLE_FIELD_Y);
    this.setFrame(5); // 使用铲子图标代表通讯站
    this.setVisible(false);
  }

  setBattleField(field: BattleField): void {
    this.battleField = field;
  }

  getBattleField(): BattleField | null {
    return this.battleField;
  }

  initPoint(x: number, y: number): void {
    this.setPosition(x, y);
    this.isDecrypted = false;
    this.decryptProgress = 0;
    this.playerInRange = false;
    this.playerStayStartTime = 0;
    this.setVisible(true);
  }

  tick(): void {
    if (!this.isVisible() || this.isDecrypted) {
      return;
    }

    // 闪烁效果
    this.blinkTimer++;
    if (this.blinkTimer > 5) {
      this.blinkTimer = 0;
      this.showFrame = !this.showFrame;
      if (this.showFrame) {
        this.setFrame(5);
      } else {
        this.setFrame(10); // 空白帧
      }
    }
  }

  // 检查玩家是否在范围内并静止
  checkPlayer(player: PlayerTank): boolean {
    if (this.isDecrypted || !this.isVisible()) {
      return false;
    }

    const inRange = this.collidesWithSprite(player);
    const currentX = player.getX();
    const currentY = player.getY();
    const now = Date.now();

    if (inRange) {
      // 检查玩家是否静止（允许微小移动）
      const isStationary = 
        Math.abs(currentX - this.lastPlayerX) <= this.moveTolerance &&
        Math.abs(currentY - this.lastPlayerY) <= this.moveTolerance;

      if (!this.playerInRange) {
        // 玩家刚进入范围
        this.playerInRange = true;
        this.playerStayStartTime = now;
        this.lastPlayerX = currentX;
        this.lastPlayerY = currentY;
      } else if (isStationary) {
        // 玩家保持静止
        const stayTime = now - this.playerStayStartTime;
        this.decryptProgress = Math.min(100, Math.floor((stayTime / this.requiredTime) * 100));
        
        if (stayTime >= this.requiredTime) {
          this.completeDecrypt();
          return true;
        }
      } else {
        // 玩家移动了，重置计时
        this.playerStayStartTime = now;
        this.lastPlayerX = currentX;
        this.lastPlayerY = currentY;
        this.decryptProgress = 0;
      }
    } else {
      // 玩家离开范围
      this.playerInRange = false;
      this.decryptProgress = 0;
    }

    return false;
  }

  private completeDecrypt(): void {
    this.isDecrypted = true;
    this.decryptProgress = 100;
    this.setFrame(8); // 显示星星表示完成
    if (Resources.isPlayingSound) {
      Resources.playSound(Resources.SCORE_SOUND);
    }
  }

  getIsDecrypted(): boolean {
    return this.isDecrypted;
  }

  getDecryptProgress(): number {
    return this.decryptProgress;
  }

  getPlayerInRange(): boolean {
    return this.playerInRange;
  }

  // 随机生成位置
  generateRandomPosition(battleField: BattleField): void {
    const xTiles = battleField.getXTiles();
    const yTiles = battleField.getYTiles();
    
    // 避开基地区域和边缘
    let x = (1 + Math.floor(Math.random() * (xTiles - 2))) * Resources.TILE_WIDTH;
    let y = (1 + Math.floor(Math.random() * (yTiles - 4))) * Resources.TILE_WIDTH;
    
    this.initPoint(x, y);
  }

  // 自定义绘制密码破译点
  paint(g: CanvasRenderingContext2D): void {
    if (!this.isVisible()) return;

    const x = this.getX() + this.getOffsetX();
    const y = this.getY() + this.getOffsetY();
    const w = this.getWidth();
    const h = this.getHeight();

    if (this.isDecrypted) {
      // 已破译 - 绿色对勾
      g.fillStyle = '#4caf50';
      g.beginPath();
      g.arc(x + w / 2, y + h / 2, w * 0.4, 0, Math.PI * 2);
      g.fill();

      g.strokeStyle = '#ffffff';
      g.lineWidth = 3;
      g.beginPath();
      g.moveTo(x + w * 0.3, y + h * 0.5);
      g.lineTo(x + w * 0.45, y + h * 0.65);
      g.lineTo(x + w * 0.7, y + h * 0.35);
      g.stroke();
    } else {
      // 未破译 - 闪烁的锁图标
      const alpha = this.showFrame ? 1.0 : 0.5;

      // 绘制圆形背景
      g.fillStyle = this.playerInRange ? `rgba(255, 193, 7, ${alpha})` : `rgba(156, 39, 176, ${alpha})`;
      g.beginPath();
      g.arc(x + w / 2, y + h / 2, w * 0.4, 0, Math.PI * 2);
      g.fill();

      // 绘制锁图标
      g.fillStyle = '#ffffff';
      // 锁身
      g.fillRect(x + w * 0.3, y + h * 0.45, w * 0.4, h * 0.35);
      // 锁环
      g.strokeStyle = '#ffffff';
      g.lineWidth = 3;
      g.beginPath();
      g.arc(x + w / 2, y + h * 0.4, w * 0.15, Math.PI, 0);
      g.stroke();

      // 如果玩家在范围内，显示进度条
      if (this.playerInRange && this.decryptProgress > 0) {
        const progressBarWidth = w * 0.8;
        const progressBarHeight = 6;

        g.fillStyle = '#333333';
        g.fillRect(x + w * 0.1, y - 10, progressBarWidth, progressBarHeight);

        g.fillStyle = '#4fc3f7';
        g.fillRect(x + w * 0.1, y - 10, progressBarWidth * (this.decryptProgress / 100), progressBarHeight);
      }
    }
  }
}
