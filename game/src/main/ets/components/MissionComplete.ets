/**
 * 任务完成提示组件
 */
@Component
export struct MissionComplete {
  @Prop missionName: string = '';
  @Prop bonusScore: number = 0;
  onContinue: () => void = () => {};

  build() {
    Column() {
      Text('🎉')
        .fontSize(60)
        .margin({ bottom: 16 })

      Text('任务完成!')
        .fontSize(32)
        .fontWeight(FontWeight.Bold)
        .fontColor('#4fc3f7')

      Text(this.missionName)
        .fontSize(18)
        .fontColor('#ffffff')
        .margin({ top: 8 })

      Row() {
        Text('奖励分数: ')
          .fontSize(16)
          .fontColor('#888888')
        Text(`+${this.bonusScore}`)
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#ffd700')
      }
      .margin({ top: 24 })

      Button('继续')
        .fontSize(16)
        .fontColor('#ffffff')
        .backgroundColor('#4fc3f7')
        .borderRadius(25)
        .padding({ left: 48, right: 48, top: 12, bottom: 12 })
        .margin({ top: 32 })
        .onClick(() => {
          this.onContinue();
        })
    }
    .width('80%')
    .padding(32)
    .borderRadius(20)
    .backgroundColor('#1a1a2eee')
    .shadow({ radius: 30, color: '#00000080' })
  }
}
