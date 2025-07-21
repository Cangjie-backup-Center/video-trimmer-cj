/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025-2025. All rights reserved.
 */
package videotrimmer

import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos.image.PixelMap
import std.collection.ArrayList
import ohos.base.Color

public class VideoTrimmerOption {
    // 10秒？ 最大剪辑时间？
    public var VIDEO_MAX_TIME: Float64 = 10.0
    // 最小剪辑时间3s
    public var VIDEO_MIN_TIME: Float64 = 3.0
    // seekBar的区域内一共有多少张图片
    public var MAX_COUNT_RANGE: Float64 = 10.0
    // 缩略图宽度
    public var THUMB_WIDTH: Float64 = 30.0
    // 缩略图集合
    var thumbArray: ArrayList<PixelMap> = ArrayList<PixelMap>()

    // ?
    public var PAD_LINE_WIDTH: Float64 = 10.0
    // 源文件路径
    public var srcFilePath: String = ""
    // 帧占位图？
    public var framePlaceholder: ?PixelMap = None
    // 帧背景色？
    public var frameBackground: Color = Color.BLACK

    // 开始获取帧数据时调用
    public var onStartLoad: () -> Unit = { => }
    // 帧数据获取完成时调用
    public var onFinishLoad: () -> Unit = { => }

    // 开始裁剪时调用
    public var onStartTrim: () -> Unit = { => }
    // 裁剪结束时调用, isSuccess表示是否成功, 成功时path路径可用, 失败时path路径为空
    public var onFinishTrim: (Bool, String) -> Unit = { isSuccess, trimPath => }
    // 用户取消时调用
    public var onCancel: () -> Unit = { => }

    public init() {
    	
    }
}
