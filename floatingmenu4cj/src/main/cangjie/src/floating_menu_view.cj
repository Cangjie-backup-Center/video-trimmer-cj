/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_floatingmenu4cj

import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos.base.LengthProp
import ohos.animator.*

@Component
public class AutofitTextView {
    @State var onMenuClick: (MenuInfo) -> Unit = { item : MenuInfo => AppLog.info("") };
    @State var menuInfo: Array<MenuInfo> = []
    @State var titleSize: Float64 = 16.px.value
    @State var degree: Int64 = 90
    @State var menuSize: Float64 = 48.px.value
    @State var mainSize: Float64 = 48.px.value
    @State var menuSpace: Float64 = 10.px.value
    @State var menuMargin: Float64 = 10.px.value
    @State var direction: String = Driection.VERTICAL;
    @State var mainBackground: UInt32 = 0Xdb4437;
    @State var titleColor: UInt32 = 0x999999
    @State var mainNormalIcon: CJResource = @rawfile("");
    @State var mainCloseIcon: CJResource = @rawfile("");
    @State var isShow: Bool = false

    var menuShow: Bool = false;
    var coverShow: Bool = false;
    var isShowMainMenu: Bool = true;
    var mainMenuShow: Bool = true;
    var duration: Int32 = 300;
    var easing: String = 'ease';
    var showTitle: Bool = true;
    var translate: String = '0px 0px';
    var marginLeft: Float64 = 0.px.value;
    var marginTop: Float64 = 0.px.value;
    var menuMarginRight: Float64 = 0.px.value;
    var menuMarginBottom: Float64 = 0.px.value;
    var mainMarginRight: Float64 = 0.px.value;
    var mainMarginBottom: Float64 = 0.px.value;
    var mainIcon: CJResource = @rawfile("");
    var coverOpacity: Float64 = 0.0;
    var mainMenuOpacity: Int64 = 1;
    var mainMenuScale: Int64 = 1;
    var isAnimRunning: Bool = false;
    var flexDirection: FlexDirection = FlexDirection.Column;

    @State var rotateAngle: Float32  = 0.0
    var backAnimator: ?AnimatorResult = None

    protected override func aboutToAppear() {
        if (this.direction == Driection.VERTICAL) {
            this.showTitle = true;
            this.translate = '0px 60px'
            this.marginLeft = 0.px.value;
            this.marginTop = this.menuSpace;
            this.flexDirection = FlexDirection.Column;
        } else {
            this.showTitle = false;
            this.translate = '60px 0px'
            this.marginLeft = this.menuSpace;
            this.marginTop = 0.px.value;
            this.flexDirection = FlexDirection.Row;
        }
        this.mainIcon = this.mainNormalIcon;
        let space = this.mainSize - this.menuSize;
        if (space > 0.0) {
            if (this.direction == Driection.VERTICAL) {
                this.menuMarginRight = (space / 2.0).px.value;
            } else {
                this.menuMarginBottom = (space / 2.0).px.value;
            }
        } else {
            if (this.direction == Driection.VERTICAL) {
                this.mainMarginRight = -(space / 2.0).px.value;
            } else {
                this.mainMarginBottom = -(space / 2.0).px.value;
            }
        }
    }

    func onClick(){
        if (this.isAnimRunning){
            return;
        }
        onOpenCloseAnim()
//        if (this.menuShow) {
//            this.onCloseMenuAnimation();
//        } else {
//            this.onOpenMenuAnimation();
//        }
    }

//    func onCloseMenuAnimation() {
//        let frames = [
//            {
//                transform: {
//                    translate: '0px 0px', scale: '1'
//                }, opacity: 1.0, offset: 0.0
//            },
//            {
//                transform: {
//                    translate: this.translate, scale: '0.2'
//                }, opacity: 0.0, offset: 1.0
//            }
//        ];
//
//        let frames2 = [
//            {
//                transform: {
//                    rotate: this.degree
//                },
//            },
//            {
//                transform: {
//                    rotate: 0
//                },
//            }
//        ];
//
//        let options = {
//            duration: this.duration,
//            easing: this.easing,
//            fill: 'forwards',
//        };
//
//        onOpenCloseAnim();
//
//        var _this = this;
//        var animation = this.$element('mainIcon').animate(frames2, options);
//        animation.onstart = function () {
//            _this.mainIcon = _this.mainNormalIcon;
//        };
//        animation.play();
//
//        this.menuInfo.forEach((item, index) => {
//            var id = index * 2;
//            var id2 = id + 1;
//            var animation = this.$element(id.toString()).animate(frames, options);
//            animation.onfinish = function () {
//                if (_this.menuShow) {
//                    _this.menuShow = false;
//                }
//            };
//            animation.play();
//            this.$element(id2.toString()).animate(frames, options).play();
//            options.delay = 50 * (index + 1);
//        });
//    }

    func onOpenCloseAnim() {
        if (!this.coverShow) {
            this.coverShow = true;
        }
        var beginValue = 1.0;
        var endValue = 0.0;
        if (this.coverOpacity != 1.0){
            beginValue = 0.0;
            endValue = 1.0;
        }
        this.backAnimator = AnimatorResult(AnimatorOptions(
                          duration: this.duration,
                          easing: "friction",
                          delay: 0,
                          fill: AnimatorFill.Forwards,
                          direction: AnimatorDirection.Normal,
                          iterations: -1,
                          begin: beginValue,
                          end: endValue,
                        ))
        this.backAnimator?.onframe = { value: Float64  =>
                AppLog.info("onframe called ${value}")
                this.coverOpacity = value
        }
        this.backAnimator?.oncancel = { => AppLog.info("oncancel called") }
        this.backAnimator?.onrepeat = { => AppLog.info("onrepeat called") }
        this.backAnimator?.onfinish = { =>
                AppLog.info("onfinish called")
                if (this.coverShow) {
                    this.coverShow = false;
                }
                this.isShow = true
        }
        this.backAnimator?.play()
    }

    func build(){
        Stack(Alignment.BottomEnd){
//            Column()
//                .height(100.percent)
//                .width(100.percent)
//                .opacity(this.coverOpacity)
//                .backgroundColor(0xE5E5E5)
//                .onClick { evt =>
//                    animateTo(AnimateParam(duration:1000), ({=>this.isShow = !this.isShow;this.rotateAngle += 45.0}))
//                }
//                .focusable(false)

            Column{
                if (this.isShow) {
                    ForEach(this.menuInfo, itemGeneratorFunc: {item: MenuInfo, _: Int64 =>
                        Flex(FlexParams(direction: FlexDirection.Row, alignItems: ItemAlign.End, justifyContent: FlexAlign.End)){
                            Text(item.title)
                                .fontSize(this.titleSize)
                                .fontColor(this.titleColor)
                                .margin(right: 10.px.value, left: 10.px.value)
                                .maxLines(1)
                            Stack{
                                Button()
                                    .onClick ({
                                        evt =>
                                        onMenuClick(item);
                                    })
                                    .shape(ShapeType.CircleType)
                                    .width(this.menuSize)
                                    .height(this.menuSize)
                                    .backgroundColor(item.background)
                                    .margin(right: this.menuMarginRight, bottom: this.menuMarginBottom)
                                 Image(item.icon)
                                    .width(25.px.value)
                                    .height(25.px.value)
                                    .rotate(x: 0.0, y: 0.0, z: 1.0)
                              }
                        }
                        .margin(top: this.marginTop, left: this.marginLeft)
                    })
                }
                Flex(FlexParams(alignItems: ItemAlign.End, justifyContent: FlexAlign.End)){
                    Stack{
                        Button()
                            .shape(ShapeType.CircleType)
                            .width(this.mainSize)
                            .height(this.mainSize)
                            .borderRadius(this.mainSize)
                            .backgroundColor(this.mainBackground)
                        Image(@rawfile("add.png"))
                            .width(25.px.value)
                            .height(25.px.value)
                            .rotate(x: 0.0, y: 0.0, z: 1.0, angle: this.rotateAngle)
                    }
                }
                .margin(top: this.marginTop, left: this.marginLeft, right: this.mainMarginRight, bottom: this.mainMarginBottom)
                .borderRadius(this.mainSize)
                .opacity(this.mainMenuOpacity)
                .onClick{ event =>
                       // onClick()
                    if (this.rotateAngle == 0.0){
                        animateTo(AnimateParam(duration: this.duration, curve: Curve.Friction), ({=>this.isShow = !this.isShow;this.rotateAngle += 45.0}))
                    } else{
                        animateTo(AnimateParam(duration: this.duration, curve: Curve.Friction), ({=>this.isShow = !this.isShow;this.rotateAngle -= 45.0}))
                    }
                }
            }
        }
        .margin(this.menuMargin)
    }
}

public struct MenuInfo {
    public let background : UInt32
    public let icon : CJResource
    public let title : String

    public init(background : UInt32, title : String, icon: CJResource){
        this.background = background
        this.title = title
        this.icon = icon
    }
}

public class Driection {
    public static let VERTICAL = "V";
    public static let HORIZONTAL = "H";
}
