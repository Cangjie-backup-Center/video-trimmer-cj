package ohos_app_cangjie_entry_test.LLT

import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.common.Configuration
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import ohos.ui_test.Driver
import ohos.ui_test.On
import videotrimmer.*

@Test
class TestExample00 {
    @TestCase
    func test00(): Unit {
        let driver = Driver.create()
        driver.findComponent(On().id("index2")).click()
        driver.delayMs(2000)
        driver.findComponent(On().id("index1")).click()
        driver.delayMs(4000)
        let uicomponentleft = driver.findComponent(On().id("ivleftimage"))
        let uicomponentright = driver.findComponent(On().id("ivrightimage"))
        let uilvlist = driver.findComponent(On().id("lvlist"))
        uilvlist.dragTo(uicomponentleft)
        driver.delayMs(3000)
        uilvlist.dragTo(uicomponentright)
        driver.delayMs(3000)
        driver.findComponent(On().id("ivplay")).click()
        driver.delayMs(3000)
        driver.findComponent(On().id("ivplay")).click()
        driver.delayMs(1000)
        driver.findComponent(On().id("tvcancel")).click()
        driver.delayMs(1000)
        driver.findComponent(On().id("index1")).click()
        driver.delayMs(4000)
        let uicomponentleft2 = driver.findComponent(On().id("ivleftimage"))
        let uicomponentright2 = driver.findComponent(On().id("ivrightimage"))
        let uilvlist2 = driver.findComponent(On().id("lvlist"))
        uicomponentleft2.dragTo(uilvlist2)
        driver.delayMs(3000)
        uicomponentright2.dragTo(uilvlist2)
        driver.delayMs(3000)
        driver.findComponent(On().id("ivplay")).click()
        driver.delayMs(3000)
        driver.findComponent(On().id("ivplay")).click()
        driver.delayMs(1000)
        driver.findComponent(On().id("tvfinish")).click()
        driver.delayMs(1000)
    }
}
