/**
 * 任务系统 - 定义各种任务类型和状态
 */
export enum MissionType {
  DESTROY_ALL_ENEMIES = 0,    // 消灭所有敌人
  ESCORT_SUPPLY_TRUCK = 1,    // 护送补给车
  DECRYPT_CODE = 2,           // 破译敌方密码
  CAPTURE_HIGHLAND = 3,       // 限时占领高地
  DEFEND_BASE = 4,            // 防守基地
  SURVIVAL = 5                // 生存模式
}

export enum MissionStatus {
  NOT_STARTED = 0,
  IN_PROGRESS = 1,
  COMPLETED = 2,
  FAILED = 3
}

export interface MissionObjective {
  type: MissionType;
  description: string;
  progress: number;
  target: number;
  status: MissionStatus;
  timeLimit?: number;        // 时间限制（毫秒）
  startTime?: number;        // 开始时间
}

export class Mission {
  private objectives: MissionObjective[] = [];
  private missionName: string = '';
  private missionDescription: string = '';
  private isCompleted: boolean = false;
  private isFailed: boolean = false;
  private failReason: string = '';
  private bonusScore: number = 0;

  constructor(name: string, description: string) {
    this.missionName = name;
    this.missionDescription = description;
  }

  addObjective(objective: MissionObjective): void {
    this.objectives.push(objective);
  }

  getObjectives(): MissionObjective[] {
    return this.objectives;
  }

  getName(): string {
    return this.missionName;
  }

  getDescription(): string {
    return this.missionDescription;
  }

  updateObjectiveProgress(type: MissionType, progress: number): void {
    for (let i = 0; i < this.objectives.length; i++) {
      const obj = this.objectives[i];
      if (obj.type === type && obj.status === MissionStatus.IN_PROGRESS) {
        // 直接修改数组元素以确保引用更新
        this.objectives[i] = {
          type: obj.type,
          description: obj.description,
          progress: Math.min(progress, obj.target),
          target: obj.target,
          status: progress >= obj.target ? MissionStatus.COMPLETED : obj.status,
          timeLimit: obj.timeLimit,
          startTime: obj.startTime
        };
      }
    }
    this.checkMissionStatus();
  }

  incrementObjectiveProgress(type: MissionType, amount: number = 1): void {
    for (let obj of this.objectives) {
      if (obj.type === type && obj.status === MissionStatus.IN_PROGRESS) {
        obj.progress = Math.min(obj.progress + amount, obj.target);
        if (obj.progress >= obj.target) {
          obj.status = MissionStatus.COMPLETED;
        }
      }
    }
    this.checkMissionStatus();
  }

  failObjective(type: MissionType, reason: string): void {
    for (let obj of this.objectives) {
      if (obj.type === type) {
        obj.status = MissionStatus.FAILED;
        this.isFailed = true;
        this.failReason = reason;
      }
    }
  }

  startMission(): void {
    const now = Date.now();
    this.isCompleted = false;
    this.isFailed = false;
    this.failReason = '';
    for (let obj of this.objectives) {
      obj.status = MissionStatus.IN_PROGRESS;
      obj.startTime = now;
      // 重置进度（除了DEFEND_BASE，它的进度表示基地是否存活）
      if (obj.type !== MissionType.DEFEND_BASE) {
        obj.progress = 0;
      }
    }
  }

  checkTimeouts(): void {
    const now = Date.now();
    for (let obj of this.objectives) {
      if (obj.status === MissionStatus.IN_PROGRESS && obj.timeLimit && obj.startTime) {
        if (now - obj.startTime > obj.timeLimit) {
          if (obj.progress < obj.target) {
            obj.status = MissionStatus.FAILED;
            this.isFailed = true;
            this.failReason = `任务超时: ${obj.description}`;
          }
        }
      }
    }
  }

  private checkMissionStatus(): void {
    let allCompleted = true;
    let hasMainObjective = false; // 确保至少有一个主要目标

    for (let obj of this.objectives) {
      if (obj.status === MissionStatus.FAILED) {
        this.isFailed = true;
        return;
      }
      // DEFEND_BASE 是持续性目标，不参与完成判断（只要没失败就行）
      if (obj.type === MissionType.DEFEND_BASE) {
        continue;
      }
      hasMainObjective = true;
      if (obj.status !== MissionStatus.COMPLETED) {
        allCompleted = false;
      }
    }
    // 只有当有主要目标且全部完成时才标记任务完成
    this.isCompleted = hasMainObjective && allCompleted;
  }

  getIsCompleted(): boolean {
    return this.isCompleted;
  }

  getIsFailed(): boolean {
    return this.isFailed;
  }

  getFailReason(): string {
    return this.failReason;
  }

  setBonusScore(score: number): void {
    this.bonusScore = score;
  }

  getBonusScore(): number {
    return this.bonusScore;
  }

  getRemainingTime(type: MissionType): number {
    for (let obj of this.objectives) {
      if (obj.type === type && obj.timeLimit && obj.startTime) {
        const elapsed = Date.now() - obj.startTime;
        return Math.max(0, obj.timeLimit - elapsed);
      }
    }
    return -1;
  }
}
