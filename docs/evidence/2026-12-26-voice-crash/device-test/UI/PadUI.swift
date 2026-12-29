import XCTest
final class PadUI: XCTestCase {
  func shot(_ n: String) { let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot()); a.name = n; a.lifetime = .keepAlways; add(a) }
  /// Onboarding -> "I'm 18+" -> every tab, against the already installed binary.
  func testOnboardingAndTabs() {
    let app = XCUIApplication(bundleIdentifier: "yyh.roastmate.app")
    app.launch(); shot("0-launch")
    for i in 1...8 {
      let b = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] '18' OR label IN {'Continue','Next','繼續','继续','下一步','次へ','続ける'}")).firstMatch
      guard b.waitForExistence(timeout: 4) else { break }
      print("TAP \(i): \(b.label)"); b.tap(); shot("\(i)-\(b.label)")
      XCTAssertNotEqual(app.state, .notRunning, "died after tap \(i)")
    }
    sleep(6); shot("after18"); XCTAssertEqual(app.state, .runningForeground)
    print("TREE\n" + app.debugDescription.prefix(6000))
    app.terminate(); app.launch(); sleep(12); shot("relaunch"); XCTAssertEqual(app.state, .runningForeground, "died on relaunch")
    for i in 0..<app.tabBars.buttons.count { app.tabBars.buttons.element(boundBy: i).tap(); sleep(2); shot("tab\(i)"); XCTAssertEqual(app.state, .runningForeground, "tab \(i)") }
  }

  /// Onboarding if shown, then the microphone: both permission prompts and
  /// 10 s of real recording. Prints each step so a crash names its step.
  func testVoice() {
    let app = XCUIApplication(bundleIdentifier: "yyh.roastmate.app")
    app.launch()
    let mic = app.buttons.matching(NSPredicate(format: "label IN {'Vent by voice','音声で吐き出す','语音吐槽','語音吐槽'}")).firstMatch
    let next = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] '18' OR label IN {'Continue','Next','繼續','继续','下一步','次へ','続ける'}")).firstMatch
    for i in 1...10 {
      if mic.exists && mic.isHittable { break }
      if next.waitForExistence(timeout: 4) { print("STEP onboarding \(i): \(next.label)"); next.tap() }
    }
    sleep(3); shot("v0-home")
    guard mic.waitForExistence(timeout: 20) else { print("TREE\n" + app.debugDescription.prefix(6000)); return XCTFail("no microphone button") }
    print("STEP mic button"); mic.tap()
    let grant = app.buttons.matching(NSPredicate(format: "label IN {'Allow','許可する','允许','允許'}")).firstMatch
    let sb = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    if grant.waitForExistence(timeout: 8) {
      shot("v1-explain"); print("STEP grant (double tap)"); grant.doubleTap()
      for p in ["microphone", "speech"] {
        let ok = sb.alerts.buttons.matching(NSPredicate(format: "label IN {'Allow','OK','許可','允许','允許','好'}")).firstMatch
        guard ok.waitForExistence(timeout: 12) else { print("STEP no \(p) prompt"); shot("v2-no-\(p)"); continue }
        shot("v2-\(p)"); print("STEP \(p): \(ok.label)"); ok.tap(); sleep(2)
        print("STEP state after \(p): \(app.state.rawValue)")
        XCTAssertEqual(app.state, .runningForeground, "the app stopped after the \(p) prompt")
      }
    }
    sleep(15); shot("v3-recording"); print("STEP state after 15 s: \(app.state.rawValue)")
    XCTAssertEqual(app.state, .runningForeground, "the app stopped while recording")
    let stop = app.buttons.matching(NSPredicate(format: "label IN {'Stop & use this','停止して使う','停止并使用','停止並使用'}")).firstMatch
    if stop.exists { print("STEP stop"); stop.tap(); sleep(3); shot("v4-stopped"); print("STEP text: \(app.textViews.allElementsBoundByIndex.compactMap { $0.value as? String } + app.textFields.allElementsBoundByIndex.compactMap { $0.value as? String })") }
    XCTAssertEqual(app.state, .runningForeground, "the app stopped after Stop")
    app.terminate()
  }

  /// Dev build with "confirmed + blocked" planted, so Apple's real age request
  /// runs. Never answers Apple's sheet: it only looks, then quits.
  func testRealAgeRequest() {
    let app = XCUIApplication(bundleIdentifier: "yyh.roastmate.app")
    app.launch(); sleep(4); shot("age-4s"); XCTAssertEqual(app.state, .runningForeground)
    sleep(10); shot("age-14s"); XCTAssertEqual(app.state, .runningForeground)
    app.terminate()
  }
}
