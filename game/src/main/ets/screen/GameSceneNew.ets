/**
 * 新游戏场景 - 支持多元任务目标
 */
import { Layer, LayerManager, Sprite } from '@ohos/core';
import { Actor } from '../actors/Actor';
import { Powerup } from '../actors/actor/Powerup';
import { BattleField } from '../actors/BattleField';
import { Bullets } from '../actors/Bullets';
import { Powerups } from '../actors/Powerups';
import { EnemyTank } from '../actors/tank/EnemyTank';
import { PlayerTank } from '../actors/tank/PlayerTank';
import { Tanks } from '../actors/Tanks';
import Resources from '../Resources';
import { KeyCode } from '@kit.InputKit';
import { Explosions } from '../actors/Explosions';
import { Scores } from '../actors/Scores';
import { router } from '@kit.ArkUI';
import { Mission, MissionType, MissionStatus, MissionObjective } from '../mission/Mission';
import { MissionFactory } from '../mission/MissionFactory';
import { SupplyTruck } from '../actors/actor/SupplyTruck';
import { DecryptPoint } from '../actors/actor/DecryptPoint';
import { Highland, HighlandStatus } from '../actors/actor/Highland';

@Entry
@Component
export struct GameSceneNew {
  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)
  private sceneWidth: number = 0;
  private sceneHeight: number = 0;
  private barHeight: number = 0;

  private battleField: BattleField | null = null;
  private layerManager: LayerManager = new LayerManager();
  private totalLayers: number = 0;

  public static TOTAL_ENEMY_TANKS: number = 20;
  public static enemyTankRemains: number = 20;
  public static canPutPowerup: boolean = false;
  public static enemyTanksCount: number[] = [0, 0, 0, 0];

  // 任务系统
  @State private currentMission: Mission | null = null;
  @State private missionType: string = 'classic';
  @State private showMissionPanel: boolean = true;
  @State private showFailPanel: boolean = false;
  @State private failReason: string = '';
  @State private missionUpdateTrigger: number = 0; // 用于触发UI更新

  // 特殊任务对象状态
  @State private truckProgress: number = 0;
  @State private truckHealth: number = 3;
  @State private highlandStatusText: string = '';
  @State private decryptProgressList: number[] = [];
  @State private survivalElapsed: number = 0;
  @State private killedEnemyCount: number = 0; // 击杀敌人数量

  // 特殊任务对象
  private supplyTruck: SupplyTruck | null = null;
  private decryptPoints: DecryptPoint[] = [];
  private highland: Highland | null = null;

  private playerTank: PlayerTank | null = null;
  private defaultPlayerLive: number = 9;
  private intervalID: number = 0;
  private isGameover: boolean = false;
  private enemySpawnStartTime: number = 0;
  private enemySpawnPeriod: number = 20000;
  private putPowerupStartTime: number = 0;
  private putPowerupPeriod: number = 120000;
  private survivalStartTime: number = 0;

  private gameStatus: Sprite | null = null;
  private imgGameover: ImageBitmap = Resources.getImage(Resources.GAME_OVER_SMALL);
  private imgNumberBlack: ImageBitmap = Resources.getImage(Resources.NUMBER_BLACK);
  private imgEnemyIcon: ImageBitmap = Resources.getImage(Resources.ENEMY_ICON);
  private imgIP: ImageBitmap = Resources.getImage(Resources.IP);
  private imgFlag: ImageBitmap = Resources.getImage(Resources.FLAG);
  private imgPlayerIcon: ImageBitmap = Resources.getImage(Resources.PLAYER_ICON);

  private marginX: number = 0;
  private marginY: number = 0;
  private flagHeight: number = 0;
  private flagWidth: number = 0;
  private enemyHeight: number = 0;
  private enemyWidth: number = 0;
  private playerHeight: number = 0;
  private playerWidth: number = 0;
  private ipHeight: number = 0;
  private ipWidth: number = 0;
  private iconWidth: number = 0;
  private gameOverWidth: number = 0;
  private gameOverHeight: number = 0;
  private gameOverStartTime: number = 0;
  private gameOverPeriod: number = 8000;

  aboutToAppear() {
    const type = AppStorage.get<string>('missionType');
    if (type) {
      this.missionType = type;
    }
    // 重置静态变量，确保每次进入关卡都是新开始
    GameSceneNew.enemyTankRemains = GameSceneNew.TOTAL_ENEMY_TANKS;
    GameSceneNew.canPutPowerup = false;
    GameSceneNew.enemyTanksCount = [0, 0, 0, 0];
  }

  aboutToDisappear() {
    // 清理定时器
    if (this.intervalID > 0) {
      clearInterval(this.intervalID);
      this.intervalID = 0;
    }
  }

  build() {
    Stack() {
      // 游戏画布
      Canvas(this.context)
        .width('100%')
        .height('100%')
        .onAppear(() => {
          if (!Resources.loaded) {
            Resources.loadResources();
          }
        })
        .onSizeChange(async (oldValue, newValue) => {
          this.initScene(newValue);
        })
        .onReady(() => {
          this.intervalID = setInterval(async () => {
            this.run();
          }, 60); // ~16fps - reduce CPU load
        })

      // 任务目标面板
      if (this.showMissionPanel && this.currentMission) {
        this.MissionObjectivePanel()
      }

      // 任务失败面板
      if (this.showFailPanel) {
        this.MissionFailPanel()
      }
    }
    .width('100%')
    .height('100%')
    .onKeyEvent((e: KeyEvent) => {
      this.handleKeyEvent(e);
    })
  }

  @Builder
  MissionObjectivePanel() {
    Column() {
      // 任务名称
      Text(this.currentMission!.getName())
        .fontSize(14)
        .fontColor('#4fc3f7')
        .fontWeight(FontWeight.Bold)

      // 经典模式 - 直接显示击杀数
      if (this.missionType === 'classic') {
        Row() {
          Text('🎯 ')
            .fontSize(12)
          Text('消灭敌方坦克')
            .fontSize(11)
            .fontColor('#ffffff')
            .layoutWeight(1)
          Text(`${this.killedEnemyCount}/20`)
            .fontSize(11)
            .fontColor('#ffd700')
        }
        .width('100%')
        .margin({ top: 2 })
      }

      // 生存模式 - 直接显示时间
      if (this.missionType === 'survival') {
        Row() {
          Text('⏱️ ')
            .fontSize(12)
          Text('坚持生存')
            .fontSize(11)
            .fontColor('#ffffff')
            .layoutWeight(1)
          Text(`${this.survivalElapsed}/120秒`)
            .fontSize(11)
            .fontColor('#ffd700')
        }
        .width('100%')
        .margin({ top: 2 })
      }

      // 其他任务类型使用 ForEach
      if (this.missionType !== 'classic' && this.missionType !== 'survival') {
        ForEach(this.currentMission!.getObjectives(), (obj: MissionObjective, idx: number) => {
          Row() {
            Text(this.getStatusIcon(obj.status))
              .fontSize(12)
              .margin({ right: 4 })
            Text(`${obj.description}`)
              .fontSize(11)
              .fontColor('#ffffff')
              .layoutWeight(1)
            if (obj.target > 1) {
              Text(`${obj.progress}/${obj.target}`)
                .fontSize(11)
                .fontColor('#ffd700')
            }
          }
          .width('100%')
          .margin({ top: 2 })
        }, (obj: MissionObjective, idx: number) => `${idx}-${this.missionUpdateTrigger}`)
      }

      // 特殊任务进度 - 护送任务
      if (this.missionType === 'escort') {
        Row() {
          Text('🚚 补给车: ')
            .fontSize(11)
            .fontColor('#ffffff')
          Progress({ value: this.truckProgress, total: 100 })
            .width(80)
            .height(8)
            .color('#4fc3f7')
          Text(` ${this.truckHealth}❤️`)
            .fontSize(11)
            .fontColor('#ff6b6b')
        }
        .margin({ top: 4 })
      }

      // 特殊任务进度 - 破译任务
      if (this.missionType === 'decrypt' || this.missionType === 'mixed') {
        ForEach(this.decryptProgressList, (progress: number, idx: number) => {
          Row() {
            Text(`🔐 密码${idx + 1}: `)
              .fontSize(11)
              .fontColor('#ffffff')
            if (progress >= 100) {
              Text('✅ 已破译')
                .fontSize(10)
                .fontColor('#4caf50')
            } else if (progress > 0) {
              Progress({ value: progress, total: 100 })
                .width(60)
                .height(8)
                .color('#ffd700')
              Text(' 破译中...')
                .fontSize(10)
                .fontColor('#4fc3f7')
            } else {
              Text('未到达')
                .fontSize(10)
                .fontColor('#888888')
            }
          }
          .margin({ top: 2 })
        }, (progress: number, idx: number) => `decrypt-${idx}-${progress}`)
      }

      // 特殊任务进度 - 占领任务
      if (this.missionType === 'capture') {
        Row() {
          Text('⛰️ 高地: ')
            .fontSize(11)
            .fontColor('#ffffff')
          Text(this.highlandStatusText)
            .fontSize(10)
            .fontColor('#ffd700')
        }
        .margin({ top: 4 })
      }
    }
    .padding(8)
    .borderRadius(8)
    .backgroundColor('#00000080')
    .position({ x: 8, y: this.barHeight + 8 })
  }

  @Builder
  MissionFailPanel() {
    Column() {
      Text('任务失败')
        .fontSize(28)
        .fontColor('#ff6b6b')
        .fontWeight(FontWeight.Bold)

      Text(this.failReason)
        .fontSize(16)
        .fontColor('#ffffff')
        .margin({ top: 16 })

      Row() {
        Button('重新开始')
          .fontSize(14)
          .backgroundColor('#4fc3f7')
          .borderRadius(20)
          .margin({ right: 16 })
          .onClick(() => {
            this.showFailPanel = false;
            this.newGame();
          })

        Button('返回选择')
          .fontSize(14)
          .backgroundColor('#666666')
          .borderRadius(20)
          .onClick(() => {
            clearInterval(this.intervalID);
            Resources.isPlayingSound = false; // 退出时关闭音效
            router.back();
          })
      }
      .margin({ top: 24 })
    }
    .padding(32)
    .borderRadius(16)
    .backgroundColor('#1a1a2eee')
    .shadow({ radius: 20, color: '#00000080' })
  }

  getStatusIcon(status: number): string {
    switch (status) {
      case MissionStatus.COMPLETED: return '✅';
      case MissionStatus.FAILED: return '❌';
      case MissionStatus.IN_PROGRESS: return '🔄';
      default: return '⬜';
    }
  }

  getHighlandStatusText(): string {
    if (!this.highland) return '';
    const status = this.highland.getStatus();
    switch (status) {
      case HighlandStatus.NEUTRAL: return '未占领';
      case HighlandStatus.CAPTURING: return `占领中 ${this.highland.getCaptureProgress()}%`;
      case HighlandStatus.CAPTURED: return `坚守 ${this.highland.getHoldTime()}/${this.highland.getRequiredHoldTime()}秒`;
      case HighlandStatus.CONTESTED: return '争夺中!';
      default: return '';
    }
  }

  initScene(newValue: Object) {
    this.sceneWidth = JSON.parse(JSON.stringify(newValue)).width;
    this.sceneHeight = JSON.parse(JSON.stringify(newValue)).height;
    this.barHeight = this.sceneHeight * 0.08;

    let xTiles: number = Math.floor(this.sceneWidth / Resources.TILE_WIDTH);
    if (xTiles % 2 === 0) xTiles--;
    let yTiles: number = Math.floor((this.sceneHeight - this.barHeight) / Resources.TILE_WIDTH);
    Resources.BATTLE_FIELD_X = (this.sceneWidth - xTiles * Resources.TILE_WIDTH) / 2;
    Resources.BATTLE_FIELD_Y = this.sceneHeight - yTiles * Resources.TILE_WIDTH - Resources.BATTLE_FIELD_X;

    // 重置 LayerManager
    this.layerManager = new LayerManager();

    this.battleField = new BattleField(xTiles, yTiles, this.context);
    this.battleField.initBattlefield();

    Powerups.create();
    Powerups.setLayerManager(this.layerManager);
    Powerups.setBattleField(this.battleField);

    Tanks.create();
    Tanks.setBattleField(this.battleField);
    Tanks.setLayerManager(this.layerManager);

    Bullets.create();
    Bullets.setBattleField(this.battleField);
    Bullets.setLayerManager(this.layerManager);

    Explosions.create();
    Explosions.setLayerManager(this.layerManager);

    Scores.create();
    Scores.setLayerManager(this.layerManager);

    this.playerTank = Tanks.getPlayerTank();
    this.layerManager.append(this.battleField);
    this.totalLayers = this.layerManager.getSize();

    this.initUIMetrics();
    this.initMission();
    this.newGame();
  }

  initUIMetrics() {
    this.iconWidth = (this.sceneWidth - Resources.BATTLE_FIELD_X * 2) / 17;
    this.flagHeight = this.barHeight * 0.7;
    this.flagWidth = this.iconWidth * 2;
    this.enemyHeight = this.flagHeight / 2;
    this.enemyWidth = this.iconWidth;
    this.playerHeight = this.enemyHeight;
    this.playerWidth = this.iconWidth;
    this.ipHeight = this.enemyHeight;
    this.ipWidth = this.iconWidth * 2;
    this.marginY = this.barHeight * 0.2;
    this.marginX = Resources.BATTLE_FIELD_X;

    this.gameOverWidth = this.sceneWidth * 0.6;
    this.gameOverHeight = this.imgGameover.height * this.gameOverWidth / this.imgGameover.width;
    this.gameStatus = new Sprite(this.imgGameover, this.imgGameover.width, this.imgGameover.height,
      this.gameOverWidth, this.gameOverHeight);
    this.gameStatus.setPosition((this.sceneWidth - this.gameStatus.getWidth()) / 2, this.sceneHeight);
    this.gameStatus.setBorder(Resources.SHOW_BORDER);
    this.gameStatus.setVisible(false);
  }

  initMission() {
    const level = Resources.gameLevel;
    // 初始化生存时间（防止在 newGame 之前被调用时出错）
    this.survivalStartTime = Date.now();
    this.survivalElapsed = 0;

    switch (this.missionType) {
      case 'escort':
        this.currentMission = MissionFactory.createEscortMission(level);
        this.initSupplyTruck();
        break;
      case 'decrypt':
        this.currentMission = MissionFactory.createDecryptMission(level);
        this.initDecryptPoints();
        break;
      case 'capture':
        this.currentMission = MissionFactory.createCaptureMission(level);
        this.initHighland();
        break;
      case 'survival':
        this.currentMission = MissionFactory.createSurvivalMission(level);
        break;
      case 'mixed':
        this.currentMission = MissionFactory.createMixedMission(level);
        this.initDecryptPoints();
        break;
      default:
        this.currentMission = MissionFactory.createClassicMission(level);
    }
    this.currentMission.startMission();
  }

  initSupplyTruck() {
    this.supplyTruck = new SupplyTruck();
    this.supplyTruck.setBattleField(this.battleField!);
    this.supplyTruck.generateDefaultPath(this.battleField!);
    this.supplyTruck.initTruck();
    this.truckProgress = 0;
    this.truckHealth = 3;
    this.layerManager.append(this.supplyTruck);
  }

  initDecryptPoints() {
    const count = this.missionType === 'mixed' ? 1 : Math.min(1 + Math.floor(Resources.gameLevel / 3), 3);
    this.decryptPoints = [];
    this.decryptProgressList = [];
    for (let i = 0; i < count; i++) {
      const point = new DecryptPoint();
      point.setBattleField(this.battleField!);
      point.generateRandomPosition(this.battleField!);
      this.decryptPoints.push(point);
      this.decryptProgressList.push(0);
      this.layerManager.append(point);
    }
  }

  initHighland() {
    this.highland = new Highland();
    this.highland.setBattleField(this.battleField!);
    this.highland.generateRandomPosition(this.battleField!);
    this.highlandStatusText = '未占领';
    this.layerManager.append(this.highland);
  }

  newGame() {
    if (Resources.isPlayingSound) {
      Resources.playSound(Resources.OPEN_SOUND);
    }
    this.playerTank!.initTank();
    this.playerTank!.setAvaiableLives(this.defaultPlayerLive);
    Tanks.explodeAllEnemies();
    Bullets.stopAllBullets();
    Explosions.stopAllExplosions();
    Powerups.removeAllPowerups();
    Powerups.putNewPowerup(Powerup.HOME);
    GameSceneNew.enemyTankRemains = GameSceneNew.TOTAL_ENEMY_TANKS;
    GameSceneNew.canPutPowerup = false;
    this.enemySpawnStartTime = 0;
    this.putPowerupStartTime = 0;
    this.gameOverStartTime = 0;
    this.survivalStartTime = Date.now();
    this.survivalElapsed = 0;
    this.killedEnemyCount = 0;
    this.gameStatus!.setVisible(false);
    if (this.isGameover) {
      this.playerTank!.setScore(0);
    }
    this.isGameover = false;
    this.showFailPanel = false;
    for (let i = 0; i < 4; i++) {
      GameSceneNew.enemyTanksCount[i] = 0;
    }

    // 重新初始化任务对象
    if (this.supplyTruck) {
      this.supplyTruck.initTruck();
    }
    if (this.highland) {
      this.highland.generateRandomPosition(this.battleField!);
    }
    for (let point of this.decryptPoints) {
      point.generateRandomPosition(this.battleField!);
    }

    if (this.currentMission) {
      this.currentMission.startMission();
    }
  }

  run() {
    this.tick();
    this.updateGame(this.context);
  }

  tick() {
    for (let i = 0; i < this.totalLayers; i++) {
      let layer: Layer = this.layerManager.getLayerAt(i);
      if (layer.isVisible()) {
        let actor: Actor = layer as Actor;
        actor.tick();
      }
    }
    // 更新特殊任务对象
    if (this.supplyTruck && this.supplyTruck.isVisible()) {
      this.supplyTruck.tick();
    }
    if (this.highland && this.highland.isVisible()) {
      this.highland.tick();
    }
    for (let point of this.decryptPoints) {
      if (point.isVisible()) {
        point.tick();
      }
    }
    this.applyGameLogic();
  }

  applyGameLogic() {
    let tickTime = Date.now();
    if (!this.isGameover) {
      Powerups.checkPlayerTank(this.playerTank!);
      
      // 检查任务特定逻辑
      this.checkMissionObjectives();

      // 敌人生成逻辑
      let canSpawnEnemyTank: boolean = false;
      let enemyTanks: number = Tanks.getVisibleEnemyTanks();
      if (GameSceneNew.enemyTankRemains - enemyTanks > 0) {
        if (enemyTanks < 10) {
          if (this.enemySpawnStartTime > 0) {
            if (tickTime - this.enemySpawnStartTime > this.enemySpawnPeriod) {
              canSpawnEnemyTank = true;
            }
          } else {
            canSpawnEnemyTank = true;
          }
        }
      } else {
        // 所有敌人都被消灭，不再生成新敌人
        // 任务完成判断由 checkMissionObjectives 处理
      }

      if (canSpawnEnemyTank) {
        this.spawnEnemyTank();
        this.enemySpawnStartTime = tickTime;
      }

      // 检查玩家死亡
      if (!this.playerTank!.isVisible()) {
        if (this.playerTank!.getAvaiableLives() > 0) {
          this.playerTank!.initTank();
          this.playerTank!.setVisible(true);
        } else {
          this.missionFail('玩家坦克被摧毁');
        }
      }

      // 检查基地被摧毁
      if (Powerups.isHomeDestroyed()) {
        this.missionFail('基地被摧毁');
      }

      // 放置道具
      if ((tickTime - this.putPowerupStartTime > this.putPowerupPeriod) || GameSceneNew.canPutPowerup) {
        this.putAnPowerup();
      }
    } else {
      this.handleGameOver(tickTime);
    }
  }

  checkMissionObjectives() {
    if (!this.currentMission) return;

    // 检查任务超时
    this.currentMission.checkTimeouts();

    switch (this.missionType) {
      case 'escort':
        this.checkEscortMission();
        break;
      case 'decrypt':
        this.checkDecryptMission();
        break;
      case 'capture':
        this.checkCaptureMission();
        break;
      case 'survival':
        this.checkSurvivalMission();
        break;
      case 'mixed':
        this.checkMixedMission();
        break;
      case 'classic':
        this.checkClassicMission();
        break;
    }

    // 检查任务状态
    if (this.currentMission.getIsFailed()) {
      this.missionFail(this.currentMission.getFailReason());
    } else if (this.currentMission.getIsCompleted()) {
      this.missionComplete();
    }
  }

  checkEscortMission() {
    if (!this.supplyTruck) return;

    // 更新UI状态
    this.truckProgress = this.supplyTruck.getProgress();
    this.truckHealth = this.supplyTruck.getHealth();

    // 检查补给车是否被摧毁
    if (this.supplyTruck.getIsDestroyed()) {
      this.currentMission!.failObjective(MissionType.ESCORT_SUPPLY_TRUCK, '补给车被摧毁');
      return;
    }

    // 只有当补给车真正到达终点时才更新为100
    if (this.supplyTruck.getIsArrived()) {
      this.currentMission!.updateObjectiveProgress(MissionType.ESCORT_SUPPLY_TRUCK, 100);
    } else {
      // 更新当前进度（不会触发完成，因为 target 是 100）
      const progress = this.supplyTruck.getProgress();
      if (progress < 100) {
        this.currentMission!.updateObjectiveProgress(MissionType.ESCORT_SUPPLY_TRUCK, progress);
      }
    }

    // 检查敌人是否攻击补给车
    this.checkSupplyTruckDamage();

    // 触发UI更新
    this.missionUpdateTrigger++;
  }

  checkSupplyTruckDamage() {
    const truck = this.supplyTruck;
    if (!truck || !truck.isVisible()) return;

    // 检查敌方子弹是否击中补给车
    for (let bullet of Bullets.BULLETS) {
      if (bullet.isVisible() && !bullet.isFriendly()) {
        if (bullet.collidesWithSprite(truck)) {
          truck.takeDamage(1);
          bullet.explode();
        }
      }
    }
  }

  checkDecryptMission() {
    let decryptedCount = 0;
    const progressList: number[] = [];
    for (let point of this.decryptPoints) {
      if (point.isVisible()) {
        // 先调用 checkPlayer 更新状态
        point.checkPlayer(this.playerTank!);
        // 然后检查是否已破译
        if (point.getIsDecrypted()) {
          decryptedCount++;
          progressList.push(100);
        } else {
          progressList.push(point.getDecryptProgress());
        }
      }
    }
    this.decryptProgressList = progressList;
    this.currentMission!.updateObjectiveProgress(MissionType.DECRYPT_CODE, decryptedCount);

    // 触发UI更新
    this.missionUpdateTrigger++;
  }

  checkCaptureMission() {
    if (!this.highland) return;

    this.highland.checkCapture(this.playerTank!);

    // 更新UI状态
    this.highlandStatusText = this.getHighlandStatusText();

    if (this.highland.isFullyCaptured()) {
      this.currentMission!.updateObjectiveProgress(MissionType.CAPTURE_HIGHLAND, this.highland.getRequiredHoldTime());
    } else {
      this.currentMission!.updateObjectiveProgress(MissionType.CAPTURE_HIGHLAND, this.highland.getHoldTime());
    }

    // 触发UI更新
    this.missionUpdateTrigger++;
  }

  checkSurvivalMission() {
    const elapsed = Math.floor((Date.now() - this.survivalStartTime) / 1000);
    this.survivalElapsed = elapsed;
    this.currentMission!.updateObjectiveProgress(MissionType.SURVIVAL, elapsed);

    // 触发UI更新
    this.missionUpdateTrigger++;
  }

  checkMixedMission() {
    // 检查消灭敌人数量
    let killedCount = 0;
    for (let i = 0; i < 4; i++) {
      killedCount += GameSceneNew.enemyTanksCount[i];
    }
    this.currentMission!.updateObjectiveProgress(MissionType.DESTROY_ALL_ENEMIES, killedCount);

    // 检查破译任务（这个方法内部会触发UI更新）
    this.checkDecryptMission();
  }

  checkClassicMission() {
    let killedCount = 0;
    for (let i = 0; i < 4; i++) {
      killedCount += GameSceneNew.enemyTanksCount[i];
    }
    // 更新状态变量以触发UI刷新
    this.killedEnemyCount = killedCount;
    this.currentMission!.updateObjectiveProgress(MissionType.DESTROY_ALL_ENEMIES, killedCount);

    // 触发UI更新
    this.missionUpdateTrigger++;
  }

  spawnEnemyTank() {
    let enemyTank: EnemyTank | null = null;
    let tankSelection = Math.floor(Math.abs(Math.random() * 110) % 100);
    if (tankSelection > 90 - Resources.gameLevel) {
      enemyTank = Tanks.newEnemyTank(Tanks.TYPE_HEAVY);
    } else if (tankSelection > 75 - Resources.gameLevel) {
      enemyTank = Tanks.newEnemyTank(Tanks.TYPE_SMART);
    } else if (tankSelection > 55 - Resources.gameLevel) {
      enemyTank = Tanks.newEnemyTank(Tanks.TYPE_FAST);
    } else {
      enemyTank = Tanks.newEnemyTank(Tanks.TYPE_SIMPLE);
    }
    if (enemyTank != null) {
      enemyTank.setDirection(BattleField.SOUTH);
      tankSelection = Math.floor(Math.abs(Math.random() * 110) % 100);
      if (tankSelection + Resources.gameLevel > 90) {
        enemyTank.setHasPrize(true);
      }
    }
  }

  missionComplete() {
    // 防止重复调用
    if (this.isGameover) return;
    this.isGameover = true;

    if (this.currentMission) {
      this.playerTank!.addScore(this.currentMission.getBonusScore());
    }
    Resources.gameLevel++;
    if (this.intervalID > 0) {
      clearInterval(this.intervalID);
      this.intervalID = 0;
    }
    // 使用 replaceUrl 避免页面堆栈问题
    router.replaceUrl({ url: 'screen/ScoreScreenNew' });
  }

  missionFail(reason: string) {
    this.isGameover = true;
    this.failReason = reason;
    this.showFailPanel = true;
    this.gameStatus!.setVisible(true);
    this.playerTank!.stop();
    this.gameOverStartTime = Date.now();
  }

  handleGameOver(tickTime: number) {
    if (((tickTime - this.gameOverStartTime) < this.gameOverPeriod) && this.gameOverStartTime > 0) {
      let finalY: number = (this.sceneHeight - this.gameStatus!.getHeight() - this.barHeight) / 2;
      if (this.gameStatus!.getY() > finalY) {
        this.gameStatus!.setPosition(this.gameStatus!.getX(), this.gameStatus!.getY() - 20);
      }
    } else if (!this.showFailPanel) {
      if (this.intervalID > 0) {
        clearInterval(this.intervalID);
        this.intervalID = 0;
      }
      this.gameOverStartTime = 0;
      // 使用 replaceUrl 避免页面堆栈问题
      router.replaceUrl({ url: 'screen/ScoreScreenNew' });
    }
  }

  putAnPowerup() {
    let powupSelection = Math.abs(Math.random() * 101) % 100;
    let type = Powerup.STAR;
    if (powupSelection > 95) {
      type = Powerup.TANK;
    } else if (powupSelection > 80) {
      type = Powerup.BOMB;
    } else if (powupSelection > 70) {
      type = Powerup.SHOVEL;
    } else if (powupSelection > 60) {
      type = Powerup.CLOCK;
    } else if (powupSelection > 50) {
      type = Powerup.SHIELD;
    } else {
      type = Powerup.STAR;
    }
    Powerups.putNewPowerup(type);
    this.putPowerupStartTime = Date.now();
    GameSceneNew.canPutPowerup = false;
  }

  updateGame(g: CanvasRenderingContext2D) {
    this.clearBackground(g);
    this.drawScoreBar(g);
    this.layerManager.paint(g);
    
    // 绘制特殊任务对象
    if (this.supplyTruck && this.supplyTruck.isVisible()) {
      this.supplyTruck.paint(g);
    }
    if (this.highland && this.highland.isVisible()) {
      this.highland.paint(g);
    }
    for (let point of this.decryptPoints) {
      if (point.isVisible()) {
        point.paint(g);
      }
    }

    if (this.gameStatus!.isVisible()) {
      this.gameStatus!.paint(g);
    }
  }

  clearBackground(g: CanvasRenderingContext2D) {
    g.fillStyle = '#1a1a2e';
    g.fillRect(0, 0, this.sceneWidth, this.sceneHeight);
    g.fillStyle = '#0f0f1a';
    g.fillRect(Resources.BATTLE_FIELD_X, Resources.BATTLE_FIELD_Y,
      this.battleField!.getWidth(), this.battleField!.getHeight());
  }

  drawScoreBar(g: CanvasRenderingContext2D) {
    let x: number = 0, y: number = 0;
    for (let i = 0; i < GameSceneNew.enemyTankRemains - Tanks.getVisibleEnemyTanks(); i++) {
      let changeRow: number = i > 9 ? 1 : 0;
      x = this.marginX + (i % 10) * this.enemyWidth;
      y = this.marginY + changeRow * this.enemyHeight;
      g.drawImage(this.imgEnemyIcon, 0, 0, this.imgEnemyIcon.width, this.imgEnemyIcon.height,
        x, y, this.enemyWidth, this.enemyHeight);
    }
    x = this.marginX + this.enemyWidth * 10.5;
    y = this.marginY;
    g.drawImage(this.imgIP, 0, 0, this.imgIP.width, this.imgIP.height, x, y, this.ipWidth, this.ipHeight);
    g.drawImage(this.imgPlayerIcon, 0, 0, this.imgPlayerIcon.width, this.imgPlayerIcon.height,
      x, y + this.playerHeight, this.playerWidth, this.playerHeight);
    let lives: number = this.playerTank!.getAvaiableLives();
    this.drawNumber(g, lives, x + this.playerWidth, y + this.playerHeight);

    x += this.ipWidth + this.enemyWidth * 0.5;
    y = this.marginY;
    g.drawImage(this.imgFlag, 0, 0, this.imgFlag.width, this.imgFlag.height, x, y, this.flagWidth, this.flagHeight);
    this.drawNumber(g, Resources.gameLevel, x + this.flagWidth, y + this.playerHeight);
  }

  drawNumber(g: CanvasRenderingContext2D, number: number, x: number, y: number) {
    let imageNumber: ImageBitmap = this.imgNumberBlack;
    let strNumber: string = number.toString();
    let srcWidth: number = imageNumber.width / 10;
    let srcHeight: number = imageNumber.height;
    for (let i = 0; i < strNumber.length; i++) {
      let ch: string = strNumber.charAt(i);
      let index: number = parseInt(ch);
      g.drawImage(imageNumber, index * srcWidth, 0, srcWidth, srcHeight,
        x + i * this.iconWidth, y, this.iconWidth, this.playerHeight);
    }
  }

  handleKeyEvent(e: KeyEvent) {
    if (e.type === KeyType.Down) {
      let gameAction: number = 0;
      if (this.isGameover) return;
      switch (e.keyCode) {
        case KeyCode.KEYCODE_2:
        case KeyCode.KEYCODE_DPAD_DOWN:
          gameAction = KeyCode.KEYCODE_DPAD_DOWN;
          break;
        case KeyCode.KEYCODE_8:
        case KeyCode.KEYCODE_DPAD_UP:
          gameAction = KeyCode.KEYCODE_DPAD_UP;
          break;
        case KeyCode.KEYCODE_4:
        case KeyCode.KEYCODE_DPAD_LEFT:
          gameAction = KeyCode.KEYCODE_DPAD_LEFT;
          break;
        case KeyCode.KEYCODE_6:
        case KeyCode.KEYCODE_DPAD_RIGHT:
          gameAction = KeyCode.KEYCODE_DPAD_RIGHT;
          break;
        case KeyCode.KEYCODE_5:
        case KeyCode.KEYCODE_SPACE:
        case KeyCode.KEYCODE_DPAD_CENTER:
          gameAction = KeyCode.KEYCODE_DPAD_CENTER;
          break;
      }
      if (!this.isGameover) {
        this.playerTank!.keyPressed(gameAction);
      }
    } else if (e.type === KeyType.Up) {
      let gameAction: number = 0;
      if (this.isGameover) return;
      switch (e.keyCode) {
        case KeyCode.KEYCODE_2:
        case KeyCode.KEYCODE_DPAD_DOWN:
          gameAction = KeyCode.KEYCODE_DPAD_DOWN;
          break;
        case KeyCode.KEYCODE_8:
        case KeyCode.KEYCODE_DPAD_UP:
          gameAction = KeyCode.KEYCODE_DPAD_UP;
          break;
        case KeyCode.KEYCODE_5:
        case KeyCode.KEYCODE_SPACE:
        case KeyCode.KEYCODE_ENTER:
        case KeyCode.KEYCODE_DPAD_CENTER:
          gameAction = KeyCode.KEYCODE_DPAD_CENTER;
          break;
        case KeyCode.KEYCODE_4:
        case KeyCode.KEYCODE_DPAD_LEFT:
          gameAction = KeyCode.KEYCODE_DPAD_LEFT;
          break;
        case KeyCode.KEYCODE_6:
        case KeyCode.KEYCODE_DPAD_RIGHT:
          gameAction = KeyCode.KEYCODE_DPAD_RIGHT;
          break;
      }
      if (!this.isGameover) {
        this.playerTank!.keyReleased(gameAction);
      }
    }
  }

  gameOver() {
    this.isGameover = true;
    this.gameStatus!.setVisible(true);
    this.playerTank!.stop();
    this.gameOverStartTime = Date.now();
  }
}
