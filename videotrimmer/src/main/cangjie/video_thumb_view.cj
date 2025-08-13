/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025-2025. All rights reserved.
 */
package videotrimmer

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos.resource_manager.__GenerateResource__

// 缩略图展示
@Component
class VideoThumbListView {
    @Link
    var thumbOption: VideoThumbOption = VideoThumbOption(videoThumbWidth: 0.0,
        videoThumbs: ObservedArrayList<ThumbContent>())
    @Link
    var scroller: Scroller

    func build() {
        Column() {
            List(space: 0, initialIndex: 0, scroller: scroller) {
                ForEach(
                    thumbOption.getVideoThumbs(),
                    itemGeneratorFunc: {
                        item: ThumbContent, index: Int64 => ListItem() {
                            if (item
                                .getframePixel()
                                .isSome()) {
                                Image(item
                                    .getframePixel()
                                    .getOrThrow())
                                    .width(thumbOption.getVideoThumbWidth())
                                    .height(100.percent)
                                    .objectFit(ImageFit.Fill)
                            } else {
                                Image(@r(app.media.startIcon))
                                    .width(thumbOption.getVideoThumbWidth())
                                    .height(100.percent)
                                    .objectFit(ImageFit.ScaleDown)
                            }
                        }
                            .width(thumbOption.videoThumbWidth)
                            .height(100.percent)
                            .backgroundColor(item.frameBackground)
                    }
                )
            }
                .listDirection(Axis.Horizontal)
                .width(100.percent)
                .height(100.percent)
                .scrollBar(BarState.Off)
        }
            .width(100.percent)
            .height(100.percent)
    }
}
