/**
 * 任务工厂 - 创建各种预设任务
 */
import { Mission, MissionType, MissionStatus, MissionObjective } from './Mission';

export class MissionFactory {
  
  // 创建经典模式任务 - 消灭所有敌人
  static createClassicMission(level: number): Mission {
    const mission = new Mission(
      `第 ${level} 关`,
      '消灭所有敌方坦克，保护基地'
    );

    // 使用固定的敌人数量20，与 GameSceneNew.TOTAL_ENEMY_TANKS 保持一致
    const enemyCount = 20;
    mission.addObjective({
      type: MissionType.DESTROY_ALL_ENEMIES,
      description: `消灭 ${enemyCount} 辆敌方坦克`,
      progress: 0,
      target: enemyCount,
      status: MissionStatus.NOT_STARTED
    });
    
    mission.addObjective({
      type: MissionType.DEFEND_BASE,
      description: '保护基地不被摧毁',
      progress: 1,
      target: 1,
      status: MissionStatus.NOT_STARTED
    });
    
    mission.setBonusScore(1000 * level);
    return mission;
  }

  // 创建护送任务 - 护送补给车到达目的地
  static createEscortMission(level: number): Mission {
    const mission = new Mission(
      `护送任务 ${level}`,
      '护送补给车安全到达目的地'
    );
    
    mission.addObjective({
      type: MissionType.ESCORT_SUPPLY_TRUCK,
      description: '护送补给车到达终点',
      progress: 0,
      target: 100, // 100% 路程
      status: MissionStatus.NOT_STARTED,
      timeLimit: 180000 // 3分钟时限
    });
    
    mission.addObjective({
      type: MissionType.DEFEND_BASE,
      description: '保护基地不被摧毁',
      progress: 1,
      target: 1,
      status: MissionStatus.NOT_STARTED
    });
    
    mission.setBonusScore(2000 * level);
    return mission;
  }

  // 创建破译任务 - 在指定地点静止10秒破译密码
  static createDecryptMission(level: number): Mission {
    const mission = new Mission(
      `情报任务 ${level}`,
      '前往敌方通讯站破译密码'
    );
    
    const decryptCount = Math.min(1 + Math.floor(level / 3), 3);
    mission.addObjective({
      type: MissionType.DECRYPT_CODE,
      description: `破译 ${decryptCount} 个敌方密码`,
      progress: 0,
      target: decryptCount,
      status: MissionStatus.NOT_STARTED,
      timeLimit: 120000 // 2分钟时限
    });
    
    mission.addObjective({
      type: MissionType.DEFEND_BASE,
      description: '保护基地不被摧毁',
      progress: 1,
      target: 1,
      status: MissionStatus.NOT_STARTED
    });
    
    mission.setBonusScore(2500 * level);
    return mission;
  }

  // 创建占领任务 - 限时占领高地
  static createCaptureMission(level: number): Mission {
    const mission = new Mission(
      `占领任务 ${level}`,
      '在限定时间内占领战略高地'
    );
    
    mission.addObjective({
      type: MissionType.CAPTURE_HIGHLAND,
      description: '占领高地并坚守30秒',
      progress: 0,
      target: 30, // 30秒
      status: MissionStatus.NOT_STARTED,
      timeLimit: 90000 // 90秒内必须开始占领
    });
    
    mission.addObjective({
      type: MissionType.DEFEND_BASE,
      description: '保护基地不被摧毁',
      progress: 1,
      target: 1,
      status: MissionStatus.NOT_STARTED
    });
    
    mission.setBonusScore(3000 * level);
    return mission;
  }

  // 创建生存任务 - 在指定时间内存活
  static createSurvivalMission(level: number): Mission {
    const mission = new Mission(
      `生存挑战 ${level}`,
      '在敌军猛攻下坚持到援军到达'
    );
    
    const survivalTime = 60 + level * 30; // 秒
    mission.addObjective({
      type: MissionType.SURVIVAL,
      description: `坚持 ${survivalTime} 秒`,
      progress: 0,
      target: survivalTime,
      status: MissionStatus.NOT_STARTED
    });
    
    mission.addObjective({
      type: MissionType.DEFEND_BASE,
      description: '保护基地不被摧毁',
      progress: 1,
      target: 1,
      status: MissionStatus.NOT_STARTED
    });
    
    mission.setBonusScore(1500 * level);
    return mission;
  }

  // 创建混合任务 - 多个目标
  static createMixedMission(level: number): Mission {
    const mission = new Mission(
      `综合作战 ${level}`,
      '完成多个战术目标'
    );
    
    // 消灭部分敌人
    mission.addObjective({
      type: MissionType.DESTROY_ALL_ENEMIES,
      description: '消灭 10 辆敌方坦克',
      progress: 0,
      target: 10,
      status: MissionStatus.NOT_STARTED
    });
    
    // 破译密码
    mission.addObjective({
      type: MissionType.DECRYPT_CODE,
      description: '破译 1 个敌方密码',
      progress: 0,
      target: 1,
      status: MissionStatus.NOT_STARTED
    });
    
    // 保护基地
    mission.addObjective({
      type: MissionType.DEFEND_BASE,
      description: '保护基地不被摧毁',
      progress: 1,
      target: 1,
      status: MissionStatus.NOT_STARTED
    });
    
    mission.setBonusScore(4000 * level);
    return mission;
  }

  // 根据关卡随机选择任务类型
  static createRandomMission(level: number): Mission {
    // 前3关使用经典模式
    if (level <= 3) {
      return MissionFactory.createClassicMission(level);
    }
    
    const rand = Math.floor(Math.random() * 100);
    if (rand < 25) {
      return MissionFactory.createEscortMission(level);
    } else if (rand < 45) {
      return MissionFactory.createDecryptMission(level);
    } else if (rand < 65) {
      return MissionFactory.createCaptureMission(level);
    } else if (rand < 80) {
      return MissionFactory.createSurvivalMission(level);
    } else {
      return MissionFactory.createMixedMission(level);
    }
  }
}
