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
import kit.ArkWeb.*
import kit.AudioKit.*
import kit.BasicServicesKit.*
import ohos.hilog.*

const TAG: String = 'MediaDemo VideoPlayer:';

//public class mRangSeekBarListener <: RangSeekBarListener {
//    func onRangeSeekBarValuesChanged (minValue: Int64, maxValue:Int64) {
//      // TODO 视频裁剪 和 预览的时间范围
//      AppLog.info("dodo RangSeekBarListener minValue=" + minValue.toString() + "  maxValue=" + maxValue.toString())
//      this.pause()
//      this.isPausePreview = true;
//      // 裁剪时间段
//      this.startTruncationTime = floor(minValue);
//      this.endTruncationTime = floor(maxValue);
//
//      this.mMediaPlayerStatus = {
//        isPlaying: false,
//        redLineProgress: 0
//      }
//      this.seekTo(this.startTruncationTime)
//    }
//    func onRangeSeekBarScrollChanged (startPos: Int64, endPos: Int64) {
//      AppLog.info("dodo RangSeekBarListener onRangeSeekBarScrollChanged startPos=" + startPos.toString() + "  endPos=" + endPos.toString())
//      let videoThumbs = this.mVideoThumbOption.videoThumbs
//      if (videoThumbs == undefined) {
//        for (let i = 0; i < this.mDuration; i = i + 1000) {
//          let temp = new ThumbContent();
//          if (this.videoTrimmerOption.framePlaceholder) {
//            temp.framePlaceholder = this.videoTrimmerOption.framePlaceholder
//          }
//          if (this.videoTrimmerOption.frameBackground) {
//            temp.frameBackground = this.videoTrimmerOption.frameBackground
//          }
//          videoThumbs.push(temp)
//        }
//      }
//
//
//      let reqStartPos = 0;
//      for (var i = startPos; i <= endPos; i = i + 1) {
//        if (i < videoThumbs.length && videoThumbs[i] && !videoThumbs[i].pixelMap) {
//          reqStartPos = i;
//          break;
//        } else {
//          continue;
//        }
//      }
//
//      if (reqStartPos > 0) {
//        this.videoTrimmerOption.loadFrameListener.onStartLoad()
//        let reqCount = endPos - reqStartPos + 1;
//        let count = 0;
//        let callBack: ICallBack = {
//          callBackResult: (code: number) => {
//            if (code == 0) {
//              // 请求新的帧数据
//              let frameCallBack: IFrameCallBack = {
//                callBackResult: async (data: ArrayBuffer, timeUs: number) => {
//                  const imageSource: image.ImageSource = image.createImageSource(data)
//
//                  let videoThumbWidth = vp2px((this.mSeekBarWidth - 2 * this.THUMB_WIDTH) / this.MAX_COUNT_RANGE)
//                  let videoThumbHeight = vp2px(this.mSeekBarHeight)
//
//                  let decodingOptions: image.DecodingOptions = {
//                    sampleSize: 1,
//                    editable: true,
//                    desiredSize: { width: videoThumbWidth, height: videoThumbHeight },
//                    desiredPixelFormat: image.PixelMapFormat.RGBA_8888
//                  }
//
//                  imageSource.createPixelMap(decodingOptions).then(px => {
//                    let second = timeUs / 1000000
//
//                    let framePos = reqStartPos + count;
//                    if (second == framePos) {
//                      console.log('dodo second=' + second + ' timeUs=' + timeUs)
//                      videoThumbs[second].pixelMap = px;
//                      this.updateList(videoThumbs)
//                      count++
//                      imageSource.release()
//                    } else {
//                      console.log('dodo framePos=' + framePos + ' timeUs=' + timeUs)
//                      videoThumbs[framePos].pixelMap = px;
//                      this.updateList(videoThumbs)
//                      count++
//                      imageSource.release()
//                    }
//
//                    if (count == reqCount) {
//                      this.videoTrimmerOption.loadFrameListener.onFinishLoad()
//                    }
//                  })
//                }
//              }
//              let startTime = reqStartPos * 1000000 + ''
//              let endTime = endPos * 1000000 + ''
//              MP4Parser.getFrameAtTimeRang(startTime, endTime, MP4Parser.OPTION_CLOSEST, frameCallBack)
//            }
//          }
//        }
//        MP4Parser.setDataSource(this.videoTrimmerOption.srcFilePath, callBack)
//      }
//    }
//  }


@Component
public class VideoTrimmerView {
    @Watch[watchVideoTrimmerOption]
    @Link
    var videoTrimmerOption: VideoTrimmerOption;
    func watchVideoTrimmerOption() {
        AppLog.info('watchVideoTrimmerOption')
        this.configUIInfo()
        this.isPausePreview = true
        this.waitLoadedInitAVPlayer();
    }
    var hintText: String = "Drag to select the clip you want to publish within 10 seconds";
    var mLeftProgressPos: Int64 = 0;
    var mRightProgressPos: Int64 = 10;
    var mRedProgressBarPos: Int64 = 0;
    var mVideoParentHeight: Int64 = 0;
    var mVideoParentWidth: Int64 = 0;
    var mSeekBarWidth: Int64 = 0;
    var mSeekBarHeight: Int64 = 0;
    // 视频总时长
    var mDuration: Int64 = 0;
    // 是否是restore
    var isFromRestore: Bool = false;
    @State var scroller: Scroller = Scroller();
    var ratio: Float64 = 1.0;
    var currentTime: String = '0';
    var durationTimeText: String = '100';
    var setValue: Int64 = 0;
    var isLoop: Bool = false;
    var videoName: String = '';
    var isSpeed: Bool = false;
    var descriptionValue: String = '';
    var isBuffering: Bool = false;
    var speedTag: Int64 = 1;
    var scaleTag: Int64 = 0;

    let rendererInfo = AudioRendererInfo(
        StreamUsage.STREAM_USAGE_VOICE_COMMUNICATION, 0)
    let streamInfo = AudioStreamInfo(
        AudioChannel.CHANNEL_1,
        AudioEncodingType.ENCODING_TYPE_RAW,
        AudioSampleFormat.SAMPLE_FORMAT_S16LE,
        AudioSamplingRate.SAMPLE_RATE_44100)
    let options = AudioRendererOptions(rendererInfo, streamInfo)
    let avPlayer = createAudioRenderer(options)

    private var surfaceID: String = '';
//    private var mXcomponentController: XComponentController = XComponentController();

    private var isLoaded: Bool = false;
    private var isTrimming: Bool = false;
    var VIDEO_MAX_TIME: Int64 = 10; // 10秒
    var VIDEO_MIN_TIME: Int64 = 3; // 最小剪辑时间3s
    var MAX_COUNT_RANGE: Int64 = 10; //seekBar的区域内一共有多少张图片
    var THUMB_WIDTH: Int64 = 30;
    var PAD_LINE_WIDTH: Int64 = 10;
    var mVideoThumbOption: VideoThumbOption = VideoThumbOption(videoThumbWidth: 0, videoThumbs: ArrayList<ThumbContent>())
    var mRangSeekBarOption: RangSeekBarOption = RangSeekBarOption(0, 10*1000, 3, 10, 10, 30, 10)

    var mMediaPlayerStatus: MediaPlayerStatus = MediaPlayerStatus(0, false)
    var startTruncationTime: Int64 = 0;
    var endTruncationTime: Int64 = 0;

    protected override func aboutToAppear() {
        this.VIDEO_MAX_TIME = 10; // 最大剪辑10秒
        this.VIDEO_MIN_TIME = 3; // 最小剪辑时间3s
        this.MAX_COUNT_RANGE = 10; //seekBar的区域内一共有多少张图片
        this.THUMB_WIDTH = 30; // 滑动thumb宽度
        this.PAD_LINE_WIDTH = 10; // 滑动thumb 的 高度padding
        this.configUIInfo()
        this.isPausePreview = true
        this.waitLoadedInitAVPlayer();
    }

    protected override func onBackPress(){
        this.releaseAvPlayer()
        return false
    }

    func releaseAvPlayer() {
        this.setOffCallback();
        this.avPlayer.stop();
        this.avPlayer.release();
    }

    func configUIInfo() {

        this.VIDEO_MAX_TIME = this.videoTrimmerOption.VIDEO_MAX_TIME
        this.VIDEO_MIN_TIME = this.videoTrimmerOption.VIDEO_MIN_TIME
        this.MAX_COUNT_RANGE = this.videoTrimmerOption.MAX_COUNT_RANGE
        this.THUMB_WIDTH = this.videoTrimmerOption.THUMB_WIDTH
        this.PAD_LINE_WIDTH = this.videoTrimmerOption.PAD_LINE_WIDTH

        // 限制max_count_range的图片最小宽度1vp
        if (this.mSeekBarWidth > 0) {
            let maxVp = (this.mSeekBarWidth - 2 * this.THUMB_WIDTH)
            if (this.MAX_COUNT_RANGE > maxVp) {
                this.MAX_COUNT_RANGE = maxVp
            }

            // check 限制最大截取时间不超过 MAX_COUNT_RANGE
            if (this.VIDEO_MAX_TIME > this.MAX_COUNT_RANGE) {
                this.VIDEO_MAX_TIME = this.MAX_COUNT_RANGE
            }
        }


        // 滑动条设置
        if (this.mVideoParentWidth > 0) {
            let thumbLimitHigh = Float64(this.mVideoParentWidth) * 0.15
            let thumbLimitLow = 6
            if (Float64(this.THUMB_WIDTH) > thumbLimitHigh) {
                this.THUMB_WIDTH = Int64(thumbLimitHigh)
            }
            if (this.THUMB_WIDTH < thumbLimitLow) {
                this.THUMB_WIDTH = thumbLimitLow
            }
        }

        // 滑动条上下边框设置
        if (this.mVideoParentHeight > 0) {
            let padLimitHigh = 20
            let padLimitLow = 2
            if (this.PAD_LINE_WIDTH < padLimitLow) {
                this.PAD_LINE_WIDTH = padLimitLow
            }
            if (this.PAD_LINE_WIDTH > padLimitHigh) {
                this.PAD_LINE_WIDTH = padLimitHigh
            }
        }


        AppLog.info('dodo configUIInfo this.VIDEO_MAX_TIME=' + this.VIDEO_MAX_TIME.toString() + "  this.VIDEO_MIN_TIME=" +
        this.VIDEO_MIN_TIME.toString() +
        ' this.MAX_COUNT_RANGE=' + this.MAX_COUNT_RANGE.toString() + '  this.THUMB_WIDTH=' + this.THUMB_WIDTH.toString() +
        '  this.PAD_LINE_WIDTH=' + this.PAD_LINE_WIDTH.toString())
    }

    protected override func aboutToDisappear(){
//                MP4Parser.stopGetFrame();
        AppLog.info('dodo' + 'aboutToDisappear success');
        this.setOffCallback();
        try {
            // 参考createAudioRenderer创建实例
            this.avPlayer.stop();
        } catch (e: BusinessException) {
            Hilog.error(0, "stop", "errCode: ${e.code}, errMessage: ${e.message}")
        }
        this.avPlayer.stop();
        this.avPlayer.release();
    }
    func timeUpdate() {
//        this.avPlayer?.on('timeUpdate', (time: Int64) => {
//          console.log('dodo' + 'timeUpdate called: time is :' + time);
//          console.log('dodo' + 'timeUpdate called: currentTime is :' + this.avPlayer?.currentTime);
//
//
//          if (!this.isPausePreview) {
//            // 播放占比情况
//            if (this.avPlayer != undefined) {
//              this.mRedProgressBarPos = (this.avPlayer?.currentTime - this.startTruncationTime) * (1.0) /
//                (this.endTruncationTime - this.startTruncationTime)
//            }
//            if (this.mRedProgressBarPos <= 0) {
//              this.mRedProgressBarPos = 0
//            }
//            if (this.mRedProgressBarPos >= 1) {
//              this.mRedProgressBarPos = 1
//            }
//
//            this.mMediaPlayerStatus = {
//              isPlaying: true,
//              redLineProgress: this.mRedProgressBarPos
//            }
//          }
//
//
//          // 当播放的时间大于等于截止时间时候 停止播放
//          if (this.avPlayer != undefined && this.avPlayer.currentTime >= this.endTruncationTime) {
//            this.isPausePreview = true
//            this.pause();
//            this.seekTo(this.startTruncationTime)
//            this.mMediaPlayerStatus = {
//              isPlaying: false,
//              redLineProgress: 0
//            }
//          }
//
//        })
    }
    func setErrorCallback() {
        this.avPlayer.on(AudioRendererCallbackType.AR_MARK_PEACH, ErrorCallBack())
    }
    func setOffCallback() {
//        if (this && this.avPlayer) {
//            this.avPlayer?.off('volumeChange');
//            this.avPlayer?.off('endOfStream');
//            this.avPlayer?.off('seekDone');
//            this.avPlayer?.off('durationUpdate');
//            this.avPlayer?.off('speedDone');
//            this.avPlayer?.off('bitrateDone');
//            this.avPlayer?.off('bufferingUpdate');
//            this.avPlayer?.off('startRenderFrame');
//            this.avPlayer?.off('videoSizeChange');
//            this.avPlayer?.off('audioInterrupt');
//            this.avPlayer?.off('availableBitrates');
//            this.avPlayer?.off('error');
//            this.avPlayer?.off('stateChange');
//        }
    }
    func setSurfaceID() {
//        this.avPlayer.surfaceId = this.surfaceID;
    }
    func setSourceInfo() {
//        if (this && this.avPlayer) {
//          // 音量变化回调函数
//          this.avPlayer?.on('volumeChange', (vol: number) => {
//            console.log('dodo' + 'volumeChange success,and new volume is :' + vol);
//          });
//          // 视频播放结束触发回调
//          this.avPlayer?.on('endOfStream', () => {
//            console.log('dodo' + 'endOfStream success');
//          });
//          // seek操作回调函数
//          this.avPlayer?.on('seekDone', (seekDoneTime: number) => {
//            console.log('dodo' + 'seekDone success,and seek time is:' + seekDoneTime);
//          });
//          // 视频总时长上报函数
//          this.avPlayer?.on('durationUpdate', (duration: number) => {
//            console.log('dodo' + 'durationUpdate success,and durationUpdate is:' + duration);
//          });
//          // 设置倍速播放回调函数
//          this.avPlayer?.on('speedDone', (speed: number) => {
//            console.log('dodo' + 'speedDone success,and speed value is:' + speed);
//            console.log('dodo' + 'speed state is :' + this.getState());
//          });
//          // bitrate设置成功回调函数
//          this.avPlayer?.on('bitrateDone', (bitrate: number) => {
//            console.log('dodo' + 'bitrateDone success,and bitrate value is:' + bitrate);
//          });
//          // 缓冲上报回调函数
//          this.avPlayer?.on('bufferingUpdate', (infoType: media.BufferingInfoType, value: number) => {
//            console.log('dodo' + 'bufferingUpdate success,and infoType value is:' + infoType + ', value is :' + value);
//          });
//          // 首帧上报回调函数
//          this.avPlayer?.on('startRenderFrame', () => {
//            console.log('dodo' + 'startRenderFrame success');
//          });
//          // 视频宽高上报回调函数
//          this.avPlayer?.on('videoSizeChange', (width: number, height: number) => {
//            console.log('dodo' + 'videoSizeChange success,and width is:' + width + ', height is :' + height);
//          });
//          // 焦点上报回调函数
//          this.avPlayer?.on('audioInterrupt', (info: audio.InterruptEvent) => {
//            // 触发焦点上报后调用暂停接口暂停播放
//            this.pause();
//            console.log('dodo' + 'audioInterrupt success,and InterruptEvent info is:' + JSON.stringify(info));
//          });
//          // HLS上报所有支持的比特率
//          this.avPlayer?.on('availableBitrates', (bitrates: Array<number>) => {
//            console.log('dodo' + 'availableBitrates success,and availableBitrates length is:' + bitrates.length);
//          });
//        }
    }

    var isNext = true;
    func setStateChangeCallback(){
//    if (this && this.avPlayer) {
//      this.avPlayer?.on('stateChange', async (state, reason) => {
//        console.log('dodo' + 'stateChange callback function is triggered,state is:' + state + ',reason is :' + reason);
//        switch (state) {
//          case 'idle':
//            console.log('dodo' + 'state idle called');
//            break;
//          case 'initialized':
//            console.log('dodo' + 'state initialized called');
//            if (this.isNext) {
//              this.setSurfaceID();
//              await this.avPlayer?.prepare();
//            }
//            break;
//          case 'prepared':
//            // 设置焦点上报类型
//            if (this.avPlayer != undefined) {
//              this.avPlayer.audioInterruptMode = audio.InterruptMode.INDEPENDENT_MODE;
//            }
//            this.videoPrepared()
//            console.log('dodo' + 'state prepared called ：' + this.getCurrentTime());
//            if (!this.isPausePreview) {
//              this.play();
//            }
//            this.isNext = false;
//            break;
//          case 'playing':
//            console.log('dodo' + 'state playing called');
//            break;
//          case 'paused':
//            console.log('dodo' + 'state paused called');
//            break;
//          case 'completed':
//            console.log('dodo' + 'state completed called');
//            this.isPausePreview = true
//            this.pause();
//            this.seekTo(this.startTruncationTime)
//            this.mRedProgressBarPos = 0
//            this.mMediaPlayerStatus = {
//              isPlaying: false,
//              redLineProgress: this.mRedProgressBarPos
//            }
//            break;
//          case 'stopped':
//            console.log('dodo' + 'state stopped called');
//            break;
//          case 'released':
//            console.log('dodo' + 'state released called');
//            break;
//          case 'error':
//            console.log('dodo' + 'state error called');
//            break;
//          default:
//            console.log('dodo' + 'unkown state :' + state);
//            break;
//        }
//      })
//    }
  }
      func createAVPlayer() {
//        console.log('dodo' + 'createAVPlayer start');
//        let ret = false;
//        if (this.avPlayer !== undefined) {
//          await this.avPlayer?.release();
//          this.avPlayer = undefined;
//        }
//        this.avPlayer = await media.createAVPlayer();
//        if (this.avPlayer !== undefined) {
//          ret = true;
//        }
//        this.avPlayer.url = this.fdPath;
//        console.log('dodo' + 'createAVPlayer end');
//        return ret;
    }
//    func play(){
//        AppLog.info('dodo' + 'start to play');
//        if (this.avPlayer) {
//          this.avPlayer?.play();
//        } else {
//          AppLog.info('dodo' + ' pause() must init avplayer');
//        }
//    }
  // 暂停接口
  func pause(){
    AppLog.info('dodo' + 'start to pause');
//    if (this.avPlayer) {
//      this.avPlayer?.pause();
//    } else {
//      console.log('dodo' + ' pause() must init avplayer');
//    }
  }
      func setSpeed(speedValue: Int64) {
    AppLog.info('dodo' + 'set speed value is:' + speedValue.toString());
//    switch (speedValue) {
//      case 0:
//        this.avPlayer?.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_0_75_X);
//        break;
//      case 1:
//        this.avPlayer?.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_1_00_X);
//        break;
//      case 2:
//        this.avPlayer?.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_1_25_X);
//        break;
//      case 3:
//        this.avPlayer?.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_1_75_X);
//        break;
//      case 4:
//        this.avPlayer?.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_2_00_X);
//        break;
//      default:
//        console.log('dodo' + 'no this mode speed:' + speedValue);
//        break;
//    }
  }
    func setScaleType(sacleValue: Int64) {
//        AppLog.info('dodo' + 'set videoScaleType value is:' + sacleValue.toString());
//        match (sacleValue) {
//          case 0 =>
//            if (this.avPlayer != undefined) {
//              this.avPlayer.videoScaleType = media.VideoScaleType.VIDEO_SCALE_TYPE_FIT;
//            }
//          case 1 =>
//            if (this.avPlayer != undefined) {
//              this.avPlayer.videoScaleType = media.VideoScaleType.VIDEO_SCALE_TYPE_FIT_CROP;
//            }
//          case _ =>
//            AppLog.info('dodo' + 'no this mode videoScaleType:' + sacleValue);
//        }
  }
  func getCurrentTime(){
//    if (this.avPlayer != undefined) {
//      return this.avPlayer?.currentTime;
//    }
//    return 0;
  }
    func getState() {
//    if (this.avPlayer != undefined) {
//      return this.avPlayer.state;
//    } else {
//      return 'error'
//    }
  }
  func setLoop(loopValue: Bool) {
//    if (this.avPlayer != undefined) {
//      this.avPlayer.loop = loopValue;
//    }
  }
    private var onReadNext: () -> Unit;
    private func runNextFunction(nextFunction: () -> Unit) {
        if (!this.isLoaded) {
            this.onReadNext = nextFunction;
        } else {
            nextFunction();
        }
    }
    func waitLoadedInitAVPlayer() {
        this.runNextFunction(this.initAVPlayer)
    }
  private var fdHead: String = 'fd://';
  private var fdPath: String = '';
  private var fd : Int64 = -1;
  // 初始化函数
  func initAVPlayer(){
    AppLog.info('dodo' + 'initAVPlayer success');
    var filePath = '';
    filePath = this.videoTrimmerOption.srcFilePath;

    if (filePath.size <= 0) {
      return
    }

//    this.fd = fs.openSync(filePath, fs.OpenMode.READ_ONLY).fd;
//    this.fdPath = this.fdHead + this.fd;

    AppLog.info('dodo' + 'filePath=' + filePath + 'videoFd = ' + this.fdPath);


//    this.surfaceID = this.mXcomponentController.getXComponentSurfaceId();
    AppLog.info('dodo' + 'surfaceID is : ' + this.surfaceID);
    this.createAVPlayer();
    this.setStateChangeCallback();
    this.setErrorCallback();
    this.timeUpdate();
    this.setSourceInfo();
  }
    func build(){
        Column() {
          this.videoContent()
          this.bottomContent()

        }.width('100%')
        .height('100%')
        .backgroundColor(Color.BLACK)
    }
     @Builder
  private func videoContent() {
//    Stack({ alignContent: Alignment.Center }) {
//
//      XComponent({
//        id: 'componentId',
//        type: 'surface',
//        controller: this.mXcomponentController
//      })
//        .onLoad(async () => {
//          this.isLoaded = true;
//          // 加载完成后调用初始化播放器函数
//          if (this.onReadNext) {
//            this.onReadNext();
//            this.onReadNext = undefined
//          }
//        })
//        .aspectRatio(this.ratio)
//    }
//    .onAreaChange((oldValue, newValue) => {
//      this.mVideoParentWidth = newValue.width as number;
//      this.mVideoParentHeight = newValue.height as number;
//    })
//
//    .width('100%')
//    .height('70%')
  }

  @Builder
  private func bottomContent() {
    Column() {
      // Text(`拖动选择你要发表的${this.VIDEO_MAX_TIME}秒以内片段`)
      Text(this.hintText)
        .fontColor(Color.WHITE)
        .height(20)
      this.userSelectContent()
      this.bottomClickContent()
    }
    .alignItems(HorizontalAlign.Center)

    .width('100%')
    .height('30%')
  }

    var isPausePreview: Bool = true;

    @Builder
  private func bottomClickContent() {
//    Flex({ justifyContent: FlexAlign.SpaceBetween, alignItems: ItemAlign.Center }) {
//      Text($r('app.string.trim_view_cancel'))
//        .fontColor(Color.White)
//        .textAlign(TextAlign.Center)
//        .width(80)
//        .height(40)
//
//        .onClick(() => {
//          if (this.videoTrimmerOption) {
//            this.releaseAvPlayer().then(() => {
//              this.videoTrimmerOption.listener.onCancel()
//            }).catch((err: BusinessError) => {
//              console.log('VideoTrimmerView onCancel avplayer.stop() Or avplayer.release() err=' +
//              (err as BusinessError).message)
//              this.videoTrimmerOption.listener.onCancel()
//            })
//          }
//        })
//
//      Image(this.isPausePreview ? $r('app.media.ic_video_play_black') : $r('app.media.ic_video_pause_black'))
//        .height(40)
//        .width(40)
//        .objectFit(ImageFit.Contain)
//        .onClick(() => {
//          // 改变状态
//          this.isPausePreview = !this.isPausePreview
//
//          if (this.isPausePreview) {
//            //  暂停
//            this.mMediaPlayerStatus = {
//              isPlaying: false,
//              redLineProgress: this.mRedProgressBarPos
//            }
//            // 暂停视频播放
//            this.pause();
//          } else {
//            // 开始预览视频
//            this.play();
//          }
//
//
//        })
//
//      Text($r('app.string.trim_view_finish'))
//        .fontColor($r('app.color.trim_view_finish_color'))
//        .textAlign(TextAlign.Center)
//        .width(80)
//        .height(40)
//
//        .onClick(() => {
//          if (this.isTrimming) {
//            return
//          }
//          this.isTrimming = true;
//          if (this.videoTrimmerOption) {
//            this.videoTrimmerOption.listener.onStartTrim()
//          }
//
//          // 最后一帧保护
//          let sTime1 = 0;
//          let eTime1 = 0;
//          let lastFrameTime = Math.floor(this.mDuration / 1000.0) * 1000
//          if (this.endTruncationTime > lastFrameTime) {
//            eTime1 = lastFrameTime;
//            sTime1 = eTime1 - (this.endTruncationTime - this.startTruncationTime)
//            eTime1 += 1000; // 补偿1s
//
//          } else {
//            sTime1 = this.startTruncationTime;
//            eTime1 = this.endTruncationTime;
//          }
//
//          let sTime = msToHHMMSS(sTime1)
//          let eTime = msToHHMMSS(eTime1)
//          let srcFilePath = this.videoTrimmerOption.srcFilePath
//          let outFilePath = getContext(this).cacheDir + '/trimmedVideo_' + (new Date().getTime()) + '.mp4';
//
//
//          let callback: ICallBack = {
//            callBackResult: (code: number) => {
//              if (code == 0) {
//                if (this.videoTrimmerOption) {
//                  this.releaseAvPlayer().then(() => {
//                    this.videoTrimmerOption.listener.onFinishTrim(outFilePath)
//                  }).catch((err: BusinessError) => {
//                    console.log('VideoTrimmerView onFinishTrim avplayer.stop() Or avplayer.release() err=' +
//                    (err as BusinessError).message)
//                  })
//                }
//              }
//            }
//          }
//          this.videoClip(sTime, eTime, srcFilePath, outFilePath, callback)
//        })
//    }
//    .width('100%')
//    .height('50%')
  }

      @Builder
  private func userSelectContent() {
//    Stack() {
//      Column() {
//        // 为了保持一致
//        Stack() {
//        }
//        .width('100%')
//        .height('15%')
//
//        VideoThumbListView({ scroller: this.scroller, mVideoThumbOption: this.mVideoThumbOption })
//          .width('100%')
//          .height('85%')
//
//      }.margin({ left: this.THUMB_WIDTH, right: this.THUMB_WIDTH })
//
//      RangeSeekBarView({
//        scroller: this.scroller,
//        mRangSeekBarOption: this.mRangSeekBarOption,
//        mMediaPlayerStatus: this.mMediaPlayerStatus,
//        mRangSeekBarListener: this.mRangSeekBarListener
//      })
//        .width('100%')
//        .height('100%')
//        .onAreaChange((oldValue, newValue) => {
//          this.mSeekBarWidth = newValue.width as number;
//          this.mSeekBarHeight = newValue.height as number;
//          this.configUIInfo()
//        })
//    }
//    .width('100%')
//    .height('50%')
  }

      func videoPrepared() {
//    // 提示语设置
//    this.hintText = this.getFormatString($r('app.string.trim_view_hint'), `${this.VIDEO_MAX_TIME}`)
//    // 宽高比 设置
//    if (this.avPlayer != undefined) {
//      let videoWidth = this.avPlayer.width;
//      let videoHeight = this.avPlayer.height;
//      this.ratio = videoWidth * (1.0) / videoHeight
//      console.log('dodo this.ratio=' + this.ratio)
//    }
//
//    // 设置当前Video 总时长
//    if (this.avPlayer != undefined) {
//      this.mDuration = this.avPlayer.duration;
//    }
//    // 默认的截取时间段[0-Nath.min(VIDEO_MAX_TIME,mDuration)]
//    this.startTruncationTime = 0;
//    this.endTruncationTime = Math.min(this.VIDEO_MAX_TIME * 1000, this.mDuration)
//
//    if (!this.getRestoreState()) {
//      this.seekTo(this.mRedProgressBarPos)
//    } else {
//      this.setRestoreState(false);
//      this.seekTo(this.mRedProgressBarPos)
//    }
//    this.initList()
//    this.initRangeSeekBarView();
  }

    func initList() {
//    let videoThumbs = new Array<ThumbContent>()
//    for (let i = 0; i < this.mDuration; i = i + 1000) {
//      let temp = new ThumbContent();
//
//      if (this.videoTrimmerOption.framePlaceholder) {
//        temp.framePlaceholder = this.videoTrimmerOption.framePlaceholder
//      }
//      if (this.videoTrimmerOption.frameBackground) {
//        temp.frameBackground = this.videoTrimmerOption.frameBackground
//      }
//      videoThumbs.push(temp)
//    }
//
//
//    let firstLoadMax = this.MAX_COUNT_RANGE
//    if (this.mDuration / 1000 < this.MAX_COUNT_RANGE) {
//      firstLoadMax = Math.ceil(this.mDuration / 1000)
//    }
//
//    let callBack: ICallBack = {
//      callBackResult: (code: number) => {
//        if (code == 0) {
//          let count = 0;
//
//          let frameCallBack: IFrameCallBack = {
//            callBackResult: async (data: ArrayBuffer, timeUs: number) => {
//              const imageSource: image.ImageSource = image.createImageSource(data)
//
//              let videoThumbWidth: number = vp2px((this.mSeekBarWidth - 2 * this.THUMB_WIDTH) / this.MAX_COUNT_RANGE)
//              let videoThumbHeight: number = vp2px(this.mSeekBarHeight)
//
//              let decodingOptions: image.DecodingOptions = {
//                sampleSize: 1,
//                editable: true,
//                desiredSize: { width: videoThumbWidth, height: videoThumbHeight },
//                desiredPixelFormat: image.PixelMapFormat.RGBA_8888
//              }
//
//              imageSource.createPixelMap(decodingOptions).then((px: image.PixelMap) => {
//                let second = timeUs / 1000000
//                let framePos = count;
//                if (second == framePos) {
//                  console.log('dodo second=' + second + ' timeUs=' + timeUs)
//                  videoThumbs[second].pixelMap = px;
//                  this.updateList(videoThumbs)
//                  count++
//                  imageSource.release()
//                } else {
//                  console.log('dodo framePos=' + framePos + ' timeUs=' + timeUs)
//                  videoThumbs[framePos].pixelMap = px;
//                  this.updateList(videoThumbs)
//                  count++
//                  imageSource.release()
//                }
//                if (count == firstLoadMax) {
//                  this.videoTrimmerOption.loadFrameListener.onFinishLoad();
//                }
//              })
//            }
//          }
//          let startTime = 0 * 1000000 + ''
//          let endTime = (firstLoadMax - 1) * 1000000 + ''
//          MP4Parser.getFrameAtTimeRang(startTime, endTime, MP4Parser.OPTION_CLOSEST, frameCallBack)
//        }
//      }
//    }
//    this.videoTrimmerOption.loadFrameListener.onStartLoad();
//    MP4Parser.setDataSource(this.videoTrimmerOption.srcFilePath, callBack)
//
//
//    console.log("dodo initList list size=" + videoThumbs.length)
//    this.updateList(videoThumbs)
  }
    func updateList(videoThumbs: ArrayList<ThumbContent>) {
        this.mVideoThumbOption = VideoThumbOption(videoThumbWidth: (this.mSeekBarWidth - 2 * this.THUMB_WIDTH) / this.MAX_COUNT_RANGE, videoThumbs: videoThumbs)
  }
    func initRangeSeekBarView() {
    this.mRangSeekBarOption = RangSeekBarOption(
      0,this.mDuration,
      // 最小时间 比如一屏幕10张图 间隔10s, 现在最小时间是3s,那么leftThumb和rightThumb的最小间隔是3张图宽度
      this.VIDEO_MIN_TIME,
      // 最大时间 约束了右侧thumb和左侧thumb的距离
      this.VIDEO_MAX_TIME,
      // 一屏幕展示最大图片数量, 一张图是1s,如果最大数量是20, 最大时间是10s，那么 rightThumb 距离 leftThumb 就是屏幕的10/20
      // 需要保证mMaxCountRange <= mMaxShootTime 否则右侧的thumb会出界
      this.MAX_COUNT_RANGE,
      this.THUMB_WIDTH,
      this.PAD_LINE_WIDTH
    )
  }
  func getRestoreState(): Bool {
    return this.isFromRestore;
  }

  func seekTo(msec: Int64) {
//    if (this && this.avPlayer) {
//      this.avPlayer?.seek(msec)
//    }
  }
   func setRestoreState(fromRestore: Bool) {
    this.isFromRestore = fromRestore;
  }
  func getFormatString(res: CJResource, instead: String) {
//    let resId = res.id;
//    let ctx = this.videoTrimmerOption.context
//    if (ctx != undefined) {
//
//    } else {
//      ctx = getContext(this) as common.UIAbilityContext
//    }
//    let resMgr = ctx.createModuleContext(res.moduleName).resourceManager
//    var ret: String = ''
//    try {
//      let value = resMgr.getStringSync(resId)
//      let values = value.split('%s')
//      ret = values[0] + instead + values[1]
//    } catch (error: Exception) {
//      AppLog.info('VideTrimmerView getFormatString has error msg:' + (error as BusinessError).message)
//    }
//    return ret
  }
     func videoClip(sTime: String, eTime: String, srcFilePath: String, outFilePath: String, callback: Callback1Argument<String>) {
//    MP4Parser.ffmpegCmd(
//      ("ffmpeg -y -i " + srcFilePath + " -c:v mpeg4 -c:a aac -ss " + sTime + " -to " + eTime + " " + outFilePath)
//      , callback)
  }
}

class ErrorCallBack <: Callback1Argument<Int64>{
    public func invoke(arg: Int64){
        AppLog.info("")
    }
}