import { Event } from '@kit.ArkTS';
import { resourceManager } from '@kit.LocalizationKit';
import { LayerManager } from '@ohos/core';
import { BattleField } from '../actors/BattleField';
import Resources from '../Resources';
import ResourceManager from '../Resources';

@Entry
@Component
struct GameScene {
  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)

  private sceneWidth: number = 0;
  private sceneHeight: number = 0;
  private barHeight: number = 0;

  private battleField: BattleField | null | undefined;
  private layerManager: LayerManager = new LayerManager();
  private totalLayers: number = 0;

  build() {
    RelativeContainer() {
      Canvas(this.context)
        .width('100%')
        .height('100%')
        .onAppear(()=>{
          if(!Resources.loaded){
            Resources.loadResources();
          }
        })
        .onSizeChange(async (oldValue,newValue)=>{
          this.sceneWidth = JSON.parse(JSON.stringify(newValue)).width;
          this.sceneHeight = JSON.parse(JSON.stringify(newValue)).height;
          this.barHeight = this.sceneHeight * .08

          let xTiles: number = Math.floor(this.sceneWidth / ResourceManager.TILE_WIDTH);
          if (xTiles % 2 == 0) {
            xTiles--;
          }
          let yTiles: number = Math.floor((this.sceneHeight - this.barHeight) / ResourceManager.TILE_WIDTH);
          ResourceManager.BATTLE_FIELD_X = (this.sceneWidth - xTiles * ResourceManager.TILE_WIDTH) / 2;
          ResourceManager.BATTLE_FIELD_Y = this.sceneHeight - yTiles * ResourceManager.TILE_WIDTH - ResourceManager.BATTLE_FIELD_X;

          this.battleField = new BattleField(xTiles, yTiles, this.context);
          this.battleField.initBattlefield();

          this.clearBackground(this.context)
          this.drawGrid(this.context,xTiles,yTiles);

          this.layerManager.append(this.battleField);
          this.totalLayers = this.layerManager.getSize();
          this.layerManager.paint(this.context);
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

  drawGrid(g:CanvasRenderingContext2D,xtiles:number,ytiles:number){
    g.lineWidth=3
    g.strokeStyle = '#FF0000'
    for(let i=1;i< xtiles;i++){
      g.beginPath()
      g.moveTo(Resources.BATTLE_FIELD_X + i * Resources.TILE_WIDTH,Resources.BATTLE_FIELD_Y)
      g.lineTo(Resources.BATTLE_FIELD_X + i * Resources.TILE_WIDTH,Resources.BATTLE_FIELD_Y+this.battleField!.getHeight())
      g.stroke()
    }

    for(let i=1;i< ytiles;i++){
      g.beginPath()
      g.moveTo(Resources.BATTLE_FIELD_X ,Resources.BATTLE_FIELD_Y+ i * Resources.TILE_WIDTH)
      g.lineTo(Resources.BATTLE_FIELD_X + this.battleField!.getWidth(),Resources.BATTLE_FIELD_Y+ i * Resources.TILE_WIDTH)
      g.stroke()
    }

    g.lineWidth=1
    g.strokeStyle = '#00FF00'

    for(let i=0;i< xtiles;i++){
      g.beginPath()
      g.moveTo(Resources.BATTLE_FIELD_X + (i+0.5) * Resources.TILE_WIDTH ,Resources.BATTLE_FIELD_Y)
      g.lineTo(Resources.BATTLE_FIELD_X + (i+0.5) * Resources.TILE_WIDTH,Resources.BATTLE_FIELD_Y+this.battleField!.getHeight())
      g.stroke()
    }

    for(let i=0;i< ytiles;i++){
      g.beginPath()
      g.moveTo(Resources.BATTLE_FIELD_X ,Resources.BATTLE_FIELD_Y+ (i+0.5) * Resources.TILE_WIDTH)
      g.lineTo(Resources.BATTLE_FIELD_X + this.battleField!.getWidth(),Resources.BATTLE_FIELD_Y+ (i+0.5) * Resources.TILE_WIDTH)
      g.stroke()
    }

  }



}