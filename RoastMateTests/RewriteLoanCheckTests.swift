import XCTest
@testable import RoastMate

/// Rows marked "stored" are real on-device rewrites from docs/evidence.
final class RewriteLoanCheckTests: XCTestCase {

    private let lentZh = "朋友小美跟我借了五千塊說下個月還，已經半年了，每次問都說手頭緊，IG卻天天在吃大餐。"
    private let lentJa = "友達に貸した三万円が半年返ってこない。催促したら「細かいね」と言われた。"

    func testFires_whenTheRewriteSaysTheUserBorrowed() {
        for text in [
            "我借了五千塊說下個月還，已經半年了，但你每次都說手頭緊，卻在 IG 上花錢。請儘快處理。",  // stored
            "我要求兩萬塊錢半年內還給你。若未收到，我將不再考慮此事。",  // stored
            "我說薪水還沒下來，要你先借我三千。發薪日都過兩次了，你卻連提都沒提。",  // stored
            "你借给我穿的羽绒服，今天还穿着去上班。",  // stored
            "你說親戚之間不需要算清楚，但一萬二是我一個月存下來的錢，你卻要我還快一年。",  // stored
            "我跟你借的五千塊拖了半年。", "我還沒欠你錢，我欠你五千塊。",
        ] { XCTAssertTrue(RewriteLoanCheck.suspectsSwap(text, situation: lentZh), text) }
        for text in [
            "あなたから三万円を借りたのは半年だ。期限は守ってほしい。",  // stored
            "あなたから三万円の返済を求められたのに「細かいね」と言われた。借りた分は返せ。",  // stored
            "あなたは財布を忘れたと言って、帰りのタクシー代八千円を貸した。給料日に返すと言ったのに、まだ連絡がない。",  // stored
            "あなたが貸した三万円を半年も返さずにいる。",  // stored
            "あなたから三万円を貸してもらったのに、半年経っても返してもらえない。",  // stored
            "あなたから貸した三万円を半年経っても返してもらえないです。",  // stored
        ] { XCTAssertTrue(RewriteLoanCheck.suspectsSwap(text, situation: lentJa), text) }
    }

    func testSilent_whenTheRewriteHasItRight() {
        for text in [
            "我借給你五千塊，說下個月會還，已經半年了，但你卻說手頭緊。請把錢還給我。",  // stored
            "你借我的羽绒服穿了好几天，那是我自己的。",  // stored
            "你借的兩萬塊半年沒還。我希望你能儘快處理。",  // stored
            "你把我的電鑽再借給你姊夫？我已經三次要求你下次拿給我。",  // stored
            "我借你五千塊，說好下個月還。", "我借了你五千塊，請匯給我。", "我借的是錢，不是人情。",
            "現在搞得好像我欠你錢一樣。", "現在搞得像是我欠你。", "你還我一個公道。",
        ] { XCTAssertFalse(RewriteLoanCheck.suspectsSwap(text, situation: lentZh), text) }
        for text in [
            "三万円を貸したのに半年も返ってこない。細かいことばかり言わないで、返してほしい。",  // stored
            "あなたから三万円を返してもらえない。借りた分は返せ。",  // stored
            "あなたは「別れたから」と、四万五千円の修理代を無視しています。それは私が貸したお金です。",
            "あなたから三万円を貸してほしいと頼まれたのに、半年経っても返ってこない。",  // stored
            "私があなたに貸した三万円を返してください。",
        ] { XCTAssertFalse(RewriteLoanCheck.suspectsSwap(text, situation: lentJa), text) }
    }

    /// The user lent, in wordings that look like borrowing.
    func testStaysOn_whenTheUserLent() {
        for situation in [
            "上禮拜借給我弟三千塊，他到現在都不還。", "去年借給我表哥五萬開店，到現在沒消息。",
            "我借了他五千，他說沒這回事。", "我借了五千給同事，到現在沒還。", "室友跟我借了吹風機弄壞了。",
        ] { XCTAssertTrue(RewriteLoanCheck.suspectsSwap("我借了五千塊。", situation: situation), situation) }
        XCTAssertTrue(RewriteLoanCheck.suspectsSwap("あなたから借りたお金。", situation: "後輩が私から借りた本を返してくれない。"))
    }

    /// The user did borrow, so 「我借了」 is right.
    func testTurnsOff_whenTheUserBorrowed() {
        for situation in [
            "我跟同事借了一千五，講好這禮拜五領錢就給他。", "年初跟阿姨借了四萬繳學費，我每個月都有還。",
            "朋友借給我的相機被我弄丟了。", "我欠室友三千塊。", "我借了五千塊，說好下個月還。", "我跟我姐借了钱，她天天催。",
        ] { XCTAssertFalse(RewriteLoanCheck.suspectsSwap("我借了五千塊。", situation: situation), situation) }
        for situation in [
            "先輩に二万円借りていて、来月のボーナスで返すと伝えた。", "友達に借りたワンピースをちゃんと返した。",
            "親が貸してくれたお金のことで毎日言われる。",
        ] { XCTAssertFalse(RewriteLoanCheck.suspectsSwap("あなたから借りたお金。", situation: situation), situation) }
    }

    func testEnglishNeverFires() {
        XCTAssertFalse(RewriteLoanCheck.suspectsSwap("I borrowed $450 from you.", situation: "Covered my cousin's car repair, $450."))
    }
}
