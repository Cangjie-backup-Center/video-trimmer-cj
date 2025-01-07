/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
 
package ohos_app_cangjie_entry


class FancyLabel <: JLabel {
    public init() {
        JLabel()
        setFontColor(Color.RED)
        setFontSize(18)
        setFontStyle(Font.ITALIC)
    }

    public func setFontColor(color: Color): Unit {
        setForeground(color)
    }

    public func setFontSize(size: Int64): Unit {
        setFont(getFont().deriveFont(Float32(size)))
    }

    public func setFontStyle(style: Int64): Unit {
        setFont(getFont().deriveFont(Float32(style)))
    }
}


class FancyTextInput <: JTextField {
    public init() {
        JTextField()
        setWidth(120)
        setHeight(40)
        setMargin(Insets(0, 15, 0, 0))
        setFontColor(Color.BLACK)
        setBackgroundColor(Color(0, 255, 255))
    }

    public func setWidth(width: Int64): Unit {
        setPreferredSize(Dimension(width, getHeight()))
    }

    public func setHeight(height: Int64): Unit {
        setPreferredSize(Dimension(getWidth(), height))
    }

    public func setMargin(margin: Insets): Unit {
        setMargin(margin)
    }

    public func setFontColor(color: Color): Unit {
        setForeground(color)
    }

    public func setBackgroundColor(color: Color): Unit {
        setBackground(color)
    }
}
