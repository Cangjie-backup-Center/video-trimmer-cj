/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
 
package ohos_app_cangjie_entry


public class EntryAbility <: Ability {
    public init() {
        Ability()
    }

    private static let LABEL = HiLogLabel(HiLog.LOG_APP, 0x0000, "testTag")

    public override func onCreate(want: Object, launchParam: Object): Unit {
        HiLog.info(LABEL, "Ability onCreate")
    }

    public override func onDestroy(): Unit {
        HiLog.info(LABEL, "Ability onDestroy")
    }

    public override func onWindowStageCreate(windowStage: WindowStage): Unit {
        HiLog.info(LABEL, "Ability onWindowStageCreate")
        windowStage.loadContent("pages/Index", EntryAbility_1(this), [])
    }

    public override func onWindowStageDestroy(): Unit {
        HiLog.info(LABEL, "Ability onWindowStageDestroy")
    }

    public override func onForeground(): Unit {
        HiLog.info(LABEL, "Ability onForeground")
    }

    public override func onBackground(): Unit {
        HiLog.info(LABEL, "Ability onBackground")
    }
}


class EntryAbility_1 <: ContentLoadCallback {
    init(this_0: EntryAbility) { }

    public func onContentLoad(err: Error, data: Map<String, Object>): Unit {
        if (err.isSome() && err.getCode() != 0) {
            EntryAbility.HiLog.error(EntryAbility.LABEL, "Failed to load the content. Cause: " + (if (Some(err).isSome()) { toString(err) } else { "" }))
            return
        }
        EntryAbility.HiLog.info(EntryAbility.LABEL, "Succeeded in loading the content. Data: " + (if (Some(data).isSome()) { toString(data) } else { "" }))
    }
}
