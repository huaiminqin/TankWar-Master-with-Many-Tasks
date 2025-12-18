// 任务卡片组件
import { Mission, MissionStatus, MissionType } from '../models/GameModels';
import { GameService } from '../services/GameService';

@Component
export struct MissionCard {
  @Prop mission: Mission;

  build() {
    Column() {
      // 任务头部
      Row() {
        Text(GameService.getMissionTypeIcon(this.mission.type))
          .fontSize(20)
        Text(this.mission.title)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .margin({ left: 8 })
        Blank()
        this.StatusBadge()
      }
      .width('100%')
      .padding({ bottom: 8 })

      // 任务描述
      Text(this.mission.description)
        .fontSize(11)
        .fontColor('#B0BEC5')
        .width('100%')
        .margin({ bottom: 8 })

      // 进度条
      Column() {
        Progress({
          value: this.mission.progress,
          total: this.mission.maxProgress,
          type: ProgressType.Linear
        })
          .width('100%')
          .height(6)
          .color(this.getProgressColor())
          .backgroundColor('#37474F')

        Row() {
          Text(`${Math.floor(this.mission.progress)}/${this.mission.maxProgress}`)
            .fontSize(10)
            .fontColor('#78909C')
          Blank()
          if (this.mission.remainingTime !== undefined) {
            Text(`⏱️ ${this.mission.remainingTime}s`)
              .fontSize(10)
              .fontColor(this.mission.remainingTime < 10 ? '#FF5722' : '#78909C')
          }
        }
        .width('100%')
        .margin({ top: 4 })
      }

      // 失败条件提示
      Row() {
        Text('⚠️')
          .fontSize(10)
        Text(this.mission.failCondition)
          .fontSize(9)
          .fontColor('#FFAB91')
          .margin({ left: 4 })
      }
      .width('100%')
      .margin({ top: 6 })
      .padding(6)
      .backgroundColor('#3E2723')
      .borderRadius(4)
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#263238')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: '#00000040',
      offsetX: 0,
      offsetY: 2
    })
  }

  @Builder
  StatusBadge() {
    Text(this.getStatusText())
      .fontSize(10)
      .fontColor('#FFFFFF')
      .padding({ left: 8, right: 8, top: 3, bottom: 3 })
      .backgroundColor(GameService.getMissionStatusColor(this.mission.status))
      .borderRadius(10)
  }

  getStatusText(): string {
    switch (this.mission.status) {
      case MissionStatus.COMPLETED: return '已完成';
      case MissionStatus.FAILED: return '已失败';
      case MissionStatus.IN_PROGRESS: return '进行中';
      default: return '待开始';
    }
  }

  getProgressColor(): string {
    if (this.mission.status === MissionStatus.COMPLETED) return '#4CAF50';
    if (this.mission.status === MissionStatus.FAILED) return '#F44336';
    const ratio = this.mission.progress / this.mission.maxProgress;
    if (ratio > 0.7) return '#4CAF50';
    if (ratio > 0.3) return '#FFC107';
    return '#2196F3';
  }
}
