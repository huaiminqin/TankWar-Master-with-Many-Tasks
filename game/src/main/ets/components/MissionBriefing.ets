/**
 * 任务简报组件 - 游戏开始时显示任务目标
 */
import { Mission, MissionObjective, MissionStatus } from '../mission/Mission';

@Component
export struct MissionBriefing {
  @Prop mission: Mission | null = null;
  @Prop missionType: string = 'classic';
  onStart: () => void = () => {};
  
  @State isVisible: boolean = true;
  @State countdown: number = 5;
  private countdownTimer: number = 0;

  aboutToAppear() {
    this.startCountdown();
  }

  aboutToDisappear() {
    if (this.countdownTimer) {
      clearInterval(this.countdownTimer);
    }
  }

  startCountdown() {
    this.countdownTimer = setInterval(() => {
      this.countdown--;
      if (this.countdown <= 0) {
        clearInterval(this.countdownTimer);
        this.isVisible = false;
        this.onStart();
      }
    }, 1000);
  }

  getMissionIcon(): string {
    switch (this.missionType) {
      case 'escort': return '🚚';
      case 'decrypt': return '🔐';
      case 'capture': return '⛰️';
      case 'survival': return '⏱️';
      case 'mixed': return '🎯';
      default: return '💥';
    }
  }

  build() {
    if (this.isVisible && this.mission) {
      Column() {
        // 任务图标
        Text(this.getMissionIcon())
          .fontSize(60)
          .margin({ bottom: 16 })

        // 任务名称
        Text(this.mission.getName())
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor('#ffffff')

        // 任务描述
        Text(this.mission.getDescription())
          .fontSize(16)
          .fontColor('#b0b0b0')
          .margin({ top: 8, bottom: 24 })

        // 任务目标列表
        Column({ space: 8 }) {
          Text('任务目标')
            .fontSize(18)
            .fontColor('#4fc3f7')
            .fontWeight(FontWeight.Bold)
            .margin({ bottom: 8 })

          ForEach(this.mission.getObjectives(), (obj: MissionObjective, idx: number) => {
            Row() {
              Text('•')
                .fontSize(16)
                .fontColor('#ffd700')
                .margin({ right: 8 })
              Text(obj.description)
                .fontSize(14)
                .fontColor('#ffffff')
            }
            .width('100%')
            .justifyContent(FlexAlign.Start)
          }, (obj: MissionObjective, idx: number) => idx.toString())
        }
        .width('100%')
        .padding(16)
        .borderRadius(12)
        .backgroundColor('#ffffff10')

        // 倒计时
        Text(`${this.countdown}`)
          .fontSize(48)
          .fontWeight(FontWeight.Bold)
          .fontColor('#ff6b6b')
          .margin({ top: 32 })

        Text('秒后开始')
          .fontSize(14)
          .fontColor('#888888')

        // 跳过按钮
        Button('立即开始')
          .fontSize(14)
          .fontColor('#ffffff')
          .backgroundColor('#4fc3f7')
          .borderRadius(20)
          .margin({ top: 24 })
          .onClick(() => {
            clearInterval(this.countdownTimer);
            this.isVisible = false;
            this.onStart();
          })
      }
      .width('85%')
      .padding(32)
      .borderRadius(20)
      .backgroundColor('#1a1a2eee')
      .shadow({ radius: 30, color: '#00000080' })
    }
  }
}
