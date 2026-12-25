import XCTest
import StoreKitTest

final class BareTests: XCTestCase {
    func test_barePurchase() throws {
        let session = try SKTestSession(configurationFileNamed: "Configuration")
        session.resetToDefaultState()
        session.clearTransactions()
        session.disableDialogs = true
        let app = XCUIApplication()
        app.launch()
        let buy = app.buttons["Buy"]
        let ready = expectation(for: NSPredicate(format: "isEnabled == true"), evaluatedWith: buy)
        wait(for: [ready], timeout: 20)
        buy.tap()
        let result = app.staticTexts["result"]
        let done = expectation(for: NSPredicate(format: "label == 'success'"), evaluatedWith: result)
        let ok = XCTWaiter().wait(for: [done], timeout: 25) == .completed
        XCTAssertTrue(ok, "result after 25 s: \(result.label)")
    }
}
