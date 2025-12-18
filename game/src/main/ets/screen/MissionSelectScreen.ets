/**
 * 任务选择界面 - 现代化卡片式设计
 */
import { router } from '@kit.ArkUI';
import Resources from '../Resources';
import { MissionFactory } from '../mission/MissionFactory';
import { Mission, MissionType } from '../mission/Mission';

interface MissionCard {
  id: number;
  title: string;
  description: string;
  icon: string;
  difficulty: number;
  rewards: number;
  type: string;
}

@Entry
@Component
struct MissionSelectScreen {
  @State selectedIndex: number = 0;
  @State missions: MissionCard[] = [];
  @State isLoading: boolean = true;

  aboutToAppear() {
    this.loadMissions();
  }

  loadMissions() {
    const level = Resources.gameLevel;
    this.missions = [
      {
        id: 0,
        title: '经典战役',
        description: '消灭所有敌方坦克，保护基地安全',
        icon: '🎯',
        difficulty: Math.min(level, 5),
        rewards: 1000 * level,
        type: 'classic'
      },
      {
        id: 1,
        title: '护送任务',
        description: '护送补给车安全到达目的地，补给车被摧毁则任务失败',
        icon: '🚚',
        difficulty: Math.min(level + 1, 5),
        rewards: 2000 * level,
        type: 'escort'
      },
      {
        id: 2,
        title: '情报破译',
        description: '前往敌方通讯站，静止10秒破译密码',
        icon: '🔐',
        difficulty: Math.min(level + 1, 5),
        rewards: 2500 * level,
        type: 'decrypt'
      },
      {
        id: 3,
        title: '高地占领',
        description: '在限定时间内占领战略高地并坚守30秒',
        icon: '⛰️',
        difficulty: Math.min(level + 2, 5),
        rewards: 3000 * level,
        type: 'capture'
      },
      {
        id: 4,
        title: '生存挑战',
        description: '在敌军猛攻下坚持到援军到达',
        icon: '⏱️',
        difficulty: Math.min(level + 1, 5),
        rewards: 1500 * level,
        type: 'survival'
      }
    ];
    this.isLoading = false;
  }

  build() {
    Stack() {
      // 背景
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [['#1a1a2e', 0], ['#16213e', 0.5], ['#0f3460', 1]]
        })

      Column() {
        // 顶部标题栏
        Row() {
          Text('◀')
            .fontSize(24)
            .fontColor('#ffffff')
            .onClick(() => {
              router.back();
            })
          
          Text(`第 ${Resources.gameLevel} 关 - 选择任务`)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#ffffff')
            .margin({ left: 16 })
          
          Blank()
          
          Text(`💰 ${Resources.highScore}`)
            .fontSize(18)
            .fontColor('#ffd700')
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 16, bottom: 16 })

        // 任务卡片列表
        if (this.isLoading) {
          LoadingProgress()
            .width(60)
            .height(60)
            .color('#4fc3f7')
        } else {
          List({ space: 16 }) {
            ForEach(this.missions, (mission: MissionCard, index: number) => {
              ListItem() {
                this.MissionCardView(mission, index)
              }
            }, (mission: MissionCard) => mission.id.toString())
          }
          .width('100%')
          .layoutWeight(1)
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .scrollBar(BarState.Off)
        }

        // 底部操作栏
        Row() {
          Button('随机任务')
            .fontSize(16)
            .fontColor('#ffffff')
            .backgroundColor('#ff6b6b')
            .borderRadius(25)
            .padding({ left: 24, right: 24, top: 12, bottom: 12 })
            .onClick(() => {
              this.selectedIndex = Math.floor(Math.random() * this.missions.length);
              this.startMission(this.missions[this.selectedIndex].type);
            })
          
          Blank()
          
          Button('开始任务')
            .fontSize(16)
            .fontColor('#ffffff')
            .backgroundColor('#4fc3f7')
            .borderRadius(25)
            .padding({ left: 32, right: 32, top: 12, bottom: 12 })
            .onClick(() => {
              if (this.missions.length > 0) {
                this.startMission(this.missions[this.selectedIndex].type);
              }
            })
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 16, bottom: 24 })
      }
      .width('100%')
      .height('100%')
    }
  }

  @Builder
  MissionCardView(mission: MissionCard, index: number) {
    Column() {
      Row() {
        // 任务图标
        Text(mission.icon)
          .fontSize(40)
          .margin({ right: 16 })

        Column() {
          // 任务标题
          Text(mission.title)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#ffffff')
          
          // 任务描述
          Text(mission.description)
            .fontSize(14)
            .fontColor('#b0b0b0')
            .margin({ top: 4 })
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')

      // 分隔线
      Divider()
        .color('#333333')
        .margin({ top: 12, bottom: 12 })

      // 底部信息
      Row() {
        // 难度
        Row() {
          Text('难度: ')
            .fontSize(12)
            .fontColor('#888888')
          ForEach([1, 2, 3, 4, 5], (star: number) => {
            Text('★')
              .fontSize(14)
              .fontColor(star <= mission.difficulty ? '#ffd700' : '#444444')
          }, (star: number) => star.toString())
        }

        Blank()

        // 奖励
        Text(`奖励: ${mission.rewards}`)
          .fontSize(14)
          .fontColor('#4fc3f7')
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .borderRadius(16)
    .backgroundColor(this.selectedIndex === index ? '#2a3f5f' : '#1e2a3a')
    .border({
      width: 2,
      color: this.selectedIndex === index ? '#4fc3f7' : 'transparent'
    })
    .shadow({
      radius: this.selectedIndex === index ? 12 : 6,
      color: this.selectedIndex === index ? '#4fc3f740' : '#00000040',
      offsetX: 0,
      offsetY: 4
    })
    .onClick(() => {
      this.selectedIndex = index;
    })
    .animation({
      duration: 200,
      curve: Curve.EaseOut
    })
  }

  startMission(type: string) {
    // 保存选择的任务类型
    AppStorage.setOrCreate('missionType', type);
    router.pushUrl({ url: 'screen/GameSceneNew' });
  }
}
