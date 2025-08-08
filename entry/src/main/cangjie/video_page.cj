/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025-2025. All rights reserved.
 */
package ohos_app_cangjie_entry

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos.image.PixelMap
import videotrimmer.*
import ohos.router.Router
import ohos.hilog.Hilog
import ohos.resource_manager.*
import stdx.encoding.json.*
import std.convert.*
import ohos.prompt_action.PromptAction

@Entry
@Component
class VideoPageView {
    var dialogController: CustomDialogController = CustomDialogController(CustomDialogControllerOptions(builder: MyDialog()))
    var videoPlay: AppResource = @r(app.media.ic_video_pause_black)
    var videoPause: AppResource = @r(app.media.ic_video_play_black)
    var videoThumbHandle: AppResource = @r(app.media.ic_video_thumb_handle)

    // 最大剪辑时长
    var maxTime: Float64 = 0.0
    // 最小剪辑时长
    var minTime: Float64 = 0.0
    // 同屏显示数量
    var maxCountRange: Float64 = 0.0

    // 缩略图宽度
    var thumbWidth: Float64 = 0.0
    // 上下缩略图边界广度
    var padWidth: Float64 = 0.0
    // 帧背景颜色
    var frameBackground: Color = Color.BLACK
    // 是否使用占位图
    var isUsePlaceholder: Bool = false
    // 帧占位
    var framePlaceholder: ?PixelMap = None
    // 源文件路径
    var filePath: String = ""
    // 裁剪后生成的文件路径
    var outPath: String = ""

    @State
    var videoTrimmerOption: VideoTrimmerOption = VideoTrimmerOption()
    @State
    var aboutToAppearOver: Bool = false

    protected override func aboutToAppear() {
        // 获取上一界面传递的参数
        var routerData = Router.getParams()
        if (let Some(params) <- routerData) {
            getRouterDate(params)
        }
        // 更新配置信息
        updateOptions()
    }

    protected override func aboutToDisappear(): Unit {
    }

    @State
    var message: String = "Hello Cangjie"
    func build() {
        Column {
            if (aboutToAppearOver) {
                VideoTrimmerView(videoTrimmerOption: videoTrimmerOption,globalContext: getGlobalAbilityContext() , videoPlayIcon: videoPlay, videoPauseIcon: videoPause, videoThumbHandleIcon: videoThumbHandle)
            } else {
            }
        }.width(100.percent).height(100.percent)
    }

    func updateOptions(): Unit {
    	var tempOption: VideoTrimmerOption = VideoTrimmerOption()

        tempOption.srcFilePath = "/data/storage/el2/base/haps/entry/files/input.mp4"

        // 5个监听方法赋值
        tempOption.onStartTrim = onStartTrim
        tempOption.onFinishTrim = onFinishTrim
        tempOption.onCancel = onCancel
        tempOption.onStartLoad = onStartLoad
        tempOption.onFinishLoad = onFinishLoad

        // 其他参数赋值
        tempOption.VIDEO_MAX_TIME = maxTime
        tempOption.VIDEO_MIN_TIME = minTime
        tempOption.MAX_COUNT_RANGE = maxCountRange
        tempOption.THUMB_WIDTH = thumbWidth
        tempOption.PAD_LINE_WIDTH = padWidth
        tempOption.frameBackground = frameBackground
        if (isUsePlaceholder) {
        	tempOption.framePlaceholder = framePlaceholder
        } else {
        	tempOption.framePlaceholder = None
        }
        
        tempOption.srcFilePath = filePath
        videoTrimmerOption = tempOption
        aboutToAppearOver = true
    }


    // 监听方法 -----------------
    func onStartTrim() {
        Hilog.error(0, "video", "-------> 开始裁剪")
        dialogController.`open`()
    }

    func onFinishTrim(isSuccess: Bool, trimPath!: String = "") {
        // 打印裁剪后的保存路径
        Hilog.error(0, "video", "-------> 裁剪成功 path = ${outPath}")
        if (isSuccess) {
        	outPath = trimPath
        }
        dialogController.close()
        PromptAction.showToast(message: "裁剪成功 path = ${outPath}")
    }

    func onCancel() {
        Hilog.error(0, "video", "-------> 用户取消")
        Router.back()
    }

    func onStartLoad() {
        Hilog.error(0, "video", "-------> 开始获取帧数据")
        dialogController.`open`()
    }

    func onFinishLoad() {
        Hilog.error(0, "video", "-------> 获取帧数据结束")
        dialogController.close()
    }

    // 处理上一界面传递的参数
    func getRouterDate(params: String): Unit {
        var paramsJson: JsonObject = JsonObject.fromStr(params).asObject()
        if (let Some(value) <- paramsJson.get("maxTime")) {
            var tmpString = Float64.tryParse(value.toString())
            if (let Some(tmpFloat) <- tmpString) {
                maxTime = tmpFloat
            }
        }

        if (let Some(value) <- paramsJson.get("minTime")) {
            var tmpString = Float64.tryParse(value.toString())
            if (let Some(tmpFloat) <- tmpString) {
                minTime = tmpFloat
            }
        }

        if (let Some(value) <- paramsJson.get("maxCountRange")) {
            var tmpString = Float64.tryParse(value.toString())
            if (let Some(tmpFloat) <- tmpString) {
                maxCountRange = tmpFloat
            }
        }

        if (let Some(value) <- paramsJson.get("thumbWidth")) {
            var tmpString = Float64.tryParse(value.toString())
            if (let Some(tmpFloat) <- tmpString) {
                thumbWidth = tmpFloat
            }
        }

        if (let Some(value) <- paramsJson.get("padWidth")) {
            var tmpString = Float64.tryParse(value.toString())
            if (let Some(tmpFloat) <- tmpString) {
                padWidth = tmpFloat
            }
        }

        if (let Some(value) <- paramsJson.get("thumbWidth")) {
            var tmpString = Float64.tryParse(value.toString())
            if (let Some(tmpFloat) <- tmpString) {
                thumbWidth = tmpFloat
            }
        }

        if (let Some(value) <- paramsJson.get("isUsePlaceholder")) {
            var tmpString = Bool.tryParse(value.toString())
            if (let Some(tmpBool) <- tmpString) {
                isUsePlaceholder = tmpBool
            }
        }

    }
}

@CustomDialog
class MyDialog {
    var controller: Option<CustomDialogController> = Option.None
    func build() {
        Stack() {
            Column() {
                LoadingProgress().color(Color.BLUE).width(100)
            }
        }.width(200).height(200)
    }
}
