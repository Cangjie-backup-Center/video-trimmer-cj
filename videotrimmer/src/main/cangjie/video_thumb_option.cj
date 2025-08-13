/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025-2025. All rights reserved.
 */
package videotrimmer

import std.collection.ArrayList
import ohos.image.PixelMap
import ohos.base.Color
import ohos.state_manage.*
import ohos.state_macro_manage.*

@Observed
public class VideoThumbOption {
    @Publish
    var videoThumbs: ObservedArrayList<ThumbContent>
    @Publish
    var videoThumbWidth: Float64

    public func getVideoThumbs(): ObservedArrayList<ThumbContent> {
        return videoThumbs
    }

    public func getVideoThumbWidth(): Float64 {
        return videoThumbWidth
    }
}

@Observed
public class ThumbContent {
    @Publish
    var framePlaceholder: Option<PixelMap>
    @Publish
    var frameBackground: Color
    @Publish
    var pixelMap: Option<PixelMap>

    public func getFramePlaceholder(): Option<PixelMap> {
        return framePlaceholder
    }

    public func getFrameBackground(): Color {
        return frameBackground
    }

    public func getframePixel(): Option<PixelMap> {
        return pixelMap
    }
}
