import { Actor } from "./Actor";
import ResourceManager from "../ResourceManager";
import { TiledLayer } from "@ohos/core";

export class BattleField extends TiledLayer implements Actor{
  constructor(xTiles: number, yTiles: number, g: CanvasRenderingContext2D) {
    // TODO: 后续由ResourceManager提供真实的贴图
    const fakeTileSize = ResourceManager.TILE_WIDTH;
    // 这里先传入占位尺寸，frameWidth/frameHeight 不能为0；贴图先缺省
    const tileImage: ImageBitmap | undefined = undefined;
    super(xTiles * 2, yTiles * 2, tileImage, fakeTileSize,
      fakeTileSize, ResourceManager.TILE_WIDTH / 2, ResourceManager.TILE_WIDTH / 2);
  }

  tick(): void {}
}