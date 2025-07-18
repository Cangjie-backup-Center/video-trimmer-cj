/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025-2025. All rights reserved.
 */
package videotrimmer

import std.math.floor
import std.math.round
import std.convert.*

public class TimeUtils {
    static func msToHHMMSS(timeMs: Float64): String {
        var hours = floor(timeMs / (3600.0 * 1000.0))
        var hourStr = "${hours.toString()}:"
        if (hours < 10.0) {
            hourStr = "0${hourStr}"
        }
        var minSecTime = Int64(timeMs) % (3600 * 1000)
        var minutes = floor(Float64(minSecTime) / (60.0 * 1000.0))
        var minStr = "${minutes.toString()}:"
        if (minutes < 10.0) {
            minStr = "0${minStr}"
        }
        var seconds = Float64(Int64(timeMs) % (60 * 1000))
        seconds = round(seconds)
        seconds = floor(seconds / 1000.0) // 最后除以1000 再次floor 精确度到小数点后3位
        var secStr = seconds.toString()
        if (seconds < 10.0) {
            secStr = "0${secStr}"
        }

        var s = Float64.parse("0.0")
        return "${hourStr}${minStr}${secStr}"
    }
}
