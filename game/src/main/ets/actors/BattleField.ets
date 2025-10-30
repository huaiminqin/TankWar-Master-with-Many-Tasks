import { Actor } from "./Actor";
import ResourceManager from "../Resources";
import { TiledLayer } from "@ohos/core";
import Resources from "../Resources";

export class BattleField extends TiledLayer implements Actor{
  private WIDTH_IN_TILES: number = 0;
  private HEIGHT_IN_TILES: number = 0;
  private waterFrames: number[][] = [[4, 5], [5, 4]];
  private xTiles:number = 0;
  private yTiles:number = 0;

  constructor(xTiles: number, yTiles: number, g: CanvasRenderingContext2D) {
    let tileImage = Resources.getTileImage();
    super(xTiles * 2, yTiles * 2,tileImage, tileImage.width/6, tileImage.height,
      Resources.TILE_WIDTH / 2, Resources.TILE_WIDTH / 2);
    super.setOffset(Resources.BATTLE_FIELD_X,Resources.BATTLE_FIELD_Y);
    this.xTiles = xTiles;
    this.yTiles = yTiles;
    this.WIDTH_IN_TILES = xTiles * 2;
    this.HEIGHT_IN_TILES = yTiles * 2;
    this.createAnimatedTile(this.waterFrames[0][0]);
    this.createAnimatedTile(this.waterFrames[1][0]);
  }

  async initBattlefield(){
    for (let i = 0; i < this.WIDTH_IN_TILES; i += 2){
      for(let j=0;j<this.HEIGHT_IN_TILES;j+=2){
        //模24是希望1/4的战场有填充，3/4战场没填充
        let value: number = Math.floor(Math.abs(Math.random() * 25)) % 24;
        if (value > 17) {
          if (value == 21 || value == 22) {
            //异或后与，奇偶相同为0，奇偶不同为1
            let val: number = -1 - (((i/2) ^ (j/2)) & 1); //可以自定以随机数
            this.duplicateCell(i, j, val);
          } else {
            this.duplicateCell(i, j, value - 17);
          }
        } else {
          this.duplicateCell(i, j, 0);
        }
      }
    }
  }

  //从左上角到右下角重复一个正方格
  duplicateCell(x: number, y: number, value: number) {
    let maxCols = this.getColumns() - 1;
    let maxRows = this.getRows() - 1;
    if (x < 0 || x > maxCols || y < 0 || y > maxRows) {
      return;
    }
    this.setCell(x, y, Math.floor(value));
    this.setCell(x + 1, y, Math.floor(value));
    this.setCell(x, y + 1, Math.floor(value));
    this.setCell(x + 1, y + 1, Math.floor(value));
  }

}