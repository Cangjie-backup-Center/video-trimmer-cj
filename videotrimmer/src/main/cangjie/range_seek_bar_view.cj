/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025-2025. All rights reserved.
 */
package videotrimmer

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import std.math.floor
import std.sync.Timer
import std.math.abs
import ohos.resource_manager.*

@Component
public class RangeSeekBarView {
    @Watch[watchRangSeekBarOption]
    @Link
    var mRangSeekBarOption: RangSeekBarOption
    @Watch[watchMediaPlayerStatus]
    @Link
    var mMediaPlayerStatus: MediaPlayerStatus
    @Link
    var mRangSeekBarListener: RangSeekBarListener
    @Link
    var thumbHandleIcon: AppResource

    @State
    var mediaIsPlaying: Bool = false

    @Link
    var scroller: Scroller

    // 可滑动组件的整体宽高 单位px
    @State
    var seekCompWidth: Float64 = 0.0
    @State
    var seekCompHeight: Float64 = 0.0

    // 左侧进度显示
    @State
    var leftText: String = "00:00:00"
    @State
    var leftTextPosition: Position = Position(0.0, 0.0)
    var leftTextWidth: Float64 = 60.0

    // 右侧进度显示
    @State
    var rightText: String = "00:00:00"
    @State
    var rightTextPosition: Position = Position(0.0, 0.0)
    var rightTextWidth: Float64 = 60.0

    // 进度条设置
    @State
    var topPaddingWidth: Float64 = 10.0
    @State
    var bottomPaddingWidth: Float64 = 10.0
    @State
    var transparentWidth: Float64 = 0.0

    @State
    var middenPosition: Position = Position(0.0, 0.0)

    // 红色进度条设置
    @State
    var showRedProgress: Bool = false
    @State
    var redLinePosition: Position = Position(0.0, 0.0)

    @State
    var leftThumbWidth: Float64 = 30.0
    @State
    var rightThumbWidth: Float64 = 30.0

    @State
    var leftThumbPosition: Position = Position(0.0, 0.0)
    @State
    var rightThumbPosition: Position = Position(0.0, 0.0)

    var touchEnable: Bool = true
    // 整个组件的宽度
    var componentMaxWidth: Float64 = 0.0
    // 整个组件的高度
    var componentMaxHeight: Float64 = 0.0

    // 左边可滑动条状物 左边间距
    var LEFT_PADDING: Float64 = 0.0
    // 右边可滑动条状物: Int64 右边间距
    var RIGHT_PADDING: Float64 = 0.0
    // 左右可滑动条状物 之间的最小间距
    var LEFT_RIGHT_PADDING_MIN: Float64 = 0.0
    // 左右可滑动条状物 之间的最大间距
    var LEFT_RIGHT_PADDING_MAX: Float64 = 0.0
    // 一秒钟所占的PX宽度
    var msPxAvg: Float64 = 0.0

    var TOUCH_LEFT_THUMB: Int64 = 1
    var TOUCH_RIGHT_THUMB: Int64 = 2
    var TOUCH_HOR_SCROLL: Int64 = 3
    var touchStatus: Int64 = TOUCH_HOR_SCROLL
    var touchXOld: Float64 = 0.0
    var touchDeltaX: Float64 = 0.0

    private var panOption: PanGestureOptions = PanGestureOptions(direction: PanDirection.Left | PanDirection.Right)
    private var speed: Float64 = 0.0

    // cangjie这边不能在这个类型上加@Watch
    // 4个值依次为上边距 下边距 左边距 右边距
    @State
    var componentRect: Array<Float64> = Array<Float64>(4, repeat: 0.0)
    @State
    var leftThumbRect: Array<Float64> = Array<Float64>(4, repeat: 0.0)
    @State
    var rightThumbRect: Array<Float64> = Array<Float64>(4, repeat: 0.0)

    protected override func aboutToAppear() {
        configUI()
    }

    func watchRangSeekBarOption() {
        configUI()
        initUIRange()
    }

    func watchMediaPlayerStatus() {
        showRedProgress = mMediaPlayerStatus.isPlaying
        touchEnable = !mMediaPlayerStatus.isPlaying
        redLinePosition = Position(leftThumbRect[2] + transparentWidth * mMediaPlayerStatus.redLineProgress,
            topPaddingWidth)
    }

    func build() {
        Column() {
            Stack() {
                Text(leftText)
                    .width(leftTextWidth)
                    .height(100.percent)
                    .textAlign(TextAlign.Start)
                    .fontColor(Color.WHITE)
                    .fontSize(12)
                    .position(x: leftTextPosition.x, y: leftTextPosition.y)

                Text(rightText)
                    .width(rightTextWidth)
                    .height(100.percent)
                    .textAlign(TextAlign.End)
                    .fontColor(Color.WHITE)
                    .fontSize(12)
                    .position(x: rightTextPosition.x, y: rightTextPosition.y)
            }
                .width(seekCompWidth)
                .height(15.percent)

            Stack() {
                Flex(FlexParams(direction: FlexDirection.Column, justifyContent: FlexAlign.SpaceBetween)) {
                    Row() {
                        
                    }
                        .width(100.percent)
                        .height(topPaddingWidth)
                        .backgroundColor(Color.WHITE)
                    Row() {
                        
                    }
                        .width(100.percent)
                        .height(bottomPaddingWidth)
                        .backgroundColor(Color.WHITE)
                }
                    .width(transparentWidth)
                    .height(100.percent)
                    .backgroundColor(Color.TRANSPARENT)
                    .position(x: middenPosition.x, y: middenPosition.y)

                Stack() {
                    
                }
                    .width(1)
                    .height(seekCompHeight - topPaddingWidth - bottomPaddingWidth)
                    .backgroundColor(Color.RED)
                    .position(x: redLinePosition.x, y: redLinePosition.y)
                    .visibility(if (showRedProgress) {
                        Visibility.Visible
                    } else {
                        Visibility.None
                    })

                Image(thumbHandleIcon)
                    .id("ivleftimage")
                    .objectFit(ImageFit.Fill)
                    .width(leftThumbWidth)
                    .height(100.percent)
                    .position(x: leftThumbPosition.x, y: leftThumbPosition.y)

                Image(thumbHandleIcon)
                    .id("ivrightimage")
                    .objectFit(ImageFit.Fill)
                    .width(rightThumbWidth)
                    .height(100.percent)
                    .position(x: rightThumbPosition.x, y: rightThumbPosition.y)
            }
                .width(seekCompWidth)
                .height(85.percent)
                .onAreaChange({
                    oldValue, newValue => seekCompHeight = newValue.height
                })
        }
            .width(100.percent)
            .height(100.percent)
            .enabled(touchEnable)
            .onAreaChange(
                {
                    oldValue, newValue =>
                    componentMaxWidth = newValue.width
                    componentMaxHeight = newValue.height
                    initUIRange()
                }
            )
            .parallelGesture(
                PanGesture(panOption)
                    .onActionStart(
                        {
                            event: GestureEvent =>
                            if (touchInThumb(event)) {
                                if (touchInLeftThumb(event)) {
                                    touchStatus = TOUCH_LEFT_THUMB
                                } else if (touchInRightThumb(event)) {
                                    touchStatus = TOUCH_RIGHT_THUMB
                                }
                            }

                            touchXOld = event.offsetX
                        }
                    )
                    .onActionUpdate(
                        {
                            event: GestureEvent =>
                            let touchXNew = event.offsetX
                            let deltax = touchXNew - touchXOld
                            if (touchStatus == TOUCH_LEFT_THUMB) {
                                leftThumbUpdate(deltax)
                            } else if (touchStatus == TOUCH_RIGHT_THUMB) {
                                rightThumbUpdate(deltax)
                            } else if (touchStatus == TOUCH_HOR_SCROLL) {
                                scrollUpdate(deltax)
                            }

                            touchDeltaX = deltax
                            touchXOld = event.offsetX
                        }
                    )
                    .onActionEnd(
                        {
                            event: GestureEvent =>
                            touchStatus = TOUCH_HOR_SCROLL
                            onRangeStopScrollChanged()
                        }
                    )
            )
            .parallelGesture(
                SwipeGesture(direction: SwipeDirection.Horizontal).onAction(
                    {
                        event: GestureEvent => speed = event.speed
                    //scrollFling(speed) // flinger效果暂时做不了,因为回调需要范围
                    }))
    }

    func configUI() {
        leftThumbWidth = mRangSeekBarOption.mThumbWidth
        rightThumbWidth = mRangSeekBarOption.mThumbWidth

        if (mRangSeekBarOption.mPaddingTopBottom > 0.0) {
            topPaddingWidth = mRangSeekBarOption.mPaddingTopBottom
            bottomPaddingWidth = mRangSeekBarOption.mPaddingTopBottom
        }
    }

    func initUIRange(): Unit {
        componentRect = [0.0, 0.0, componentMaxWidth, componentMaxHeight]
        leftThumbRect = [0.0, 0.0, leftThumbWidth, componentMaxHeight]
        leftThumbPosition = Position(Float64(leftThumbRect[0]), Float64(leftThumbRect[1]))
        leftTextPosition = Position(Float64(leftThumbRect[0]), Float64(leftThumbRect[1]))

        // TODO: 有一个mRangSeekBarOption是否存在的判断
        msPxAvg = ((componentMaxWidth - (leftThumbWidth + rightThumbWidth)) * 1000.0) / mRangSeekBarOption
            .mMaxCountRange
        LEFT_RIGHT_PADDING_MAX = ((mRangSeekBarOption.mMaxShootTime * 1.0) / mRangSeekBarOption.mMaxCountRange) * (componentMaxWidth -
            (leftThumbWidth + rightThumbWidth))
        LEFT_RIGHT_PADDING_MIN = ((mRangSeekBarOption.mMinShootTime * 1.0) / mRangSeekBarOption.mMaxCountRange) * (componentMaxWidth -
            (leftThumbWidth + rightThumbWidth))

        // 获取当前右边界
        var rightMax = mRangSeekBarOption.mRightProgressPos / 1000.0
        // 视频时间小于录制最大时间情况
        if (rightMax <= mRangSeekBarOption.mMaxShootTime) {
            // 最大距离需要重置为 视频时间
            LEFT_RIGHT_PADDING_MAX = ((rightMax * 1.0) / mRangSeekBarOption.mMaxCountRange) * (componentMaxWidth - (leftThumbWidth +
                rightThumbWidth))
        } else {
            rightMax = mRangSeekBarOption.mMaxShootTime
        }

        // 由于mMaxShootTime <= mMaxCountRange 所以这个值必定在 当前页面内
        let right2LeftDistance = rightMax * (msPxAvg / 1000.0)

        rightThumbRect = [leftThumbRect[2] + right2LeftDistance, 0.0,
            leftThumbRect[2] + right2LeftDistance + rightThumbWidth, componentMaxHeight]
        rightThumbPosition = Position(Float64(rightThumbRect[0]), Float64(rightThumbRect[1]))
        rightTextPosition = Position(Float64(rightThumbRect[2]) - this.rightTextWidth, Float64(rightThumbRect[1]))

        seekCompWidth = componentMaxWidth
        middenPosition = Position(Float64(leftThumbRect[2]), Float64(leftThumbRect[1]))

        transparentWidth = right2LeftDistance

        leftText = showThumbText(Float64(mRangSeekBarOption.mLeftProgressPos))

        rightText = showThumbText(min(mRangSeekBarOption.mRightProgressPos, mRangSeekBarOption.mMaxShootTime * 1000.0))
    }

    func leftThumbUpdate(deltaX: Float64): Unit {
        var deltaPx: Float64 = deltaX
        // 左边距
        if (deltaPx <= 0.0 && ((leftThumbRect[0] + deltaPx) <= LEFT_PADDING)) {
            deltaPx = LEFT_PADDING - leftThumbRect[0]
        }
        // 右边距
        if (deltaPx >= 0.0 && ((leftThumbRect[2] + deltaPx) >= (rightThumbRect[0] - LEFT_RIGHT_PADDING_MIN))) {
            deltaPx = (rightThumbRect[0] - LEFT_RIGHT_PADDING_MIN) - leftThumbRect[2]
        }

        // 左边界 新增与右thumb的最大边距
        if (deltaPx <= 0.0 && ((leftThumbRect[2] + deltaPx) <= (rightThumbRect[0] - LEFT_RIGHT_PADDING_MAX))) {
            deltaPx = (rightThumbRect[0] - LEFT_RIGHT_PADDING_MAX) - leftThumbRect[2]
        }

        let newArea = [
            (leftThumbRect[0] + deltaPx),
            leftThumbRect[1],
            (leftThumbRect[2] + deltaPx),
            leftThumbRect[3]
        ]

        leftThumbRect = newArea
        leftThumbPosition = Position(Float64(newArea[0]), Float64(newArea[1]))
        leftTextPosition = Position(Float64(newArea[0]), Float64(newArea[1]))
        middenPosition = Position(Float64(leftThumbRect[2]), Float64(leftThumbRect[1]))

        transparentWidth = rightThumbRect[0] - leftThumbRect[2]

        onRangeValueChanged()
    }

    func rightThumbUpdate(deltaX: Float64): Unit {
        var deltaPx: Float64 = deltaX

        // 右边距
        if (deltaPx >= 0.0 && ((rightThumbRect[2] + deltaPx) >= componentMaxWidth - RIGHT_PADDING)) {
            deltaPx = componentMaxWidth - RIGHT_PADDING - rightThumbRect[2]
        }
        // 左边距
        if (deltaPx <= 0.0 && ((rightThumbRect[0] + deltaPx) <= (leftThumbRect[2] + LEFT_RIGHT_PADDING_MIN))) {
            deltaPx = (leftThumbRect[2] + LEFT_RIGHT_PADDING_MIN) - rightThumbRect[0]
        }
        // 右边距 新增 与leftThumb最大距离
        if (deltaPx >= 0.0 && ((rightThumbRect[0] + deltaPx) >= (leftThumbRect[2] + LEFT_RIGHT_PADDING_MAX))) {
            deltaPx = (leftThumbRect[2] + LEFT_RIGHT_PADDING_MAX) - rightThumbRect[0]
        }

        let newArea = [
            (rightThumbRect[0] + deltaPx),
            rightThumbRect[1],
            (rightThumbRect[2] + deltaPx),
            rightThumbRect[3]
        ]

        rightThumbRect = newArea

        rightThumbPosition = Position(Float64(newArea[0]), Float64(newArea[1]))
        rightTextPosition = Position(Float64(newArea[2] - rightTextWidth), Float64(newArea[1]))
        middenPosition = Position(Float64(leftThumbRect[2]), Float64(leftThumbRect[1]))

        transparentWidth = rightThumbRect[0] - leftThumbRect[2]

        onRangeValueChanged()
    }

    func scrollUpdate(deltaX: Float64) {
        let deltaPx = -deltaX
        scroller.scrollBy(xOffset: deltaPx.px, yOffset: 0.px)
        onRangeValueChanged()
    }

    func onRangeValueChanged(): Unit {
        let x0: Float64 = scroller
            .currentOffset()
            .xOffset
        let start: Float64 = x0 + Float64(leftThumbRect[2]) - Float64(leftThumbWidth)
        let end: Float64 = start + Float64(transparentWidth)

        let startTime: Float64 = start * 1000000.0 / Float64(msPxAvg)
        leftText = showThumbText(startTime)
        let endTime: Float64 = end * 1000000.0 / Float64(msPxAvg)
        rightText = showThumbText(endTime)

        mRangSeekBarListener.onRangeSeekBarValuesChanged(startTime, endTime)
    }

    func onRangeStopScrollChanged(): Unit {
        let x0: Float64 = scroller
            .currentOffset()
            .xOffset
        let start: Float64 = x0

        // 计算开始位置
        var startPosition: Float64 = start * 1000.0 / Float64(msPxAvg)
        startPosition = max(0.0, floor(startPosition))

        // 计算结束位置
        var endPosition: Float64 = startPosition + Float64(mRangSeekBarOption.mMaxCountRange) + 5.0
        let maxEnd: Float64 = floor(Float64(mRangSeekBarOption.mRightProgressPos) / 1000.0)
        endPosition = min(maxEnd, endPosition)

        mRangSeekBarListener.onRangeSeekBarScrollChanged(startPosition, endPosition)
    }

    func scrollFling(speed: Float64): Unit {
        let nowX: Float64 = scroller
            .currentOffset()
            .xOffset
        let nowY: Float64 = scroller
            .currentOffset()
            .yOffset

        let direction = if (touchDeltaX > 0.0) {
            -1
        } else {
            1
        }

        Timer.once(
            (abs(speed) * 0.2 + 1.0) * Duration.millisecond,
            {
                => onRangeValueChanged()
            }
        )
    }

    func touchInThumb(event: GestureEvent): Bool {
        if (touchInLeftThumb(event) || touchInRightThumb(event)) {
            return true
        } else {
            return false
        }
    }

    func touchInLeftThumb(event: GestureEvent): Bool {
        let pointX: Float64 = event
            .fingerList[0]
            .localX
        let pointY: Float64 = event
            .fingerList[0]
            .localY
        return pointInArea(pointX, pointY, leftThumbRect)
    }

    func touchInRightThumb(event: GestureEvent): Bool {
        let pointX: Float64 = event
            .fingerList[0]
            .localX
        let pointY: Float64 = event
            .fingerList[0]
            .localY
        return pointInArea(pointX, pointY, rightThumbRect)
    }

    func pointInArea(x: Float64, y: Float64, area: Array<Float64>): Bool {
        if (area.size == 4) {
            if (x >= area[0] && x <= area[2]) {
                return true
            } else {
                return false
            }
        } else {
            return false
        }
    }

    func showThumbText(time: Float64): String {
        return TimeUtils.msToHHMMSS(time)
    }
}
