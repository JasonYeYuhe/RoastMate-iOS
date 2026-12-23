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
/// words never do, so a wrong fire costs two draws, never a false claim.
/// A user who did borrow turns it off. Misses: swaps without a loan word
/// (「我會匯給你」).
enum RewriteLoanCheck {

    /// `situation` must be the user's own words, not a message they received.
    /// The vent draft is left out: it is model text and can be swapped itself.
    static func suspectsSwap(_ rewrite: String, situation: String) -> Bool {
        matches(saysUserBorrowed, rewrite) && !matches(userSaysBorrowed, situation)
    }

    private static let num = #"\d一二兩两三四五六七八九十百千萬万幾几"#
    private static let kin = "弟妹哥姐姊媽妈爸朋同室老男女表堂閨闺"

    /// 我/私 is the user, 你/あなた the other party.
    private static let saysUserBorrowed = [
        // 我跟你借 (not 我沒跟你借, 好像我跟你借, 我想跟你談借錢的事)
        #"(?<!像)(?<!像是)我(?![^，。！？]{0,3}[沒没])[^，。！？你妳您]{0,4}[跟向找和同從从][你妳您](?:(?![談谈聊說说講讲提討讨確确商])[^，。！？]){0,6}借"#,
        // 我借了五千 (not 跟我借, 我借給你, 我借了你, 我借的是錢, 我借題發揮, 我借了五千幫你)
        #"(?<![讓让跟向找和同給给問问管求要請请託托])我(?:之前|當時|当时|上[個个]月|已經|已经)?借(?!了?[給给你妳您出]|的是|[題题口故機机此過过住用]|[^，。！？]{0,14}[給给幫帮][你妳您])"#,
        // 你借給我 · 你借了五千塊給我 · 要你先借我三千 (not 你借我錢半年都不還)
        #"你[^，。！？我]{0,8}借(?:[了過过]?(?:[\#(num)]+[塊块元]?)?[錢钱]?[給给]我|我[\#(num)錢钱](?![^。！？]{0,14}[不沒没][還还]))"#,
        // 我欠你 (not 好像我欠你, 不是我欠你, 搞得我欠你)
        #"(?<![像副得成彿佛跟])(?<!像是|不是|以為|以为)我(?:[還还][沒没]?|已經|已经|仍)?欠(?:[了著着]?[你妳您]|的[\#(num)錢钱])"#,
        // 還給你 · 會還你 · 要我還 (not 還給你一個, 我還給你時間, 你的東西我還給你)
        #"(?<!我)(?<![你妳您]的[^，。！？\#(num)錢钱]{0,12})[還还][給给][你妳您](?![們们]?(?:一個|一个))"#,
        #"[會会就沒没][還还][你妳您](?![們们一])|[要叫催求]我(?:在[^，。]{1,8})?[還还](?=[錢钱款給给你妳清快了，。！？\#(num)]|$)"#,
        // あなたから借りた · あなたから貸した · 貸された (not あなたから頼まれて貸した, 借りた覚え)
        #"あなた(?:から|に)(?!は)[^、。]{0,14}お?借り(?!た?覚え)"#,
        #"あなたから(?:(?!頼|言われ|お願い|相談)[^、。]){0,20}貸(?:され|し(?!\#(asked)))"#,
        // あなたは…八千円を貸しました (not あなたが…と言うから…貸した)
        #"あなた(?!は貸した[^。]{0,25}返(?!してほし))[がは](?:(?:(?!私|僕|俺|こちら|うち|自分|から|ので|ため|。).){0,40}[をが])?貸し(?!\#(asked))[たてま]"#,
        #"貸して(?:もら(?:った|って|い(?!た))|いただ(?!け|きた)|くれ(?:た(?!ら)|て|まし)|くださ(?:った|って|いま))"#,
        // あなたから返してほしいと言われた · 私が借りた · あなたに返す (not 私が貸した…返していない)
        #"あなた(?:から|に)[^。]{0,30}返(?:して|せと|済)[^、。]{0,8}(?:言われ|求められ|催促され)"#,
        #"(?:私|僕|俺)[がはも](?:(?!貸し|あなた[がはも])[^、。]){0,12}(?:借り[たてまっ]|返(?:します|せません|せない|していない))"#,
        #"あなたに(?!は)(?:(?!返事|言い)[^、。]){0,8}返(?:す(?!気|つもり|意思|たび)|し?します)"#,
    ].joined(separator: "|")

    /// 貸して + a request: the other party asked for the loan.
    private static let asked = "て(?:ほし|欲し|と|くれ(?![たてま])|もらえ|ください|」)"

    /// Generous: a match only turns the check off. But not for the usual ways a
    /// lender complains (跟我說下個月還錢, 好像我欠他, 勝手に借りていく).
    private static let userSaysBorrowed = [
        // 我跟同事借 · 我跟我姐借 · 跟阿姨借了 (not 跟我借, 我跟他要之前借的)
        #"(?:^|[，。！？\n我])[^，。！？\n他她]{0,12}[跟向找和](?:我(?=[\#(kin)]))?(?!我)(?:(?![要討讨提說说講讲催拿談谈])[^，。！？\n我]){1,8}借(?![他她給给])"#,
        // 借給我 (not 借給我弟) · 我欠 · 欠室友 (not 我同事欠, 欠我)
        #"借[了過过]?[給给]我(?![\#(kin)們们])"#,
        #"(?<![像副得成])(?<!像是)我(?![\#(kin)前最又不])[^，。！？\n借]{0,4}欠(?![了過过著着]?我)|(?:^|[，。！？\n])[還还]?欠(?=[他她朋同室])"#,
        // 我借了錢 (not 跟我借了, 我借了他, 我借了朋友五千, 我借了錢給他) · 我借室友的
        #"(?<![跟向找和同問问管])我(?:之前|上[個个]月|上次|去年|已經|已经)?借[了過过](?![你他她](?!的)|(?:朋友|同事|室友|同學|同学|對方|对方)(?!的)|[錢钱]出|[^，。！？\n]{0,12}[給给])"#,
        #"我借(?:朋友|同事|室友|他|她)的(?![\#(num)錢钱])"#,
        // 我還他 · 我每個月都還錢 (not 跟我說…還錢, 我叫他還錢)
        #"(?<![跟向對对應应訴诉])我(?:(?![請请叫催等讓让問问])[^，。！？\n你他她]){0,6}[還还][給给]?(?:[他她錢钱]|清(?!楚))"#,
        // 友達に借りた (not 私から借りた, 勝手に借りていく) · 貸してくれた · 私が借りた · 返さなきゃ
        #"(?<!私|僕|俺|勝手|すぐ|さら|時|の)(?<![月年週日前])(?:から|に)(?:(?!貸し|返す)[^、。\n]){0,10}借り(?!て(?:い[っくき]|った|きた)|た覚え)[たてまっし]"#,
        #"貸して(?:くれ(?:た(?!ら)|ま|て)|もら[っいう]|いただ)"#,
        #"(?:私|僕|俺)[がはも][^、。\n]{0,10}借り[たてまっ]|返さな(?:きゃ|いと(?!言)|ければ)"#,
    ].joined(separator: "|")

    /// Quoted words are somebody else's: 他說「我下個月還錢」. But the model
    /// sometimes wraps its whole message in quotes: unwrap that first.
    private static func matches(_ pattern: String, _ text: String) -> Bool {
        text.replacingOccurrences(of: #"\A\s*[「『“]([^「」『』“”]*)[」』”]\s*\z"#, with: "$1", options: .regularExpression)
            .replacingOccurrences(of: #"「[^」]*」|『[^』]*』|“[^”]*”"#, with: "", options: .regularExpression)
            .range(of: pattern, options: .regularExpression) != nil
    }
}
