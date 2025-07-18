/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025-2025. All rights reserved.
 */
package videotrimmer

import std.collection.ArrayList
import ohos.image.PixelMap
import ohos.base.Color

public class VideoThumbOption {
    var videoThumbs: ArrayList<ThumbContent>
    var videoThumbWidth: Float64

    public init(videoThumbs!: ArrayList<ThumbContent> = ArrayList<ThumbContent>(), videoThumbWidth!: Float64 = 30.0) {
        this.videoThumbs = videoThumbs
        this.videoThumbWidth = videoThumbWidth
    }

    public func getVideoThumbs(): ArrayList<ThumbContent> {
    	return videoThumbs
    }

    public func getVideoThumbWidth(): Float64 {
    	return videoThumbWidth
    }
}

public struct ThumbContent {
    var framePlaceholder: Option<PixelMap>
    var frameBackground: Color
    var pixelMap: Option<PixelMap>

    public init(framePlaceholder!: Option<PixelMap> = Option.None, frameBackground!: Color = Color.BLACK,
        pixelMap!: Option<PixelMap> = Option.None) {
        this.framePlaceholder = framePlaceholder
        this.frameBackground = frameBackground
        this.pixelMap = pixelMap
    }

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
