

export default class Resources{
  public static TILE_WIDTH:number=60;
  public static BATTLE_FIELD_X:number = 0;
  public static BATTLE_FIELD_Y:number = 0;
  private static tileImage:ImageBitmap

  private static images: ImageBitmap [] = [
    new ImageBitmap('raw/img00.jpeg'),
    new ImageBitmap('raw/img01.jpeg'),
    new ImageBitmap('raw/img02.jpeg'),
    new ImageBitmap('raw/img03.jpeg'),
    new ImageBitmap('raw/img04.jpeg'),
    new ImageBitmap('raw/img05.jpeg'),
    new ImageBitmap('raw/img06.jpeg'),
    new ImageBitmap('raw/img07.jpeg'),
    new ImageBitmap('raw/img08.jpeg'),
    new ImageBitmap('raw/img09.jpeg'),
    new ImageBitmap('raw/img10.jpeg'),
    new ImageBitmap('raw/img11.jpeg'),
    new ImageBitmap('raw/img12.png'),
    new ImageBitmap('raw/img13.png'),
    new ImageBitmap('raw/img14.png'),
    new ImageBitmap('raw/img15.jpeg'),
    new ImageBitmap('raw/img16.jpeg'),
    new ImageBitmap('raw/img17.jpeg'),
    new ImageBitmap('raw/img18.png'),
    new ImageBitmap('raw/img19.jpeg'),
    new ImageBitmap('raw/img20.jpeg'),
    new ImageBitmap('raw/img21.png'),
    new ImageBitmap('raw/img22.jpeg'),
    new ImageBitmap('raw/img23.jpeg'),
    new ImageBitmap('raw/img24.jpeg'),
    new ImageBitmap('raw/img25.jpeg'),
    new ImageBitmap('raw/img26.jpeg'),
    new ImageBitmap('raw/img27.jpeg'),
    new ImageBitmap('raw/guidebee.png'),
    new ImageBitmap('raw/ip.png'),
  ]
  public static loaded:boolean = false;
  private static settings: RenderingContextSettings = new RenderingContextSettings(true)

  public static loadResources(){
    let t:ImageBitmap = Resources.images[5]
    let offCanvas:OffscreenCanvas = new OffscreenCanvas(t.width * 6, t.height)
    let g = offCanvas.getContext("2d", Resources.settings)
    let imgWidth = 0;
    for(let i=5;i<10;i++){
      t = Resources.images[i];
      g.drawImage(Resources.images[i],imgWidth,0);
      imgWidth+=t.width;
    }
    Resources.tileImage = g.transferToImageBitmap()
    for(let i=5;i<10;i++){
      Resources.images[i]=null!;
    }

    Resources.loaded = true;
  }

  public static getTileImage():ImageBitmap{
    return Resources.tileImage;
  }

  public static getImage(index:number):ImageBitmap{
    return Resources.images[index];
  }

}