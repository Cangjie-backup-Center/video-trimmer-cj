/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
 
package ohos_app_cangjie_entry
import ohos.image.Component
@Entry
@Component
public class Video1 {
    
}
class Stack {
    public init() { }

    public func width(width: Int64): Stack {
        return this
    }

    public func height(height: Int64): Stack {
        return this
    }
}

class Column {
    public init() { }
}


class LoadingProgress {
    public init() { }

    public func color(color: String): LoadingProgress {
        return this
    }

    public func width(width: Int64): LoadingProgress {
        return this
    }
}

class CustomDialogExample {
    var controller: CustomDialogController

    public init(controller: CustomDialogController) {
        this.controller = controller
    }

    public func build(): Unit {
        let stack = Stack().width(200).height(200)
        let column = Column()
        let loadingProgress = LoadingProgress().color("Blue").width(100)
        column.add(loadingProgress)
        stack.add(column)
    }
}
