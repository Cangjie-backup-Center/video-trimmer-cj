/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_floatingmenu4cj

import std.collection.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos.base.LengthProp
import ohos.animator.*


@Observed
public class VideoTrimmerOption {
  @Publish var srcFilePath:String = '';
//  @Publish var listener:VideoTrimListener = {
//    onStartTrim(){},
//    onFinishTrim(outputFile:string){},
//    onCancel(){}
//  };


//  @Publish var loadFrameListener:VideoLoadFramesListener={
//    onStartLoad(){},
//    onFinishLoad(){}
//  }

  // 10秒
  @Publish var VIDEO_MAX_TIME: Int64 = 10;

  // 最小剪辑时间3s
  @Publish var VIDEO_MIN_TIME: Int64 = 3;

  // seekBar的区域内一共有多少张图片
  @Publish var MAX_COUNT_RANGE: Int64 = 10;
  @Publish var THUMB_WIDTH: Int64 = 30;
  @Publish var PAD_LINE_WIDTH: Int64 = 10;
  @Publish var framePlaceholder:PixelMap
  @Publish var frameBackground:String
//  @Publish var context:common.UIAbilityContext
}