import { Event } from '@kit.ArkTS';
import { resourceManager } from '@kit.LocalizationKit';
import { BattleField } from '../actors/BattleField';
import ResourceManager from '../ResourceManager';

// 为组件属性提供运行时无关的默认值
const DEFAULT_CANVAS_SETTINGS: RenderingContextSettings = new RenderingContextSettings(true);

@Entry
@Component
struct GameScene {
  private settings: RenderingContextSettings = DEFAULT_CANVAS_SETTINGS
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(DEFAULT_CANVAS_SETTINGS)

  private sceneWidth: number = 0;   // 运行时无关默认值
  private sceneHeight: number = 0;  // 运行时无关默认值
  private barHeight: number = 0;    // 运行时无关默认值

  private battleField: BattleField | null | undefined = null; // 提供与运行时无关的默认值

  build() {
    RelativeContainer() {
      Canvas(this.context)
        .width('100%')
        .height('100%')
        .onSizeChange((oldValue,newValue)=>{
          // 避免依赖运行期解析，直接读取属性并做 Number 转换
          this.sceneWidth = Number(newValue.width);
          this.sceneHeight = Number(newValue.height);
          this.barHeight = this.sceneHeight * .08

          let xTiles: number = Math.floor(this.sceneWidth / ResourceManager.TILE_WIDTH);
          if (xTiles % 2 == 0) {
            xTiles--;
          }
          let yTiles: number = Math.floor((this.sceneHeight - this.barHeight) / ResourceManager.TILE_WIDTH);
          ResourceManager.BATTLE_FIELD_X = (this.sceneWidth - xTiles * ResourceManager.TILE_WIDTH) / 2;
          ResourceManager.BATTLE_FIELD_Y = this.sceneHeight - yTiles * ResourceManager.TILE_WIDTH - ResourceManager.BATTLE_FIELD_X;

          this.battleField = new BattleField(xTiles, yTiles, this.context);

          this.clearBackground(this.context)
        })
        .onReady(()=>{

        })
    }
    .height('100%')
    .width('100%')
    .onKeyEvent((e:KeyEvent)=>{

    })
  }

  clearBackground(g:CanvasRenderingContext2D){
    g.fillStyle = '#808080'
    g.fillRect(0, 0, this.sceneWidth, this.sceneHeight)
    g.fillStyle = '#000000'
    g.fillRect(ResourceManager.BATTLE_FIELD_X, ResourceManager.BATTLE_FIELD_Y,
      this.battleField!.getWidth(), this.battleField!.getHeight()
    )
  }
}