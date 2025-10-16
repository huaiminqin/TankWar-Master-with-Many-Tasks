import { Actor } from "./Actor";
import {TiledLayer} from "../core/TiledLayer"
import ResourceManager from "../ResourceManager";

export class BattleField extends TiledLayer implements Actor{
  constructor(xTiles: number, yTiles: number, g: CanvasRenderingContext2D) {
    let tileImage = ResourceManager.getTileImage();
    super(xTiles * 2, yTiles * 2,tileImage, 0,
      0, ResourceManager.TILE_WIDTH / 2, ResourceManager.TILE_WIDTH / 2);
  }
}