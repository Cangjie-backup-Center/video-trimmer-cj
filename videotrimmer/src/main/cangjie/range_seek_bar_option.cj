/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025-2025. All rights reserved.
 */
package videotrimmer

import ohos.state_manage.*
import ohos.state_macro_manage.*

public class RangSeekBarOption {
    public var mLeftProgressPos: Float64 = 0.0
    public var mRightProgressPos: Float64 = 10.0
    // 最小时间 比如一屏幕10张图 间隔10s, 现在最小时间是3s,那么leftThumb和rightThumb的最小间隔是3张图宽度
    public var mMinShootTime: Float64 = 3.0
    // 最大时间 约束了右侧thumb和左侧thumb的距离
    public var mMaxShootTime: Float64 = 10.0

    // 一屏幕展示最大图片数量, 一张图是1s,如果最大数量是20, 最大时间是10s，那么 rightThumb 距离 leftThumb 就是屏幕的10/20
    // 需要保证mMaxCountRange <= mMaxShootTime 否则右侧的thumb会出界
    public var mMaxCountRange: Float64 = 10.0
    public var mThumbWidth: Float64 = 30.0
    public var mPaddingTopBottom: Float64 = 10.0

    public init(leftProgressPos: Float64, rightProgressPos: Float64, minShootTime: Float64, maxShootTime: Float64,
        maxCountRange: Float64, thumbWidth: Float64, paddingTopBottom: Float64) {
        this.mLeftProgressPos = leftProgressPos
        this.mRightProgressPos = rightProgressPos
        this.mMinShootTime = minShootTime
        this.mMaxShootTime = maxShootTime
        this.mMaxCountRange = maxCountRange
        this.mThumbWidth = thumbWidth
        this.mPaddingTopBottom = paddingTopBottom
    }

    public init() {}
}

@Observed
public class MediaPlayerStatus {
    @Publish
    public var isPlaying: Bool = false
    @Publish
    public var redLineProgress: Float64 = 0.0 //范围是 0-1
}

public interface RangSeekBarListener {
    func onRangeSeekBarValuesChanged(minValue: Float64, maxValue: Float64): Unit
    func onRangeSeekBarScrollChanged(startPosition: Float64, endPosition: Float64): Unit
}
