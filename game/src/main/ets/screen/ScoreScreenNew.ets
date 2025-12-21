/**
 * 现代化得分界面 - 卡片式设计
 */
import { router } from '@kit.ArkUI';
import { PlayerTank } from '../actors/tank/PlayerTank';
import { Tanks } from '../actors/Tanks';
import Resources from '../Resources';
import { GameSceneNew } from './GameSceneNew';

@Entry
@Component
struct ScoreScreenNew {
  @State isAnimating: boolean = true;
  @State showStats: boolean[] = [false, false, false, false];
  @State totalKilled: number = 0;
  @State animatedScore: number = 0;
  
  private playerTank: PlayerTank = Tanks.getPlayerTank();
  private tankTypes: string[] = ['普通坦克', '快速坦克', '智能坦克', '重型坦克'];
  private tankIcons: string[] = ['🟢', '🔵', '🟡', '🔴'];
  private tankScores: number[] = [100, 200, 300, 400];

  aboutToAppear() {
    // 计算总击杀数
    for (let i = 0; i < 4; i++) {
      this.totalKilled += GameSceneNew.enemyTanksCount[i];
      const score = GameSceneNew.enemyTanksCount[i] * this.tankScores[i];
      this.playerTank.addScore(score);
    }
    
    // 播放音效
    if (Resources.isPlayingSound) {
      Resources.playSound(Resources.SCORE_SOUND);
    }
    
    // 动画显示统计
    this.animateStats();
  }

  animateStats() {
    for (let i = 0; i < 4; i++) {
      setTimeout(() => {
        this.showStats[i] = true;
        this.showStats = [...this.showStats];
      }, i * 500);
    }
    
    // 分数动画
    const targetScore = this.playerTank.getScore();
    const duration = 2000;
    const steps = 50;
    const increment = targetScore / steps;
    let current = 0;
    
    const timer = setInterval(() => {
      current += increment;
      if (current >= targetScore) {
        this.animatedScore = targetScore;
        clearInterval(timer);
        this.isAnimating = false;
      } else {
        this.animatedScore = Math.floor(current);
      }
    }, duration / steps);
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
        // 标题
        Column() {
          Text(`第 ${Resources.gameLevel} 关 完成!`)
            .fontSize(32)
            .fontWeight(FontWeight.Bold)
            .fontColor('#4fc3f7')
          
          Text('战斗统计')
            .fontSize(18)
            .fontColor('#888888')
            .margin({ top: 8 })
        }
        .margin({ top: 40, bottom: 32 })

        // 分数卡片
        Column() {
          Row() {
            Text('🏆')
              .fontSize(40)
            Column() {
              Text('当前得分')
                .fontSize(14)
                .fontColor('#888888')
              Text(`${this.animatedScore}`)
                .fontSize(36)
                .fontWeight(FontWeight.Bold)
                .fontColor('#ffd700')
            }
            .alignItems(HorizontalAlign.Start)
            .margin({ left: 16 })
            
            Blank()
            
            Column() {
              Text('最高分')
                .fontSize(14)
                .fontColor('#888888')
              Text(`${Resources.highScore}`)
                .fontSize(24)
                .fontColor('#4fc3f7')
            }
            .alignItems(HorizontalAlign.End)
          }
          .width('100%')
        }
        .width('90%')
        .padding(20)
        .borderRadius(16)
        .backgroundColor('#ffffff10')
        .margin({ bottom: 24 })

        // 击杀统计
        Column({ space: 12 }) {
          Text('击杀统计')
            .fontSize(18)
            .fontColor('#ffffff')
            .fontWeight(FontWeight.Bold)
            .margin({ bottom: 8 })

          ForEach([0, 1, 2, 3], (index: number) => {
            if (this.showStats[index]) {
              Row() {
                Text(this.tankIcons[index])
                  .fontSize(24)
                
                Text(this.tankTypes[index])
                  .fontSize(16)
                  .fontColor('#ffffff')
                  .margin({ left: 12 })
                  .layoutWeight(1)
                
                Text(`×${GameSceneNew.enemyTanksCount[index]}`)
                  .fontSize(16)
                  .fontColor('#4fc3f7')
                  .width(60)
                
                Text(`${GameSceneNew.enemyTanksCount[index] * this.tankScores[index]}`)
                  .fontSize(16)
                  .fontColor('#ffd700')
                  .width(80)
                  .textAlign(TextAlign.End)
              }
              .width('100%')
              .padding({ top: 8, bottom: 8 })
              .animation({
                duration: 300,
                curve: Curve.EaseOut
              })
            }
          }, (index: number) => index.toString())

          Divider().color('#333333').margin({ top: 8, bottom: 8 })

          // 总计
          Row() {
            Text('总击杀')
              .fontSize(18)
              .fontColor('#ffffff')
              .fontWeight(FontWeight.Bold)
            
            Blank()
            
            Text(`${this.totalKilled} 辆`)
              .fontSize(18)
              .fontColor('#ff6b6b')
              .fontWeight(FontWeight.Bold)
          }
          .width('100%')
        }
        .width('90%')
        .padding(20)
        .borderRadius(16)
        .backgroundColor('#ffffff10')

        Blank()

        // 操作按钮
        Row({ space: 16 }) {
          Button('返回主页')
            .fontSize(16)
            .fontColor('#ffffff')
            .backgroundColor('#666666')
            .borderRadius(25)
            .padding({ left: 24, right: 24, top: 12, bottom: 12 })
            .onClick(() => {
              router.replaceUrl({ url: 'screen/StartScreenNew' });
            })
          
          Button('下一关')
            .fontSize(16)
            .fontColor('#ffffff')
            .backgroundColor('#4fc3f7')
            .borderRadius(25)
            .padding({ left: 32, right: 32, top: 12, bottom: 12 })
            .enabled(!this.isAnimating)
            .opacity(this.isAnimating ? 0.5 : 1)
            .onClick(() => {
              router.replaceUrl({ url: 'screen/MissionSelectScreen' });
            })
        }
        .margin({ bottom: 40 })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Start)
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
  }
}
