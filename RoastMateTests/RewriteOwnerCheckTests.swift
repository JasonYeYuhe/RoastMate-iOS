import XCTest
@testable import RoastMate

/// `RewriteOwnerCheck` decides when "make it sendable" draws a second time
/// because the rewrite gave the other party's thing to the user. The flips
/// below are real outputs from the macOS 27.3 probe (2026-12-17).
final class RewriteOwnerCheckTests: XCTestCase {

    private let dishesZh = "室友的碗盤可以在水槽放三四天，都發臭了，我請他洗一下，他說我「很計較」。\n碗盤在水槽泡三天都發臭了，我叫他洗一下，他說我「很計較」？"
    private let dishesJa = "ルームメイトが洗い物を何日も放置して、注意したら「細かすぎ」と言われた。\n何日もシンクに皿放置しといて細かすぎって何様だよ。自分の皿くらい自分で洗え。"

    func testFiresWhenTheOtherPartysThingBecomesTheUsers() {
        XCTAssertTrue(RewriteOwnerCheck.suspectsOwnerFlip(
            "我的碗盤在水槽泡了三天還發臭，我請你洗一下，你說我「很計較」。", userText: dishesZh))
        XCTAssertTrue(RewriteOwnerCheck.suspectsOwnerFlip(
            "あなたはシンクに皿を何日も置いているのに「細かすぎ」と言っています。私の皿は自分で洗ってください。",
            userText: dishesJa))
        XCTAssertTrue(RewriteOwnerCheck.suspectsOwnerFlip(
            "My bike has been in the hallway for two weeks. Please move it.",
            userText: "My roommate's bike has been blocking our hallway for two weeks."))
    }

    func testQuietWhenTheRewriteKeepsTheOwner() {
        XCTAssertFalse(RewriteOwnerCheck.suspectsOwnerFlip(
            "你把碗盤放在水槽裡三四天都發臭了，我請你洗一下，你說我「很計較」。", userText: dishesZh))
        XCTAssertFalse(RewriteOwnerCheck.suspectsOwnerFlip(
            "Your bike has been in the hallway for two weeks. Please move it.",
            userText: "My roommate's bike has been blocking our hallway for two weeks."))
    }

    func testQuietWhenTheUserCalledItTheirs() {
        // 我的X, and 我X without 的
        XCTAssertFalse(RewriteOwnerCheck.suspectsOwnerFlip(
            "你把我的報告說成是你的。", userText: "主管把我的報告說成是他的。"))
        XCTAssertFalse(RewriteOwnerCheck.suspectsOwnerFlip(
            "你每天把報表丟到我的桌上。", userText: "同事每天把報表丟到我桌上。"))
        // "my X", and "my damn X"
        XCTAssertFalse(RewriteOwnerCheck.suspectsOwnerFlip(
            "You presented my report as yours.", userText: "You stole my damn report.\nMy manager took credit."))
    }

    func testQuietOnThingsThatAreNotInTheUsersText() {
        XCTAssertFalse(RewriteOwnerCheck.suspectsOwnerFlip(
            "私のことを細かすぎと言うのはやめてください。", userText: dishesJa),
                       "「私のこと」 is \"me\": X must start with kanji or katakana")
        XCTAssertFalse(RewriteOwnerCheck.suspectsOwnerFlip(
            "我的意思是，請你今天把碗盤洗好。", userText: dishesZh))
        XCTAssertFalse(RewriteOwnerCheck.suspectsOwnerFlip(
            "Say that to my face again.", userText: "draft\nsituation"))
    }
}
