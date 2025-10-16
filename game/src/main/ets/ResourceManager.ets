

export default class ResourceManager{
  public static TILE_WIDTH:number=24;
  public static BATTLE_FIELD_X:number = 0;
  public static BATTLE_FIELD_Y:number = 0;

  private static tileImage:ImageBitmap

  public static getTileImage():ImageBitmap{
    return ResourceManager.tileImage;
  }

}