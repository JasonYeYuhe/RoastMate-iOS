import Foundation

/// Deterministic check for a "make it sendable" rewrite that turns the loan
/// around: the friend owes the user and the rewrite says 「我借了五千塊」 or
/// 「あなたから借りた」. `RoastEngine.rewriteAsSendableDetailed` draws again
/// when this fires, and shows a labelled curated line if it still does.
///
/// Why: zh/ja loan drafts came back swapped in 33 of 60 stored on-device
/// rewrites, English in 0 of 13 (docs/evidence/2026-12-23-loan-fix). Telling
/// the model who lent made it worse: it pasted the line into the message.
///
/// The rule never decides who lent. That cannot be read safely from the text
/// (「借給我弟三千」 is not 「借給我」, and the lender may be a third person). It
/// fires when the rewrite says the user borrowed or owes and the user's own
/// words never do, so a wrong fire costs a redraw, never a false claim.
/// A user who did borrow turns it off. Misses: swaps without a loan word
/// (「我會匯給你」).
enum RewriteLoanCheck {

    /// Only the situation counts as the user's words: the vent draft is model
    /// text and can be swapped itself.
    static func suspectsSwap(_ rewrite: String, situation: String) -> Bool {
        matches(saysUserBorrowed, rewrite) && !matches(userSaysBorrowed, situation)
    }

    /// 我/私 is the user, 你/あなた the other party.
    private static let saysUserBorrowed = [
        // 我跟你借 · 我借了五千 (not 我借給你, 我借你, 我借了你, 我借的是錢, 我借題發揮)
        #"我[^，。！？你]{0,4}[跟向找和同從从]你[^，。！？]{0,6}借"#,
        #"(?<![讓让跟向找和同給给])我借(?!了?[給给你出]|的是|[題题口故機机此過过]|[^，。！？]{0,14}[給给]你)"#,
        // 你借給我 · 要你先借我三千 · 我欠你 (not 好像我欠你) · 還給你 · 要我還
        #"你[^，。！？我]{0,8}借(?:[了過过]?[給给]我|我[\d一二兩两三四五六七八九十百千萬万幾几錢钱])"#,
        #"(?<!像)(?<!像是)(?<!以為)(?<!以为)我(?:[還还][沒没]?)?欠你"#,
        #"[還还][給给]你(?![們们]?(?:一個|一个))|要我(?:在[^，。]{1,8})?[還还]"#,
        // あなたから借りた · あなたから貸した (not あなたから貸してと頼まれた) · あなたは…八千円を貸しました · 貸してもらった
        #"あなた(?:から|に)[^、。]{0,14}お?借り|あなたから[^、。]{0,20}貸し(?!て(?:ほし|欲し|と|くれと))"#,
        #"あなた[がは](?:(?:(?!私|僕|俺|。).){0,40}[をが])?貸し(?!て(?:ほし|欲し|と|くれと))[たてま]"#,
        #"貸して(?:もら[いっ]|いただ|くれた|くださ[いっ]た)"#,
        // あなたから返してほしいと言われた · 私が借りた · あなたに返す
        #"あなた(?:から|に)[^。]{0,30}返[^、。]{0,8}(?:言われ|求められ|催促され)"#,
        #"(?:私|僕|俺)[がはも][^、。]{0,12}(?:借り[たてまっ]|返(?:します|せません|せない|していない))|あなたに[^、。]{0,8}返(?:す|します)"#,
    ].joined(separator: "|")

    /// Generous on purpose: a match only turns the check off.
    private static let userSaysBorrowed = [
        // 我跟同事借 · 我跟我姐借 · 跟阿姨借了 (not 跟我借)
        #"(?:^|[，。！？\n我])[^，。！？\n]{0,6}[跟向找和](?:我(?=[弟妹哥姐姊媽妈爸朋同室老男女表堂閨闺]))?(?!我)[^，。！？\n我]{1,8}借"#,
        // 借給我 (not 借給我弟) · 我欠 · 我借了錢 (not 跟我借了, 我借了他, 我借了錢給他) · 我還他
        #"借[了過过]?[給给]我(?![弟妹哥姐姊媽妈爸朋同室老男女表堂閨闺們们])"#,
        #"我[^，。！？\n]{0,4}欠(?!我)"#,
        #"(?<![跟向找和同問问管])我借[了過过](?![你他她]|[^，。！？\n]{0,12}[給给])"#,
        #"我[^，。！？\n你他她]{0,6}[還还][給给]?[他她錢钱清]"#,
        // 友達に借りた (not 私から借りた) · 貸してくれた · 私が借りた · 返さなきゃ
        #"(?<!私|僕|俺)(?:から|に)[^、。\n]{0,10}借り[たてまっ]"#,
        #"貸して(?:くれ[たまて]|もら[っいう]|いただ)"#,
        #"(?:私|僕|俺)[がはも][^、。\n]{0,10}借り[たてまっ]|返さな(?:きゃ|いと|ければ)"#,
    ].joined(separator: "|")

    private static func matches(_ pattern: String, _ text: String) -> Bool {
        text.range(of: pattern, options: .regularExpression) != nil
    }
}
