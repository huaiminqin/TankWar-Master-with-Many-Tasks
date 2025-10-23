import { Layer } from "./Layer";

export class TiledLayer extends Layer{

  constructor(cols:number, rows:number,img:ImageBitmap, frameWidth:number,frameHeight:number, tileWidth:number, tileHeight:number) {
    super(0, 0, cols * tileWidth, rows * tileHeight, true)
  }

  paint(g: CanvasRenderingContext2D): void {
    throw new Error("Method not implemented.");
  }

  tick(): void {
    throw new Error("Method not implemented.");
  }



}