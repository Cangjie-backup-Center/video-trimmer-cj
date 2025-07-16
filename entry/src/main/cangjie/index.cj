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


@Entry
@Component
class EntryView {
    var dialogController: CustomDialogController = CustomDialogController(CustomDialogControllerOptions(builder: MyDialog()))

    var videoPlay: AppResource = @r(app.media.startIcon)
    var videoPause: AppResource = @r(app.media.startIcon)
    var videoThumbHandle: AppResource = @r(app.media.startIcon)

    // 最大剪辑时长
    var maxTime: Float64 = 0.0
    // 最小剪辑时长
    var minTime: Float64 = 0.0
    // 同屏显示数量
    var maxCountRange: Float64 = 0.0

    // 缩略图宽度
    var thumbWidth: Float64 = 0.0
    // ?
    var padWidth: Float64 = 0.0
    // 帧背景颜色
    var frameBackground: Color = Color.BLACK
    // 帧占位
    var framePlaceholder: ?PixelMap = None
    // 源文件路径
    var filePath: String = ""
    // 裁剪后生成的文件路径
    var outPath: String = ""

    @State
    var videoTrimmerOption: VideoTrimmerOption = VideoTrimmerOption()


    protected override func aboutToAppear() {
    	var tempOption: VideoTrimmerOption = VideoTrimmerOption()
        videoTrimmerOption = tempOption
        // TODO:本地图片通过 imageSource 生成一张 pixelmap，赋值给占位图
        framePlaceholder = None
        // 更新其他配置信息
        updateOptions()
    }

    protected override func aboutToDisappear() {

    }

    @State
    var message: String = "Hello Cangjie"
    func build() {
        Row {
            Column {
//                VideoTrimmerView(videoTrimmerOption: videoTrimmerOption, videoPlayIcon: videoPlay, videoPauseIcon: videoPause, videoThumbHandleIcon: videoThumbHandle)
            }.width(100.percent)
        }.height(100.percent)
    }

    func updateOptions(): Unit {
    	var tempOption: VideoTrimmerOption = VideoTrimmerOption()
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
        tempOption.framePlaceholder = framePlaceholder
        tempOption.srcFilePath = filePath

        videoTrimmerOption = tempOption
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

}

@CustomDialog
class MyDialog {
    var controller: Option<CustomDialogController> = Option.None
    func build() {
        Row(60) {
            Button("cancel").onClick { evt =>
                controller?.close()
            }

            Button("confirm").onClick { evt =>
                controller?.close()
            }
        }.height(500.px)
    }
}
