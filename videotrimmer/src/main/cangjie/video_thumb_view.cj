/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025-2025. All rights reserved.
 */
package videotrimmer

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*

// 缩略图展示
@Component
class VideoThumbListView {
    @Link
    var thumbOption: VideoThumbOption = VideoThumbOption()
    @State
    var scroller: Scroller = Scroller()

    func build() {
        Column() {
            List(space: 0, initialIndex: 0, scroller: scroller) {
                ForEach(
                    thumbOption.getVideoThumbs(),
                    itemGeneratorFunc: {
                        item: ThumbContent, index: Int64 => ListItem() {
                            Image(item.getframePixel().getOrThrow())
                                .width(thumbOption.getVideoThumbWidth())
                                .height(100.percent)
                        }
                    }
                )
            }.listDirection(Axis.Horizontal).width(100.percent).height(100.percent).scrollBar(BarState.Off)
        }.width(100.percent).height(100.percent)
    }
}
