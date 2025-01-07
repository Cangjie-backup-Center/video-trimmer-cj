/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_floatingmenu4cj

import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos.base.LengthProp
import ohos.animator.*
import std.math.*
import ohos.image.Image as MultiImage
import ohos.image.Component as ImageComponent
import ohos.image.InitializationOptions
import ohos.image.PixelMapFormat
import ohos.image.PixelMap
import ohos.image.createPixelMap
import ohos.image.Size as UniqueImageSize
import kit.UIKit.*

interface RangSeekBarListener {
  func onRangeSeekBarValuesChanged(minValue: Int64, maxValue: Int64) : Unit;
  func onRangeSeekBarScrollChanged(startPosition:Int64, endPosition:Int64) : Unit;
}

public struct MediaPlayerStatus {
    public let redLineProgress: Int64; // [0,1]
    public let isPlaying: Bool; // true播放 false暂停

    public init(redLineProgress: Int64, isPlaying: Bool){
        this.redLineProgress = redLineProgress
        this.isPlaying = isPlaying
    }
}

public struct RangSeekBarOption {
    public let mLeftProgressPos: Int64;
    public let mRightProgressPos: Int64;
    // 最小时间 比如一屏幕10张图 间隔10s, 现在最小时间是3s,那么leftThumb和rightThumb的最小间隔是3张图宽度
    public let mMinShootTime: Int64;
    // 最大时间 约束了右侧thumb和左侧thumb的距离
    public let mMaxShootTime: Int64;

    // 一屏幕展示最大图片数量, 一张图是1s,如果最大数量是20, 最大时间是10s，那么 rightThumb 距离 leftThumb 就是屏幕的10/20
    // 需要保证mMaxCountRange <= mMaxShootTime 否则右侧的thumb会出界
    public let mMaxCountRange: Int64;
    public let mThumbWidth: Int64;
    public let mPaddingTopBottom: Int64;

    public init(mLeftProgressPos : Int64, mRightProgressPos : Int64, mMinShootTime: Int64, mMaxShootTime: Int64, mMaxCountRange: Int64, mThumbWidth: Int64, mPaddingTopBottom: Int64){
        this.mLeftProgressPos = mLeftProgressPos
        this.mRightProgressPos = mRightProgressPos
        this.mMinShootTime = mMinShootTime
        this.mMaxShootTime = mMaxShootTime
        this.mMaxCountRange = mMaxCountRange
        this.mThumbWidth = mThumbWidth
        this.mPaddingTopBottom = mPaddingTopBottom
    }
}

@Component
public class RangeSeekBarView {
    @State var mRangSeekBarOption: RangSeekBarOption = RangSeekBarOption(0, 10, 3, 10, 10, 30, 10);
//    @Watch[watchRangSeekBarOption]
//    @Link
//    var mRangSeekBarListener: RangSeekBarListener;
//    func watchRangSeekBarOption() {
//        this.configUI()
//        this.initUIRange()
//    }

    @Watch[watchMediaPlayerStatus]
    @Link
    var mMediaPlayerStatus: MediaPlayerStatus = MediaPlayerStatus(0, false);
    func watchMediaPlayerStatus() {
        this.showRedProgress = this.mMediaPlayerStatus.isPlaying;
        this.touchEnable = !this.mMediaPlayerStatus.isPlaying
        this.redLinePosition = Position(Float64(this.leftThumbRect[2] + this.transparentWidth * this.mMediaPlayerStatus.redLineProgress), Float64(this.topPaddingWidth))
        if (this.showRedProgress) {
            this.isVisible = Visibility.Visible
        }
    }
    var leftThumbWidth: Int64 = 30;
    var rightThumbWidth: Int64 = 30;
    var topPaddingWidth: Int64 = 10;
    var bottomPaddingWidth: Int64 = 10;
    var transparentWidth: Int64 = 0;
    // 可滑动组件的整体宽度
    var seekCompWidth: Int64 = 0;
    // 可滑动组件的整体高度
    var seekCompHeight: Int64 = 0;
    // 整个组件的宽度
    var componentMaxWidth: Int64 = 0;
    // 整个组件的高度
    var componentMaxHeight: Int64 = 0;
    // 当前组件的rect left top right bottom
    var componentRect: ObservedArrayList<Int64> = ObservedArrayList<Int64>();
    var leftThumbRect: ObservedArrayList<Int64> = ObservedArrayList<Int64>();
    var rightThumbRect: ObservedArrayList<Int64> = ObservedArrayList<Int64>();
    let TOUCH_LEFT_THUMB = 1;
    let TOUCH_RIGHT_THUMB = 2;
    let TOUCH_HOR_SCROLL = 3;
    var touchStatus: Int64 = TOUCH_HOR_SCROLL
    let touchXOld = 0;
    let touchDeltaX = 0;
    var leftThumbPosition: Position = Position(0.0, 0.0);
    var rightThumbPosition: Position = Position(0.0, 0.0);
    var middenPosition: Position = Position(0.0, 0.0);
    var redLinePosition: Position = Position(0.0, 0.0);

    // 左边可滑动条状物 左边间距
    let LEFT_PADDING = 0;
    // 右边可滑动条状物 右边间距
    let RIGHT_PADDING = 0;
    // 左右可滑动条状物 之间的最小间距
    var LEFT_RIGHT_PADDING_MIN = 0;
    // 左右可滑动条状物 之间的最大间距
    var LEFT_RIGHT_PADDING_MAX = 0;

    // 一秒钟所占的PX宽度
    var msPxAvg: Int64 = 0;
    @State var scroller: Scroller = Scroller();
    var speed: Int64 = 0;
    var touchEnable: Bool = true;

    var isVisible: Visibility = Visibility.None

    func configUI() {
        this.leftThumbWidth = this.mRangSeekBarOption.mThumbWidth
        this.rightThumbWidth = this.mRangSeekBarOption.mThumbWidth
        this.topPaddingWidth = this.mRangSeekBarOption.mPaddingTopBottom
        this.bottomPaddingWidth = this.mRangSeekBarOption.mPaddingTopBottom
    }
//    private panOption: PanGestureOptions = new PanGestureOptions({ direction: PanDirection.Left | PanDirection.Right })
    var leftText: String = '00:00:00'
    var rightText: String = '00:00:10'
    var leftTextPosition: Position = Position(0.0, 0.0);
    var rightTextPosition: Position = Position(0.0, 0.0);
    var showRedProgress: Bool = false;
    var leftTextWidth: Int64 = 60;
    var rightTextWidth: Int64 = 60;

    func build(){
        Column() {
          Stack (){
            Text(this.leftText)
              .width(this.leftTextWidth)
              .height('100%')
              .textAlign(TextAlign.Start)
              .position(x: this.leftTextPosition.x, y: this.leftTextPosition.y)
              .fontSize(12)
              .fontColor(Color.WHITE)

            Text(this.rightText)
              .width(this.rightTextWidth)
              .height('100%')
              .textAlign(TextAlign.End)
              .position(x: this.rightTextPosition.x, y: this.rightTextPosition.y)
              .fontSize(12)
              .fontColor(Color.WHITE)
          }
          .width(this.seekCompWidth)
          .height('15%')

      Stack(){

    Flex(FlexParams(direction:FlexDirection.Column, justifyContent: FlexAlign.SpaceBetween)){

              Row() {
              }
              .width('100%')
              .height(this.topPaddingWidth)
              .backgroundColor(Color.WHITE)

              Row() {
              }
              .width('100%')
              .height(this.bottomPaddingWidth)
              .backgroundColor(Color.WHITE)
        }
        .width(this.transparentWidth)
        .height('100%')
        .backgroundColor(Color.TRANSPARENT)
        .position(x: this.middenPosition.x, y: this.middenPosition.y)

        Stack() {
        }
        .width(1)
        .height(this.seekCompHeight - this.topPaddingWidth - this.bottomPaddingWidth)
        .backgroundColor(Color.RED)
        .visibility(this.isVisible)
        .position(x: this.redLinePosition.x, y: this.redLinePosition.y)

        Image(@r(app.media.ic_video_thumb_handle))
          .objectFit(ImageFit.Fill)
          .width(this.leftThumbWidth)
          .height('100%')
          .position(x: this.leftThumbPosition.x, y: this.leftThumbPosition.y)
        Image(@r(app.media.ic_video_thumb_handle))
          .objectFit(ImageFit.Fill)
          .width(this.leftThumbWidth)
          .height('100%')
          .position(x: this.rightThumbPosition.x , y: this.rightThumbPosition.y)

      }
      .width(this.seekCompWidth)
      .height('85%')
      .onAreaChange({oldValue, newValue =>
        this.seekCompHeight = Int64(newValue.height)
      })

    }
    .width('100%')
    .height('100%')
    .enabled(this.touchEnable)
    .onAreaChange({oldValue, newValue =>
      this.componentMaxWidth = Int64(newValue.width);
      this.componentMaxHeight = Int64(newValue.height);
    this.initUIRange()

    })

//    .parallelGesture(
//      PanGesture(this.panOption)
//        .onActionStart((event!: GestureEvent) => {
//          if (this.touchInThumb(event)) {
//            if (this.touchInLeftThumb(event)) {
//              this.touchStatus = this.TOUCH_LEFT_THUMB;
//            } else if (this.touchInRightThumb(event)) {
//              this.touchStatus = this.TOUCH_RIGHT_THUMB
//            }
//          }
//
//          this.touchXOld = this.clearUndefined(event?.offsetX)
//        })
//        .onActionUpdate((event?: GestureEvent) => {
//          let touchXNew:number = this.clearUndefined(event?.offsetX);
//          let deltax:number = touchXNew - this.touchXOld;
//          if (this.touchStatus == this.TOUCH_LEFT_THUMB) {
//            this.leftThumbUpdate(deltax)
//          } else if (this.touchStatus == this.TOUCH_RIGHT_THUMB) {
//            this.rightThumbUpdate(deltax)
//          } else if (this.touchStatus == this.TOUCH_HOR_SCROLL) {
//            this.scrollUpdate(deltax)
//          }
//
//          this.touchDeltaX = deltax
//          this.touchXOld = this.clearUndefined(event?.offsetX);
//
//        })
//        .onActionEnd((event?: GestureEvent) => {
//          this.touchStatus = this.TOUCH_HOR_SCROLL
//          this.onRangeStopScrollChanged()
//          console.log('dodo onActionEnd touchDeltax =' + this.touchDeltaX)
//
//        })
//    )
//    .parallelGesture(
//      SwipeGesture({ direction: SwipeDirection.Horizontal })
//        .onAction((event?: GestureEvent) => {
//          this.speed = this.clearUndefined(event?.speed)
//          console.log('dodo SwipeGesture onAction speed =' + this.speed)
//        })
//    )
    }
    func leftThumbUpdate(deltaX: Int64) {
        var deltaPx = deltaX
        // 左边距
        if (deltaPx <= 0 && ((this.leftThumbRect[0] + deltaPx) <= this.LEFT_PADDING)) {
          deltaPx = this.LEFT_PADDING - this.leftThumbRect[0]
        }

        // 右边距
        if (deltaPx >= 0 && ((this.leftThumbRect[2] + deltaPx) >= (this.rightThumbRect[0] - this.LEFT_RIGHT_PADDING_MIN))) {
          deltaPx = (this.rightThumbRect[0] - this.LEFT_RIGHT_PADDING_MIN) - this.leftThumbRect[2];
        }

        // 左边界 新增与右thumb的最大边距
        if (deltaPx <= 0 && ((this.leftThumbRect[2] + deltaPx) <= (this.rightThumbRect[0] - this.LEFT_RIGHT_PADDING_MAX))) {
          deltaPx = (this.rightThumbRect[0] - this.LEFT_RIGHT_PADDING_MAX) - this.leftThumbRect[2];
        }


        let newArea = [
          (this.leftThumbRect[0] + deltaPx),
        this.leftThumbRect[1],
          (this.leftThumbRect[2] + deltaPx),
        this.leftThumbRect[3]]

        this.leftThumbRect = ObservedArrayList<Int64>(newArea);
        this.leftThumbPosition = Position(Float64(newArea[0]), Float64(newArea[1]));
        this.leftTextPosition = Position(Float64(newArea[0]), Float64(newArea[1]));

        this.middenPosition = Position(Float64(this.leftThumbRect[2]), Float64(this.leftThumbRect[1]))
        this.transparentWidth = this.rightThumbRect[0] - this.leftThumbRect[2];

        this.onRangeValueChanged()

    }

    func showThumbText(time: Float64): String {
        return TimeUtils.msToHHMMSS(time)
    }

    func onRangeValueChanged() {
        let x0:Float64 = this.scroller.currentOffset().xOffset;
        let start: Float64 = x0 + Float64(this.leftThumbRect[2] - this.leftThumbWidth);
        let end: Float64 = start + Float64(this.transparentWidth);

        let startTime : Float64 = start * 1000000.0 / Float64(this.msPxAvg)
        this.leftText = this.showThumbText(startTime)


        let endTime:Float64 = end * 1000000.0 / Float64(this.msPxAvg)
        this.rightText = this.showThumbText(endTime)

//        if (this.mRangSeekBarListener) {
//          this.mRangSeekBarListener.onRangeSeekBarValuesChanged(startTime, endTime)
//        }
    }
    func onRangeStopScrollChanged(){
        let x0:Float64 = this.scroller.currentOffset().xOffset;
        let start:Float64 = x0

        // 计算开始位置
        var startPosition : Float64 = start * 1000.0 / Float64(this.msPxAvg)
        startPosition = max(0.0, floor(startPosition));


        // 计算结束位置
        var endPosition : Float64 = startPosition + Float64(this.mRangSeekBarOption.mMaxCountRange) + 5.0
        let maxEnd : Float64 = floor(Float64(this.mRangSeekBarOption.mRightProgressPos)/1000.0)
        endPosition = min(maxEnd, endPosition)

//        if (this.mRangSeekBarListener) {
//          this.mRangSeekBarListener.onRangeSeekBarScrollChanged(startPosition, endPosition)
//        }

    }
    func rightThumbUpdate(deltaX: Int64) {
        var deltaPx = deltaX

        // 右边距
        if (deltaPx >= 0 && ((this.rightThumbRect[2] + deltaPx) >= this.componentMaxWidth - this.RIGHT_PADDING)) {
          deltaPx = this.componentMaxWidth - this.RIGHT_PADDING - this.rightThumbRect[2];
        }

        // 左边距
        if (deltaPx <= 0 && ((this.rightThumbRect[0] + deltaPx) <= (this.leftThumbRect[2] + this.LEFT_RIGHT_PADDING_MIN))) {
          deltaPx = (this.leftThumbRect[2] + this.LEFT_RIGHT_PADDING_MIN) - this.rightThumbRect[0]
        }
        // 右边距 新增 与leftThumb最大距离
        if (deltaPx >= 0 && ((this.rightThumbRect[0] + deltaPx) >= (this.leftThumbRect[2] + this.LEFT_RIGHT_PADDING_MAX))) {
          deltaPx = (this.leftThumbRect[2] + this.LEFT_RIGHT_PADDING_MAX) - this.rightThumbRect[0]
        }

        let newArea = [
          (this.rightThumbRect[0] + deltaPx),
        this.rightThumbRect[1],
          (this.rightThumbRect[2] + deltaPx),
        this.rightThumbRect[3]]

        this.rightThumbRect = ObservedArrayList<Int64>(newArea);
        this.rightThumbPosition = Position(Float64(newArea[0]), Float64(newArea[1]))
        this.rightTextPosition = Position(Float64(newArea[2] - this.rightTextWidth), Float64(newArea[1]))


        this.middenPosition = Position(Float64(this.leftThumbRect[2]), Float64(this.leftThumbRect[1]))
        this.transparentWidth = this.rightThumbRect[0] - this.leftThumbRect[2]

        this.onRangeValueChanged()
    }
    func scrollFling(speed: Float64) {

        let nowX:Float64 = this.scroller.currentOffset().xOffset
        let nowY:Float64 = this.scroller.currentOffset().yOffset
        AppLog.info('dodo scrollFling nowX =' + nowX.toString() + " nowY=" + nowY.toString() + " speed=" + speed.toString())

        var direction = 1.0;
        if (this.touchDeltaX > 0){
            direction = -1.0;
        }
        this.scroller.scrollTo(
            xOffset: nowX + speed * 0.2 * direction,
            yOffset: nowY,
            duration: abs(speed) * 0.2,
            curve: Curve.Linear
        )
        Timer.once((abs(speed) * 0.2 + 1.0) * Duration.second) { =>
            spawn(Main) {
                this.onRangeValueChanged()
            }
        }
    }

    func scrollUpdate(deltaX: Float64) {
        var deltaPx = -deltaX
        this.scroller.scrollBy(xOffset: deltaPx, yOffset: 0.0)
        this.onRangeValueChanged()
    }
//    func touchInThumb(event!: GestureEvent): Bool {
//        if (this.touchInLeftThumb(event) || this.touchInRightThumb(event)) {
//          return true
//        } else {
//          return false
//        }
//    }
//    func touchInLeftThumb(event!: GestureEvent): Bool {
//        AppLog.info('dodo touchInLeftThumb')
//        let pointX:Int64 = this.clearUndefined(event?.fingerList[0].localX)
//        let pointY:Int64 = this.clearUndefined(event?.fingerList[0].localY)
//        return this.pointInArea(pointX, pointY, this.leftThumbRect)
//    }
//
//    func touchInRightThumb(event!: GestureEvent): Bool {
//        AppLog.info('dodo touchInRightThumb');
//        let pointX : Int64 = this.clearUndefined(event.fingerList[0].localX)
//        let pointY : Int64 = this.clearUndefined(event.fingerList[0].localY)
//        return this.pointInArea(pointX, pointY, this.rightThumbRect)
//    }
    func pointInArea(x: Int64, y: Int64, area: Array<Int64>): Bool {
        AppLog.info('dodo x=' + x.toString() + " y=" + y.toString() + " area =" + area.toString())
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

    protected override func aboutToAppear() {
        this.configUI()
    }

    func initUIRange(){
        this.componentRect = ObservedArrayList<Int64>([0, 0, this.componentMaxWidth, this.componentMaxHeight]);

        this.leftThumbRect = ObservedArrayList<Int64>([0, 0, this.leftThumbWidth, this.componentMaxHeight]);
        this.leftThumbPosition = Position(Float64(this.leftThumbRect[0]), Float64(this.leftThumbRect[1]))
        this.leftTextPosition = Position(Float64(this.leftThumbRect[0]), Float64(this.leftThumbRect[1]))


        this.msPxAvg = ((this.componentMaxWidth - (this.leftThumbWidth + this.rightThumbWidth)) * 1000) / this.mRangSeekBarOption.mMaxCountRange
        this.LEFT_RIGHT_PADDING_MAX = ((this.mRangSeekBarOption.mMaxShootTime * 1) / this.mRangSeekBarOption.mMaxCountRange) * (this.componentMaxWidth - (this.leftThumbWidth + this.rightThumbWidth));
        this.LEFT_RIGHT_PADDING_MIN = ((this.mRangSeekBarOption.mMinShootTime * 1) / this.mRangSeekBarOption.mMaxCountRange) * (this.componentMaxWidth - (this.leftThumbWidth + this.rightThumbWidth));


        // 获取当前右边界
        var rightMax = this.mRangSeekBarOption.mRightProgressPos / 1000
        // 视频时间小于录制最大时间情况
        if (rightMax <= this.mRangSeekBarOption.mMaxShootTime) {
          // 最大距离需要重置为 视频时间
          this.LEFT_RIGHT_PADDING_MAX = ((rightMax * 1) / this.mRangSeekBarOption.mMaxCountRange) * (this.componentMaxWidth - (this.leftThumbWidth + this.rightThumbWidth));
        } else {
          rightMax = this.mRangSeekBarOption.mMaxShootTime
        }

        // 由于mMaxShootTime <= mMaxCountRange 所以这个值必定在 当前页面内
        let right2LeftDistance = rightMax * (this.msPxAvg / 1000)

        this.rightThumbRect = ObservedArrayList<Int64>([this.leftThumbRect[2] + right2LeftDistance, 0, this.leftThumbRect[2] + right2LeftDistance + this.rightThumbWidth, this.componentMaxHeight])
        this.rightThumbPosition = Position(Float64(this.rightThumbRect[0]), Float64(this.rightThumbRect[1]))
        this.rightTextPosition = Position(Float64(this.rightThumbRect[2] - this.rightTextWidth), Float64(this.rightThumbRect[1]))

        this.seekCompWidth = this.componentMaxWidth;
        this.middenPosition = Position(Float64(this.leftThumbRect[2]), Float64(this.leftThumbRect[1]))


        this.transparentWidth = right2LeftDistance;

        this.leftText = this.showThumbText(Float64(this.mRangSeekBarOption.mLeftProgressPos))

        this.rightText = this.showThumbText(min(Float64(this.mRangSeekBarOption.mRightProgressPos), Float64(this.mRangSeekBarOption.mMaxShootTime * 1000)))
    }

    func clearUndefined(num:Option<Int64>){
        if(num == Option.None){
            return 0;
        }
        return num.getOrThrow();
    }
}