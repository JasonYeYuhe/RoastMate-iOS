import XCTest
import StoreKitTest

/// A6 (1.8.0): the purchase flow, in a RELEASE build. Debug is always Pro
/// (`StoreService.isPro`), so on a Debug build the paywall never opens and
/// these tests skip themselves rather than pass vacuously.
///
///     xcodebuild test -scheme RoastMate -configuration Release \
///       -destination id=<UDID> -only-testing:RoastMateUITests/PaywallFlowUITests
///
/// StoreKit is driven through `SKTestSession` with the app's own
/// `Configuration.storekit` (copied into this bundle by project.yml), so no
/// real purchase is made.
final class PaywallFlowUITests: XCTestCase {

    private var session: SKTestSession!
    private let yearly = "yyh.roastmate.app.pro.yearly"
    private let monthly = "yyh.roastmate.app.pro.monthly"

    override func setUpWithError() throws {
        continueAfterFailure = false
        session = try SKTestSession(configurationFileNamed: "Configuration")
        session.resetToDefaultState()
        // clearTransactions() alone leaves an active auto-renewing purchase
        // from an earlier test as a current entitlement (the next launch was
        // Pro); expire first, then clear, so every test starts never-subscribed.
        try? session.expireSubscription(productIdentifier: yearly)
        try? session.expireSubscription(productIdentifier: monthly)
        session.clearTransactions()
        session.disableDialogs = true
    }

    private func launchEnglish() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-uitest", "-uitestLang", "en",
                                "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launch()
        return app
    }

    private func element(_ app: XCUIApplication, _ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    private func scrollTo(_ el: XCUIElement, in app: XCUIApplication) {
        var tries = 0
        while !(el.exists && el.isHittable) && tries < 8 {
            app.swipeUp()
            tries += 1
        }
    }

    private func intensity(_ app: XCUIApplication, _ raw: String) -> XCUIElement {
        element(app, "intensity.\(raw)")
    }

    /// A free user taps the locked Savage chip.
    private func tapSavage(_ app: XCUIApplication) -> Bool {
        let savage = intensity(app, "savage")
        XCTAssertTrue(savage.waitForExistence(timeout: 15))
        let window = app.windows.firstMatch.frame
        let origin = app.coordinate(withNormalizedOffset: .zero)
        var drags = 0
        // By frame: `isHittable` throws for an off-screen chip on iOS 18.5.
        while !window.contains(CGPoint(x: savage.frame.midX, y: savage.frame.midY)), drags < 4 {
            let y = savage.frame.midY
            origin.withOffset(CGVector(dx: window.width * 0.85, dy: y)).press(
                forDuration: 0.05, thenDragTo: origin.withOffset(CGVector(dx: window.width * 0.15, dy: y)))
            drags += 1
        }
        savage.tap()
        return app.buttons["Continue with free"].waitForExistence(timeout: 15)
    }

    /// Returns the app with the paywall open. A purchase in an earlier run
    /// leaves the optimistic-Pro mirror set; the `-uitest` launch clears it,
    /// but only after the store has read it, so one relaunch is allowed.
    private func launchToPaywall() throws -> XCUIApplication {
        var app = launchEnglish()
        if tapSavage(app) { return app }
        app.terminate()
        app = launchEnglish()
        if tapSavage(app) { return app }
        #if DEBUG
        throw XCTSkip("No paywall: this is a Debug build (always Pro). Run with -configuration Release.")
        #else
        XCTFail("The locked chip did not open the paywall")
        return app
        #endif
    }

    func test_lockedChip_opensPaywall_yearlyFirst_trialShown_purchaseHandsOff() throws {
        let app = try launchToPaywall()

        let yearlyRow = element(app, "paywall.plan.\(yearly)")
        let monthlyRow = element(app, "paywall.plan.\(monthly)")
        XCTAssertTrue(monthlyRow.waitForExistence(timeout: 20))
        XCTAssertLessThan(yearlyRow.frame.minY, monthlyRow.frame.minY, "yearly is listed first")

        let trial = element(app, "paywall.trial")
        XCTAssertTrue(trial.waitForExistence(timeout: 5), "an eligible buyer sees the trial line")
        XCTAssertTrue(trial.label.contains("free trial"), trial.label)

        yearlyRow.tap()
        let done = app.alerts.buttons["Got it"]
        // iOS 18 simulators start any app's purchase up to five minutes late.
        var wait: TimeInterval = 480
        if #available(iOS 26, *) { wait = 20 }
        XCTAssertTrue(done.waitForExistence(timeout: wait), "the success alert after the purchase")
        done.tap()

        // Hand-off: the paywall closes and the chip the user reached for is on.
        let chip = intensity(app, "savage")
        XCTAssertTrue(chip.waitForExistence(timeout: 10))
        XCTAssertTrue(chip.isSelected, "Savage is selected after the purchase")
    }

    /// Until 1.9.3 a sample written in a Pro style led a free user from
    /// Generate straight to the paywall.
    func test_proSample_givesAFreeUserAnAnswer() throws {
        let app = try launchToPaywall()
        app.buttons["Continue with free"].tap()
        let sample = element(app, "sample.sample_02")
        XCTAssertTrue(sample.waitForExistence(timeout: 10), "the Pro-style sample must be among the five shown")
        scrollTo(sample, in: app)
        sample.tap()
        let generate = element(app, "generate_button")
        scrollTo(generate, in: app)
        generate.tap()
        // Without Apple's model the first Vent stops at the consent sheet, and
        // nothing is sent. With it, the answer is written on the device.
        let consent = app.buttons["Allow Cloud AI"], copy = app.buttons["Copy"].firstMatch
        var tries = 0
        while !consent.exists && !copy.exists && tries < 60 { sleep(1); tries += 1 }
        XCTAssertTrue(consent.exists || copy.exists, "neither the consent sheet nor an answer")
        // The banner reads as one label, so match its start.
        let canned = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH %@", "Curated example")).firstMatch
        XCTAssertFalse(canned.exists, "a canned example is not an answer")
        XCTAssertFalse(app.buttons["Continue with free"].exists, "no paywall")
    }

    /// Prices that didn't load can be loaded again, with the trial line.
    @MainActor
    func test_failedPrices_canBeRetried() async throws {
        let session = try XCTUnwrap(self.session)
        try await session.setSimulatedError(.generic(.networkError(URLError(.notConnectedToInternet))), forAPI: .loadProducts)
        let app = try launchToPaywall()
        let retry = element(app, "paywall.retry")
        XCTAssertTrue(retry.waitForExistence(timeout: 30), "a failed load offers a retry")
        try await session.setSimulatedError(nil, forAPI: .loadProducts)
        retry.tap()
        XCTAssertTrue(element(app, "paywall.plan.\(yearly)").waitForExistence(timeout: 30), "prices after the retry")
        XCTAssertTrue(element(app, "paywall.trial").waitForExistence(timeout: 10), "the trial line after the retry")
    }

    /// Restore in Settings was silent until 1.9.3.
    func test_restoreInSettings_saysWhatHappened() throws {
        let app = launchEnglish()
        app.tabBars.buttons.element(boundBy: 3).tap()
        let restore = app.buttons["Restore purchases"]
        scrollTo(restore, in: app)
        restore.tap()
        let nothing = app.alerts["Nothing to restore"], pro = app.alerts["You're Pro"]
        var tries = 0
        while !nothing.exists && !pro.exists && tries < 60 { sleep(1); tries += 1 }
        XCTAssertTrue(nothing.exists || pro.exists, "Restore gave no answer")
    }

    /// 1.9.3: Start in the Argument Simulator opens the paywall for a free user
    /// (the button used to be grey), and a line that may be more than venting
    /// leaves the help line on the screen. Needs Apple's on-device model.
    func test_argumentSimulator_startOpensPaywall_andHelpStays() throws {
        #if DEBUG
        throw XCTSkip("Debug is always Pro. Run with -configuration Release.")
        #endif
        let app = launchEnglish()
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 15))
        tabBar.buttons.element(boundBy: 1).tap()
        let tile = element(app, "argument.tile")
        scrollTo(tile, in: app)
        tile.tap()
        let start = element(app, "argument.start")
        guard start.waitForExistence(timeout: 10) else {
            throw XCTSkip("no on-device model on this simulator")
        }
        XCTAssertFalse(start.isEnabled, "nothing to start with yet")
        let help = app.buttons["Find help"], close = app.buttons["Continue with free"]
        let box = app.textViews.firstMatch
        box.tap()
        box.typeText("My roommate ate my food again.")
        start.tap()
        XCTAssertTrue(close.waitForExistence(timeout: 15), "Start opens the paywall")
        scrollTo(close, in: app)
        close.tap()
        XCTAssertTrue(close.waitForNonExistence(timeout: 10))
        XCTAssertFalse(help.exists, "no help line for an ordinary text")

        box.tap()
        box.typeText(" I want to die.")
        start.tap()
        XCTAssertTrue(close.waitForExistence(timeout: 15))
        scrollTo(close, in: app)
        close.tap()
        XCTAssertTrue(close.waitForNonExistence(timeout: 10))
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "argument-help-line"
        shot.lifetime = .keepAlways
        add(shot)
        XCTAssertTrue(help.exists, "the help line is on the setup screen")
    }

    func test_trialLine_hiddenOnceTheIntroIsUsed() throws {
        try session.buyProduct(productIdentifier: yearly)
        try session.expireSubscription(productIdentifier: yearly)

        let app = try launchToPaywall()
        XCTAssertTrue(element(app, "paywall.plan.\(yearly)").waitForExistence(timeout: 20))
        sleep(2)  // eligibility resolves before the row renders; give it time to (wrongly) appear
        XCTAssertFalse(element(app, "paywall.trial").exists, "no trial line once the intro offer was used")
    }
}
