# video-trimmer-cj 特性文档

## 介绍

video-trimmer-cj 是一个提供视频剪辑能力的三方库。

### class VideoTrimListener

```cangjie
/*
 * 开始剪辑
 * 
 */
public func onStartTrim()

/*
 * 完成剪辑
 * 
 * 参数 outputFile - 输出的文件位置
 */
public func onFinishTrim(outputFile: String)

/*
 * 取消剪辑
 * 
 */
public func onCancel()

/*
 * 最大剪辑时间  
 * 
 */
public var VIDEO_MAX_TIME: Float64

/*
 * 最小剪辑时间
 * 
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
 * 线宽度
 * 
 */
public var PAD_LINE_WIDTH: Float64

/*
 * 帧背景色
 * 
 */
public var frameBackground: Float64


```

### class VideoLoadFramesListener

```cangjie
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