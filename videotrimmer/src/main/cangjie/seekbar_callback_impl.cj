/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025-2025. All rights reserved.
 */
package videotrimmer

public class SeekBarCallBackImpl <: RangSeekBarListener {
    private var mValueChanged: Option<(Float64, Float64) -> Unit> = Option<(Float64, Float64) -> Unit>.None
    private var mScrollChanged: Option<(Float64, Float64) -> Unit> = Option<(Float64, Float64) -> Unit>.None

    public init(valueChanged: Option<(Float64, Float64) -> Unit>, scrollChanged: Option<(Float64, Float64) -> Unit>) {
        this.mValueChanged = valueChanged
        this.mScrollChanged = scrollChanged
    }

    public override func onRangeSeekBarValuesChanged(minValue: Float64, maxValue: Float64): Unit {
        if (let Some(i) <- mValueChanged) {
            i(minValue, maxValue)
        }
    }

    public override func onRangeSeekBarScrollChanged(startPosition: Float64, endPosition: Float64): Unit {
        if (let Some(i) <- mScrollChanged) {
            i(startPosition, endPosition)
        }
    }
}
