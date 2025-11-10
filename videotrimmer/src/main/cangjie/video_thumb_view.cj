/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025-2025. All rights reserved.
 */
package videotrimmer

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos.resource_manager.__GenerateResource__

// 缩略图展示
@Component
class VideoThumbListView {
    @Link
    var width: Float64
    @Link
    var listdata: ThumbContentDataSource
    @Link
    var scroller: Scroller

    func build() {
        Column() {
            List(space: 0, initialIndex: 0, scroller: scroller) {
                LazyForEach(
                    listdata,
                    itemGeneratorFunc: {
                        item: ThumbContent, index: Int64 => ListItem() {
                            if (item
                                .getframePixel()
                                .isSome()) {
                                Image(item
                                    .getframePixel()
                                    .getOrThrow())
                                    .width(width)
                                    .height(100.percent)
                                    .objectFit(ImageFit.Fill)
                            } else {
                                Image(@r(app.media.startIcon))
                                    .width(width)
                                    .height(100.percent)
                                    .objectFit(ImageFit.ScaleDown)
                            }
                        }
                            .width(width)
                            .height(100.percent)
                            .backgroundColor(item.frameBackground)
                    }
                )
            }.id("lvlist")
                .listDirection(Axis.Horizontal)
                .width(100.percent)
                .height(100.percent)
                .scrollBar(BarState.Off)
        }
            .width(100.percent)
            .height(100.percent)
    }
}

public class ThumbContentDataSource <: IDataSource<ThumbContent> {
    public ThumbContentDataSource(let data_: ObservedArrayList<ThumbContent>) {}
    public var listenerOp: Option<DataChangeListener> = None
    
    public func totalCount(): Int64 {
        return data_.size
    }
    
    public func getData(index: Int64): ThumbContent {
        return data_[index]
    }
    
    public func pushData(val: ThumbContent): Unit{
        return data_.append(val)
    }
    
    public func onRegisterDataChangeListener(listener: DataChangeListener): Unit {
        listenerOp = listener
    }
    
    public func onUnregisterDataChangeListener(listerner: DataChangeListener): Unit {
        listenerOp = None
    }
    
    public func notifyDataChange(index: Int64): Unit {
        let listener: DataChangeListener = listenerOp.getOrThrow()
        listener.onDataChange(index)
    }
    
    public func notifyDataAdd(index: Int64): Unit {
        let listener: DataChangeListener = listenerOp.getOrThrow()
        listener.onDataAdd(index)
    }
}
