/**
 * Created on 2024/12/13
 */
package ohos_app_cangjie_floatingmenu4cj

interface VideoTrimListener {
     func onStartTrim(): Unit;
     func onFinishTrim(outputFile: String):Unit;
     func onCancel(): Unit;
}