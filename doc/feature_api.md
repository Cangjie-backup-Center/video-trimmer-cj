# video-trimmer-cj 特性文档

## 介绍

video-trimmer-cj是一个提供对mp4、avi、mkv、wmv格式视频剪辑能力的三方库。

### class VideoPageView

```cangjie
/*
 * 剪辑页面组件
 * 
 * 参数 videoTrimmerOption - 页面、剪辑设置
 * 参数 videoPlayIcon - 播放开始图片
 * 参数 videoPauseIcon - 播放暂停图片
 * 参数 videoThumbHandleIcon - 左右ThumbHandle图片
 */
VideoTrimmerView(videoTrimmerOption: VideoTrimmerOption, videoPlayIcon: AppResource, videoPauseIcon: AppResource, videoThumbHandleIcon: AppResource)

```

### class VideoTrimmerOption

```cangjie
/*
 * 开始剪辑
 * 
 */
public func onStartTrim()

/*
 * 完成剪辑
 * 
 * 参数 outputFile - 输出的文件位置，文件位置放在video_trimmer可进入的目录，如"/data/storage/el2/base/haps/entry/files/"
 */
public func onFinishTrim(outputFile: String)

/*
 * 取消剪辑
 * 
 */
public func onCancel()

/*
 * 最大剪辑时间  
 * 最大剪辑时长不应超过原始视频时长，也不应小于等于0，当小于等于零时会被覆盖为10s
 */
public var VIDEO_MAX_TIME: Float64

/*
 * 最小剪辑时间
 * 最小剪辑时长不应超过原始视频时长，也不应小于等于0，当小于等于零时会被覆盖为3s
 */
public var VIDEO_MIN_TIME: Float64

/*
 * seekBar的区域内一共有多少张图片
 * 
 */
public var MAX_COUNT_RANGE: Float64

/*
 * 缩略图宽度
 * 
 */
public var THUMB_WIDTH: Float64

/*
 * 上下缩略图边界上下宽度
 * 上下缩略图边界上下宽度设置越大，帧数图片被覆盖的越多，使页面展示的帧数图片范围越小，当超过界限，PAD_LINE_WIDTH值会被覆盖为默认值
 */
public var PAD_LINE_WIDTH: Float64

/*
 * 帧背景色
 * 
 */
public var frameBackground: Float64

/*
 * 原始视频路径
 * 
 */
public var srcFilePath: String

/*
 * 开始加载视频帧
 * 
 */
public func onStartLoad()

/*
 * 完成加载视频帧
 * 
 */
public func onFinishLoad()
```