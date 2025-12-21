/**
 * 现代化开始界面 - 卡片式设计
 */
import { router } from '@kit.ArkUI';
import Resources from '../Resources';

@Entry
@Component
struct StartScreenNew {
  @State isLoaded: boolean = false;
  @State selectedOption: number = 0;
  @State showSettings: boolean = false;
  @State soundEnabled: boolean = true;
  @State currentDifficulty: number = 1; // 0-简单, 1-普通, 2-困难
  @State currentLevel: number = 1;

  private difficultyNames: string[] = ['简单', '普通', '困难'];

  aboutToAppear() {
    if (!Resources.loaded) {
      Resources.loadResources();
    }
    this.currentLevel = Resources.gameLevel;
    this.soundEnabled = Resources.isPlayingSound;
    this.isLoaded = true;
  }

  build() {
    Stack() {
      // 渐变背景
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [['#0f0c29', 0], ['#302b63', 0.5], ['#24243e', 1]]
        })

      // 主内容
      Column() {
        // Logo区域
        Column() {
          Text('🎮')
            .fontSize(80)
            .margin({ bottom: 16 })

          Text('坦克大战')
            .fontSize(48)
            .fontWeight(FontWeight.Bold)
            .fontColor('#ffffff')
            .textShadow({ radius: 10, color: '#4fc3f7', offsetX: 0, offsetY: 0 })

          Text('TANK WAR')
            .fontSize(18)
            .fontColor('#888888')
            .letterSpacing(8)
            .margin({ top: 8 })
        }
        .margin({ top: 60, bottom: 40 })

        // 菜单选项
        Column({ space: 16 }) {
          // 开始游戏按钮
          this.MenuButton('🚀 开始游戏', 0, () => {
            Resources.isPlayingSound = this.soundEnabled;
            router.pushUrl({ url: 'screen/MissionSelectScreen' });
          })

          // 快速开始
          this.MenuButton('⚡ 快速开始', 1, () => {
            Resources.isPlayingSound = this.soundEnabled;
            AppStorage.setOrCreate('missionType', 'classic');
            router.pushUrl({ url: 'screen/GameSceneNew' });
          })

          // 设置
          this.MenuButton('⚙️ 游戏设置', 2, () => {
            this.showSettings = true;
          })

          // 排行榜
          this.MenuButton('🏆 排行榜', 3, () => {
            // TODO: 排行榜功能
          })
        }
        .width('80%')
        .margin({ top: 20 })

        Blank()

        // 底部信息
        Column() {
          Text('使用方向键移动，空格键射击')
            .fontSize(14)
            .fontColor('#aaaaaa')

          Text('v2.0 - 多元任务版')
            .fontSize(12)
            .fontColor('#666666')
            .margin({ top: 8 })
        }
        .margin({ bottom: 40 })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Start)
      .alignItems(HorizontalAlign.Center)

      // 设置面板遮罩
      if (this.showSettings) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#00000080')
          .onClick(() => {
            this.applySettings();
            this.showSettings = false;
          })
      }

      // 设置面板
      if (this.showSettings) {
        this.SettingsPanel()
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  MenuButton(text: string, index: number, action: () => void) {
    Row() {
      Text(text)
        .fontSize(20)
        .fontColor('#ffffff')
        .fontWeight(FontWeight.Bold)
        .textShadow({ radius: 2, color: '#000000', offsetX: 1, offsetY: 1 })
    }
    .width('100%')
    .height(56)
    .justifyContent(FlexAlign.Center)
    .borderRadius(28)
    .backgroundColor(this.selectedOption === index ? '#4fc3f7' : '#3a3a5a')
    .border({
      width: 2,
      color: this.selectedOption === index ? '#7dd3fc' : '#5a5a7a'
    })
    .shadow({
      radius: this.selectedOption === index ? 16 : 8,
      color: this.selectedOption === index ? '#4fc3f740' : '#00000060',
      offsetX: 0,
      offsetY: 4
    })
    .onClick(() => {
      this.selectedOption = index;
      action();
    })
    .animation({
      duration: 200,
      curve: Curve.EaseOut
    })
  }

  @Builder
  SettingsPanel() {
    Column() {
      // 标题栏
      Row() {
        Text('游戏设置')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#ffffff')

        Blank()

        Text('✕')
          .fontSize(24)
          .fontColor('#ffffff')
          .padding(8)
          .onClick(() => {
            this.applySettings();
            this.showSettings = false;
          })
      }
      .width('100%')
      .margin({ bottom: 24 })

      // 音效设置
      Row() {
        Text('🔊 游戏音效')
          .fontSize(18)
          .fontColor('#ffffff')

        Blank()

        Toggle({ type: ToggleType.Switch, isOn: this.soundEnabled })
          .selectedColor('#4fc3f7')
          .onChange((isOn: boolean) => {
            this.soundEnabled = isOn;
          })
      }
      .width('100%')
      .padding({ top: 12, bottom: 12 })

      Divider().color('#444444').margin({ top: 8, bottom: 8 })

      // 难度设置
      Row() {
        Text('⚔️ 游戏难度')
          .fontSize(18)
          .fontColor('#ffffff')

        Blank()

        Row() {
          Text('◀')
            .fontSize(24)
            .fontColor('#4fc3f7')
            .fontWeight(FontWeight.Bold)
            .padding({ left: 12, right: 12, top: 8, bottom: 8 })
            .backgroundColor('#ffffff20')
            .borderRadius(8)
            .onClick(() => {
              if (this.currentDifficulty > 0) {
                this.currentDifficulty--;
              }
            })

          Text(this.difficultyNames[this.currentDifficulty])
            .fontSize(16)
            .fontColor('#ffd700')
            .fontWeight(FontWeight.Bold)
            .width(60)
            .textAlign(TextAlign.Center)
            .margin({ left: 12, right: 12 })

          Text('▶')
            .fontSize(24)
            .fontColor('#4fc3f7')
            .fontWeight(FontWeight.Bold)
            .padding({ left: 12, right: 12, top: 8, bottom: 8 })
            .backgroundColor('#ffffff20')
            .borderRadius(8)
            .onClick(() => {
              if (this.currentDifficulty < 2) {
                this.currentDifficulty++;
              }
            })
        }
      }
      .width('100%')
      .padding({ top: 12, bottom: 12 })

      Divider().color('#444444').margin({ top: 8, bottom: 8 })

      // 关卡选择
      Row() {
        Text('📍 起始关卡')
          .fontSize(18)
          .fontColor('#ffffff')

        Blank()

        Row() {
          Text('◀')
            .fontSize(24)
            .fontColor('#4fc3f7')
            .fontWeight(FontWeight.Bold)
            .padding({ left: 12, right: 12, top: 8, bottom: 8 })
            .backgroundColor('#ffffff20')
            .borderRadius(8)
            .onClick(() => {
              if (this.currentLevel > 1) {
                this.currentLevel--;
              }
            })

          Text(`${this.currentLevel}`)
            .fontSize(18)
            .fontColor('#ffd700')
            .fontWeight(FontWeight.Bold)
            .width(40)
            .textAlign(TextAlign.Center)
            .margin({ left: 12, right: 12 })

          Text('▶')
            .fontSize(24)
            .fontColor('#4fc3f7')
            .fontWeight(FontWeight.Bold)
            .padding({ left: 12, right: 12, top: 8, bottom: 8 })
            .backgroundColor('#ffffff20')
            .borderRadius(8)
            .onClick(() => {
              if (this.currentLevel < 99) {
                this.currentLevel++;
              }
            })
        }
      }
      .width('100%')
      .padding({ top: 12, bottom: 12 })

      // 确认按钮
      Button('确定')
        .fontSize(18)
        .fontColor('#ffffff')
        .fontWeight(FontWeight.Bold)
        .backgroundColor('#4fc3f7')
        .borderRadius(25)
        .width('100%')
        .height(50)
        .margin({ top: 24 })
        .onClick(() => {
          this.applySettings();
          this.showSettings = false;
        })
    }
    .width('85%')
    .padding(24)
    .borderRadius(20)
    .backgroundColor('#1a1a2eee')
    .shadow({ radius: 30, color: '#00000080' })
  }

  applySettings(): void {
    Resources.gameLevel = this.currentLevel;
    Resources.isPlayingSound = this.soundEnabled;
    // 难度可以影响敌人生成速度等
    AppStorage.setOrCreate('gameDifficulty', this.currentDifficulty);
  }
}
