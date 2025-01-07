/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_floatingmenu4cj

interface VideoTrimListener {
     func onStartTrim(): Unit;
     func onFinishTrim(outputFile: String):Unit;
     func onCancel(): Unit;
}