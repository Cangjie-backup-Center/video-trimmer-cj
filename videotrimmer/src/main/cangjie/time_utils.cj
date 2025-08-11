/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025-2025. All rights reserved.
 */
package videotrimmer

import std.math.floor
import std.math.round
import std.convert.*

public class TimeUtils {
    static func msToHHMMSS(timeMs: Float64): String {
        var hours = Int64(floor(timeMs / (3600.0 * 1000.0)))
        var hourStr = "${hours.toString()}:"
        if (hours < 10) {
            hourStr = "0${hourStr}"
        }else{
            hourStr = hours.toString()
        }
        var minSecTime = Int64(timeMs) % (3600 * 1000)
        var minutes = Int64(floor(Float64(minSecTime) / (60.0 * 1000.0)))
        var minStr = "${minutes.toString()}:"
        if (minutes < 10) {
            minStr = "0${minStr}"
        }else{
            minStr = minutes.toString()
        }
        var seconds = Float64(Int64(timeMs) % (60 * 1000))
        seconds = round(seconds)
        var secondsInt = Int64(floor(seconds / 1000.0)) // 最后除以1000 再次floor 精确度到小数点后3位
        var secStr = secondsInt.toString()
        if (secondsInt < 10) {
            secStr = "0${secStr}"
        }else{
            secStr = secondsInt.toString()
        }
        return "${hourStr}${minStr}${secStr}"
    }
}
