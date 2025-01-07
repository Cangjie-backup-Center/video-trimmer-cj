/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_floatingmenu4cj
import std.collection.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos.base.LengthProp
import ohos.animator.*

@Component
class VideoThumbListView {
  @State var mVideoThumbOption: VideoThumbOption = VideoThumbOption()
  @State var scroller: Scroller = Scroller()
    func build(){
        Column() {
          List( space: 0, initialIndex: 0, scroller: this.scroller ) {
            ForEach(this.mVideoThumbOption.videoThumbs, itemGeneratorFunc: {item: ThumbContent, _:Int64 =>
              ListItem() {
                Image(item.pixelMap.getOrThrow())
                  .width(this.mVideoThumbOption.videoThumbWidth)
                  .height('100%')
              }
              .width(this.mVideoThumbOption.videoThumbWidth)
              .height('100%')
              .backgroundColor(item.frameBackground)
            })
          }
          .listDirection(Axis.Horizontal) // 排列方向
          .height('100%')
          .width("100%")
          .scrollBar(BarState.Off)
        }.width('100%').height('100%')

    }
}

public struct ThumbContent {
    var framePlaceholder: Option<PixelMap>;
    var frameBackground: UInt32;
    var pixelMap: Option<PixelMap>;

    public init(framePlaceholder!: Option<PixelMap> = Option.None, frameBackground!: UInt32 = 0x00000, pixelMap!: Option<PixelMap> = Option.None){
        this.framePlaceholder = framePlaceholder
        this.frameBackground = frameBackground
        this.pixelMap = pixelMap
    }
}

public class VideoThumbOption {
    var videoThumbs: ArrayList<ThumbContent>;
    var videoThumbWidth: Int64;

    public init(videoThumbs!: ArrayList<ThumbContent> = ArrayList<ThumbContent>(), videoThumbWidth!: Int64 = 30){
        this.videoThumbs = videoThumbs
        this.videoThumbWidth = videoThumbWidth
    }
}