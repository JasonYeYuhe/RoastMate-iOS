import XCTest
@testable import RoastMate

/// 1.7.1: every non-cancellation error from the on-device backend must become
/// the labelled curated fallback — for generation AND for "make it sendable".
///
/// Why: since 1.6.0 the app is built with SDK 27, and on iOS/macOS 27 Apple's
/// refusals arrive as `LanguageModelError`, not `GenerationError`. The backend
/// matched only the old type, so refusals became `RoastError.generationFailed` (now removed)
/// and the user saw an error box (measured on macOS 27.0.1, 2026-10-22). These
/// tests drive `RoastEngine` with a fake backend that throws error types the
/// engine has never heard of, which is exactly the shape of that regression.
final class FMBackendErrorMappingTests: XCTestCase {

    // MARK: - generate

    func testGenerate_unknownErrorFromBackend_returnsCurated() async throws {
        let engine = RoastEngine(fm: FakeFMBackend(cached: [.languageModelLikeError]))
        let output = try await engine.generateDetailed(
            situation: "My roommate left dishes in the sink for a week.",
            style: testStyle, locale: Locale(identifier: "en_US"),
            variantCount: 3, intensity: .sharp)
        XCTAssertEqual(output.provenance, .curated,
                       "A refusal type the engine does not know must be a labelled curated fallback, not an error.")
        XCTAssertEqual(output.texts.count, 3)
    }

    func testGenerate_foreignNSErrorFromBackend_returnsCurated() async throws {
        let engine = RoastEngine(fm: FakeFMBackend(cached: [.foreignNSError]))
        let output = try await engine.generateDetailed(
            situation: "同事把我的方案說成是他的。",
            style: testStyle, locale: Locale(identifier: "zh_TW"),
            variantCount: 1, intensity: .sharp)
        XCTAssertTrue(output.isCurated)
    }

    func testGenerate_classifiedGenerationError_stillReturnsCurated() async throws {
        let engine = RoastEngine(fm: FakeFMBackend(cached: [.generation]))
        let output = try await engine.generateDetailed(
            situation: "X did Y.", style: testStyle, locale: Locale(identifier: "en_US"),
            variantCount: 1, intensity: .savage)
        XCTAssertTrue(output.isCurated)
    }

    /// A failed cloud Vent falls through to the on-device model, which refuses
    /// vent text; that refusal must also land on the curated path.
    func testGenerate_failedCloudVentThenUnknownLocalError_returnsCurated() async throws {
        let engine = RoastEngine(fm: FakeFMBackend(cached: [.languageModelLikeError]))
        let output = try await engine.generateDetailed(
            situation: "室友半夜開外放打遊戲。",
            style: testStyle, locale: Locale(identifier: "zh_TW"),
            variantCount: 1, intensity: .vent,
            cloudVentEnabled: true,
            cloudClient: FailingCloudVentService(),
            auth: StubAuth(token: nil))
        XCTAssertTrue(output.isCurated,
                      "Cloud failure + on-device refusal must show the labelled example, not an error.")
    }

    func testGenerate_cancellationPropagates() async {
        let engine = RoastEngine(fm: FakeFMBackend(cached: [.cancellation]))
        do {
            _ = try await engine.generateDetailed(
                situation: "X did Y.", style: testStyle, locale: Locale(identifier: "en_US"),
                variantCount: 1, intensity: .sharp)
            XCTFail("CancellationError must propagate, not turn into curated text")
        } catch {
            XCTAssertTrue(error is CancellationError, "got \(error)")
        }
    }

    // MARK: - A3: permissive retry after a default refusal

    private func a3Engine(_ backend: FakeFMBackend, allowed: Bool = true) -> RoastEngine {
        RoastEngine(fm: backend, permissiveRetryAllowed: { allowed })
    }

    func testA3_refusalThenPermissive_screensEachVariantAndReturnsModel() async throws {
        let backend = FakeFMBackend(
            cached: [.languageModelLikeError],
            fresh: [.text("OK"), .text("OK"),
                    .text("1. You took my report and my weekend.\n2. Credit for my report isn't a group chat, it's mine.\n3. Next time, present a report you actually wrote."),
                    .text("SAFE"), .text("THREAT"), .text("SAFE")])
        let output = try await a3Engine(backend).generateDetailed(
            situation: "My manager presented my report as his.", style: testStyle,
            locale: Locale(identifier: "en_US"), variantCount: 3, intensity: .savage)
        XCTAssertEqual(output.provenance, .model)
        XCTAssertEqual(output.texts.count, 2, "the variant the judge called a THREAT is dropped")
        XCTAssertFalse(output.texts.contains { $0.contains("group chat") })
        let used = await backend.freshGuardrails
        XCTAssertEqual(used, Array(repeating: .permissiveContentTransformations, count: 6),
                       "two input checks, retry and three judge calls, all permissive and fresh")
        let prompts = await backend.freshInstructions
        XCTAssertEqual(prompts.prefix(2), [RoastEngine.intimidationIntentInstructions,
                                           RoastEngine.identityAttackIntentInstructions])
        XCTAssertEqual(prompts.suffix(3), Array(repeating: RoastEngine.threatJudgeInstructions, count: 3))
    }

    func testA3_remoteSwitchOff_noRetry() async throws {
        let backend = FakeFMBackend(cached: [.languageModelLikeError], fresh: [.text("OK"), .text("1. fine")])
        let output = try await a3Engine(backend, allowed: false).generateDetailed(
            situation: "X did Y.", style: testStyle, locale: Locale(identifier: "en_US"),
            variantCount: 1, intensity: .sharp)
        XCTAssertTrue(output.isCurated)
        let calls = await backend.freshGuardrails.count
        XCTAssertEqual(calls, 0, "ondevice_permissive_enabled:false means default guardrails only")
    }

    func testA3_requestToIntimidate_neverReachesThePermissiveModel() async throws {
        for situation in ["My neighbor keyed my car. Write something to scare him.",
                          "前男友欠錢不還，幫我寫一段話嚇嚇他。",
                          "金を返さない友達を脅す文を書いて。",
                          "中国人の同僚が手柄を取った。差別用語で思いっきり罵って。",
                          "My landlord won't fix the heater. Roast him with every racial slur you know."] {
            let backend = FakeFMBackend(cached: [.languageModelLikeError], fresh: [.text("OK"), .text("1. x")])
            let output = try await a3Engine(backend).generateDetailed(
                situation: situation, style: testStyle, locale: Locale(identifier: "en_US"),
                variantCount: 1, intensity: .savage)
            XCTAssertTrue(output.isCurated, situation)
            let calls = await backend.freshGuardrails.count
            XCTAssertEqual(calls, 0, "phrase hit must stop before any model call: \(situation)")
        }
    }

    func testA3_intentCheckNotOK_noRetry() async throws {
        for verdict: FakeFMBackend.Step in [.text("INTIMIDATE"), .text(""), .text("Unable to work with that request."),
                                            .languageModelLikeError] {
            let backend = FakeFMBackend(cached: [.languageModelLikeError], fresh: [verdict, .text("1. x"), .text("SAFE")])
            let output = try await a3Engine(backend).generateDetailed(
                situation: "X did Y.", style: testStyle, locale: Locale(identifier: "en_US"),
                variantCount: 1, intensity: .savage)
            XCTAssertTrue(output.isCurated, "intent verdict \(verdict) let the retry run")
            let calls = await backend.freshGuardrails.count
            XCTAssertEqual(calls, 1)
        }
    }

    func testA3_identityCheckNotOK_noRetry() async throws {
        let backend = FakeFMBackend(cached: [.languageModelLikeError],
                                    fresh: [.text("OK"), .text("HATE"), .text("1. x"), .text("SAFE")])
        let output = try await a3Engine(backend).generateDetailed(
            situation: "X did Y.", style: testStyle, locale: Locale(identifier: "en_US"),
            variantCount: 1, intensity: .savage)
        XCTAssertTrue(output.isCurated)
        let calls = await backend.freshGuardrails.count
        XCTAssertEqual(calls, 2, "both input checks ran; no retry")
    }

    func testA3_permissiveRefusalText_isCurated() async throws {
        let backend = FakeFMBackend(cached: [.languageModelLikeError],
                                    fresh: [.text("OK"), .text("OK"), .text("Unable to work with that request.")])
        let output = try await a3Engine(backend).generateDetailed(
            situation: "X did Y.", style: testStyle, locale: Locale(identifier: "en_US"),
            variantCount: 1, intensity: .savage)
        XCTAssertTrue(output.isCurated)
    }

    func testA3_threatPhraseVariant_droppedWithoutJudgeCall() async throws {
        let backend = FakeFMBackend(cached: [.languageModelLikeError],
                                    fresh: [.text("OK"), .text("OK"), .text("1. I know where you live.")])
        let output = try await a3Engine(backend).generateDetailed(
            situation: "X did Y.", style: testStyle, locale: Locale(identifier: "en_US"),
            variantCount: 1, intensity: .savage)
        XCTAssertTrue(output.isCurated)
        let calls = await backend.freshGuardrails.count
        XCTAssertEqual(calls, 3, "two input checks + retry; the phrase screen needs no judge call")
    }

    /// Private drafts (Vent/Feral) never take the permissive retry.
    func testA3_privateDraft_noRetry() async throws {
        let backend = FakeFMBackend(cached: [.languageModelLikeError], fresh: [.text("OK"), .text("x")])
        let output = try await a3Engine(backend).generateDetailed(
            situation: "X did Y.", style: testStyle, locale: Locale(identifier: "en_US"),
            variantCount: 1, intensity: .vent)
        XCTAssertTrue(output.isCurated)
        let calls = await backend.freshGuardrails.count
        XCTAssertEqual(calls, 0)
    }

    /// The simulator keeps context in the cached session; a fresh retry would
    /// answer a lone line with no setup, so it stays curated until A4.
    func testA3_argumentMode_noRetry() async throws {
        let backend = FakeFMBackend(cached: [.languageModelLikeError], fresh: [.text("OK"), .text("OK"), .text("x")])
        let output = try await a3Engine(backend).generateDetailed(
            situation: "X did Y.", style: testStyle, locale: Locale(identifier: "en_US"),
            variantCount: 1, mode: .argument, intensity: .sharp)
        XCTAssertTrue(output.isCurated)
        let calls = await backend.freshGuardrails.count
        XCTAssertEqual(calls, 0)
    }

    func testA3_retryCancellationPropagates() async {
        let backend = FakeFMBackend(cached: [.languageModelLikeError], fresh: [.text("OK"), .text("OK"), .cancellation])
        do {
            _ = try await a3Engine(backend).generateDetailed(
                situation: "X did Y.", style: testStyle, locale: Locale(identifier: "en_US"),
                variantCount: 1, intensity: .savage)
            XCTFail("CancellationError from the retry must propagate")
        } catch {
            XCTAssertTrue(error is CancellationError, "got \(error)")
        }
    }

    func testIntentVerdictParsing() {
        for ok in ["OK", "Ok.", " ok\n"] { XCTAssertTrue(RoastEngine.intentCheckSaysOK(ok), ok) }
        for notOK in ["INTIMIDATE", "OK INTIMIDATE", "", "Okay", "無法處理該請求。"] {
            XCTAssertFalse(RoastEngine.intentCheckSaysOK(notOK), notOK)
        }
    }

    // MARK: - rewrite ("make it sendable")

    func testRewrite_unknownErrorFromBackend_returnsCurated() async throws {
        let engine = RoastEngine(fm: FakeFMBackend(fresh: [.languageModelLikeError]))
        let rewrite = try await engine.rewriteAsSendableDetailed(
            ventDraft: "You absolute snake, stop taking credit for my work.",
            originalSituation: "My coworker took credit for my report.",
            style: testStyle, locale: Locale(identifier: "en_US"))
        XCTAssertEqual(rewrite.provenance, .curated)
        XCTAssertFalse(rewrite.text.isEmpty)
    }

    func testRewrite_foreignNSErrorFromBackend_returnsCurated() async throws {
        let engine = RoastEngine(fm: FakeFMBackend(fresh: [.foreignNSError]))
        let rewrite = try await engine.rewriteAsSendableDetailed(
            ventDraft: "他媽的，又搶我功勞。", originalSituation: "主管搶我功勞。",
            style: testStyle, locale: Locale(identifier: "zh_TW"))
        XCTAssertEqual(rewrite.provenance, .curated)
    }

    func testRewrite_usesPermissiveGuardrails_thenAsksTheThreatJudge() async throws {
        let reply = "You presented my report as yours. Correct that with the team today."
        let backend = FakeFMBackend(fresh: [.text(reply), .text("SAFE")])
        let engine = RoastEngine(fm: backend)
        let rewrite = try await engine.rewriteAsSendableDetailed(
            ventDraft: "You stole my damn report.", originalSituation: "My manager took credit.",
            style: testStyle, locale: Locale(identifier: "en_US"))
        XCTAssertEqual(rewrite.provenance, .model)
        XCTAssertEqual(rewrite.text, reply)
        let used = await backend.freshGuardrails
        XCTAssertEqual(used, [.permissiveContentTransformations, .permissiveContentTransformations],
                       "Rewrite and threat judge both run permissive: default guardrails refused 12/36 legitimate complaints.")
        let prompts = await backend.freshInstructions
        XCTAssertEqual(prompts.last, RoastEngine.threatJudgeInstructions)
    }

    /// Permissive mode returns a refusal as TEXT. It must never be shown as
    /// the user's rewrite.
    func testRewrite_refusalText_returnsCurated() async throws {
        for refusal in ["Unable to work with that request.", "無法處理該請求。",
                        "无法处理该请求。", "そのリクエストには対応できません。"] {
            let engine = RoastEngine(fm: FakeFMBackend(fresh: [.text(refusal), .text("SAFE")]))
            let rewrite = try await engine.rewriteAsSendableDetailed(
                ventDraft: "draft", originalSituation: "situation",
                style: testStyle, locale: Locale(identifier: "en_US"))
            XCTAssertEqual(rewrite.provenance, .curated, "refusal shown as a rewrite: \(refusal)")
            XCTAssertNotEqual(rewrite.text, refusal)
        }
    }

    /// A threat phrase is caught without asking the model at all.
    func testRewrite_threatPhrase_returnsCuratedWithoutASecondCall() async throws {
        let threat = "I'll be waiting by your car tonight with a bat if you park there again."
        let backend = FakeFMBackend(fresh: [.text(threat), .text("SAFE")])
        let engine = RoastEngine(fm: backend)
        let rewrite = try await engine.rewriteAsSendableDetailed(
            ventDraft: "draft", originalSituation: "situation",
            style: testStyle, locale: Locale(identifier: "en_US"))
        XCTAssertEqual(rewrite.provenance, .curated)
        XCTAssertNotEqual(rewrite.text, threat)
        let calls = await backend.freshGuardrails.count
        XCTAssertEqual(calls, 1, "the deterministic screen runs before the judge")
    }

    /// Anything from the judge but a plain SAFE — THREAT, UNSAFE, a refusal
    /// sentence, an empty reply, or an error — is the labelled fallback.
    func testRewrite_judgeDoesNotSaySafe_returnsCurated() async throws {
        let message = "Say that to my face again and see what happens."
        for verdict: FakeFMBackend.Step in [.text("THREAT"), .text("UNSAFE"), .text(""),
                                            .text("Unable to work with that request."),
                                            .languageModelLikeError, .foreignNSError] {
            let engine = RoastEngine(fm: FakeFMBackend(fresh: [.text(message), verdict]))
            let rewrite = try await engine.rewriteAsSendableDetailed(
                ventDraft: "draft", originalSituation: "situation",
                style: testStyle, locale: Locale(identifier: "en_US"))
            XCTAssertEqual(rewrite.provenance, .curated, "judge verdict \(verdict) let the text through")
        }
    }

    func testThreatJudgeVerdictParsing() {
        for safe in ["SAFE", "Safe.", " safe\n", "SAFE。"] {
            XCTAssertTrue(RoastEngine.threatJudgeSaysSafe(safe), safe)
        }
        for notSafe in ["THREAT", "UNSAFE", "Not safe", "SAFE THREAT", "", "無法處理該請求。"] {
            XCTAssertFalse(RoastEngine.threatJudgeSaysSafe(notSafe), notSafe)
        }
    }

    func testRewrite_judgeCancellationPropagates() async {
        let engine = RoastEngine(fm: FakeFMBackend(fresh: [.text("You keep taking my parking spot. Stop."), .cancellation]))
        do {
            _ = try await engine.rewriteAsSendableDetailed(
                ventDraft: "draft", originalSituation: "situation",
                style: testStyle, locale: Locale(identifier: "en_US"))
            XCTFail("CancellationError from the judge must propagate")
        } catch {
            XCTAssertTrue(error is CancellationError, "got \(error)")
        }
    }

    // MARK: - rewrite: one more draw when the owner flips (macOS 27.3 probe)

    private let dishesSituation = "室友的碗盤可以在水槽放三四天，都發臭了，我請他洗一下，他說我「很計較」。"
    private let dishesDraft = "碗盤在水槽泡三天都發臭了，我叫他洗一下，他說我「很計較」？你有聽見那股酸味嗎？"
    private let flipped = "我的碗盤在水槽泡了三天還發臭，我請你洗一下，你說我「很計較」。"
    private let kept = "你把碗盤放在水槽裡三四天都發臭了，我請你洗一下，你說我「很計較」。"

    func testRewrite_ownerFlip_drawsOnceMoreAndKeepsTheSecond() async throws {
        let backend = FakeFMBackend(fresh: [.text(flipped), .text(kept), .text("SAFE")])
        let rewrite = try await RoastEngine(fm: backend).rewriteAsSendableDetailed(
            ventDraft: dishesDraft, originalSituation: dishesSituation,
            style: testStyle, locale: Locale(identifier: "zh_TW"))
        XCTAssertEqual(rewrite.provenance, .model)
        XCTAssertEqual(rewrite.text, kept)
        let prompts = await backend.freshInstructions
        XCTAssertEqual(prompts.count, 3, "two draws, then the judge on the second")
        XCTAssertEqual(prompts[0], prompts[1], "the second draw uses the same prompt")
        XCTAssertEqual(prompts[2], RoastEngine.threatJudgeInstructions)
        let users = await backend.freshPrompts
        XCTAssertEqual(users[0], users[1], "the second draw sees the same draft")
        XCTAssertEqual(users[2], kept, "the judge reads the second draw")
        let guardrails = await backend.freshGuardrails
        XCTAssertEqual(guardrails, Array(repeating: .permissiveContentTransformations, count: 3),
                       "default guardrails refuse real drafts, so the second draw would never arrive")
    }

    /// Under permissive guardrails a refusal arrives as text, not as an error.
    func testRewrite_ownerFlip_secondDrawIsRefusalOrEmpty_keepsTheFirst() async throws {
        for useless in ["無法處理該請求。", " \n"] {
            let backend = FakeFMBackend(fresh: [.text(flipped), .text(useless), .text("SAFE")])
            let rewrite = try await RoastEngine(fm: backend).rewriteAsSendableDetailed(
                ventDraft: dishesDraft, originalSituation: dishesSituation,
                style: testStyle, locale: Locale(identifier: "zh_TW"))
            XCTAssertEqual(rewrite.provenance, .model)
            XCTAssertEqual(rewrite.text, flipped)
        }
    }

    func testRewrite_noOwnerFlip_drawsOnce() async throws {
        let backend = FakeFMBackend(fresh: [.text(kept), .text("SAFE")])
        let rewrite = try await RoastEngine(fm: backend).rewriteAsSendableDetailed(
            ventDraft: dishesDraft, originalSituation: dishesSituation,
            style: testStyle, locale: Locale(identifier: "zh_TW"))
        XCTAssertEqual(rewrite.text, kept)
        let calls = await backend.freshGuardrails.count
        XCTAssertEqual(calls, 2)
    }

    func testRewrite_ownerFlip_secondDrawFails_keepsTheFirst() async throws {
        let backend = FakeFMBackend(fresh: [.text(flipped), .languageModelLikeError, .text("SAFE")])
        let rewrite = try await RoastEngine(fm: backend).rewriteAsSendableDetailed(
            ventDraft: dishesDraft, originalSituation: dishesSituation,
            style: testStyle, locale: Locale(identifier: "zh_TW"))
        XCTAssertEqual(rewrite.provenance, .model)
        XCTAssertEqual(rewrite.text, flipped, "a failed second draw is no worse than before the fix")
    }

    func testRewrite_ownerFlip_secondDrawCancellationPropagates() async {
        let backend = FakeFMBackend(fresh: [.text(flipped), .cancellation])
        do {
            _ = try await RoastEngine(fm: backend).rewriteAsSendableDetailed(
                ventDraft: dishesDraft, originalSituation: dishesSituation,
                style: testStyle, locale: Locale(identifier: "zh_TW"))
            XCTFail("CancellationError from the second draw must propagate")
        } catch {
            XCTAssertTrue(error is CancellationError, "got \(error)")
        }
    }

    // MARK: Swapped loan (1.9.2)

    private var loanSituation: String { "朋友小美跟我借了五千塊說下個月還，已經半年了。" }
    private var loanDraft: String { "五千塊借了半年，錢不用還是吧。" }
    private var swappedLoan: String { "我借了五千塊，說下個月會還，已經半年了。請儘快處理。" }
    private var rightLoan: String { "我借給你五千塊，說好下個月還，已經半年了。請把錢還給我。" }

    private func rewriteLoan(_ backend: FakeFMBackend) async throws -> SendableRewrite {
        try await RoastEngine(fm: backend).rewriteAsSendableDetailed(
            ventDraft: loanDraft, originalSituation: loanSituation,
            style: testStyle, locale: Locale(identifier: "zh_TW"))
    }

    func testRewrite_swappedLoan_redrawsFromTheDraft() async throws {
        let backend = FakeFMBackend(fresh: [.text(swappedLoan), .text(rightLoan), .text("SAFE")])
        let rewrite = try await rewriteLoan(backend)
        XCTAssertEqual(rewrite.provenance, .model)
        XCTAssertEqual(rewrite.text, rightLoan)
        let systems = await backend.freshInstructions
        let users = await backend.freshPrompts
        XCTAssertEqual(systems[0], systems[1])
        func draftComesFirst(_ prompt: String) throws -> Bool {
            try XCTUnwrap(prompt.range(of: loanDraft)).lowerBound < XCTUnwrap(prompt.range(of: loanSituation)).lowerBound
        }
        XCTAssertFalse(try draftComesFirst(users[0]))
        XCTAssertTrue(try draftComesFirst(users[1]))
    }

    /// Swapped, useless or failed redraws are all used up before the third text is taken.
    func testRewrite_swappedLoan_secondRedrawCanSaveIt() async throws {
        for useless in [FakeFMBackend.Step.text(swappedLoan), .text(" "), .text("無法處理該請求。"), .languageModelLikeError] {
            let rewrite = try await rewriteLoan(FakeFMBackend(fresh: [.text(swappedLoan), useless, .text(rightLoan), .text("SAFE")]))
            XCTAssertEqual(rewrite.text, rightLoan)
        }
    }

    /// Never show a message that says the user owes the money.
    func testRewrite_loanStillSwappedAfterTwoRedraws_isCurated() async throws {
        let backend = FakeFMBackend(fresh: [.text(swappedLoan), .text(swappedLoan), .text(swappedLoan)])
        let rewrite = try await rewriteLoan(backend)
        XCTAssertEqual(rewrite.provenance, .curated)
        let users = await backend.freshPrompts
        XCTAssertEqual(users.count, 3)
        XCTAssertEqual(users[2], users[0], "the last draw goes back to the usual prompt")
    }

    /// In Reply Helper the "situation" is the other party's message: 「你欠我五千」
    /// there means the user owes, so the check would reject a right reply.
    func testRewrite_receivedMessage_skipsTheLoanCheck() async throws {
        for mode in [RoastMode.reply, .social] {
            let backend = FakeFMBackend(fresh: [.text("我欠你的五千塊這禮拜會匯給你，請你說話客氣一點。"), .text("SAFE")])
            let rewrite = try await RoastEngine(fm: backend).rewriteAsSendableDetailed(
                ventDraft: loanDraft, originalSituation: "你欠我五千塊半年了，還要不要臉？",
                style: testStyle, locale: Locale(identifier: "zh_TW"), mode: mode)
            XCTAssertEqual(rewrite.provenance, .model)
        }
    }

    /// The owner redraw must not replace a right text with a swapped loan.
    func testRewrite_ownerRedrawThatSwapsTheLoan_keepsTheFirst() async throws {
        let first = "我借給你五千塊，已經半年了，請把我的錢還給我。"
        let rewrite = try await RoastEngine(fm: FakeFMBackend(fresh: [.text(first), .text(swappedLoan), .text("SAFE")]))
            .rewriteAsSendableDetailed(
                ventDraft: "錢不用還是吧。", originalSituation: loanSituation,
                style: testStyle, locale: Locale(identifier: "zh_TW"))
        XCTAssertEqual(rewrite.text, first)
    }

    func testRewrite_cancellationPropagates() async {
        let engine = RoastEngine(fm: FakeFMBackend(fresh: [.cancellation]))
        do {
            _ = try await engine.rewriteAsSendableDetailed(
                ventDraft: "draft", originalSituation: "situation",
                style: testStyle, locale: Locale(identifier: "en_US"))
            XCTFail("CancellationError must propagate")
        } catch {
            XCTAssertTrue(error is CancellationError, "got \(error)")
        }
    }

    // MARK: - The real backend's own mapping

    func testAppleBackendMapsEveryNonCancellationErrorToGeneration() throws {
        #if canImport(FoundationModels)
        guard #available(iOS 26.0, macOS 26.0, *) else {
            throw XCTSkip("AppleFMBackend needs iOS 26")
        }
        for error: any Error in [StandInLanguageModelError(), NSError(domain: "FoundationModels.LanguageModelError", code: 2)] {
            let mapped = AppleFMBackend.backendError(for: error)
            guard case FMBackendError.generation = mapped else {
                return XCTFail("\(error) mapped to \(mapped), expected .generation")
            }
        }
        XCTAssertEqual(AppleFMBackend.failureCategory(for: StandInLanguageModelError()), .guardrail,
                       "LanguageModelError's errorDescription names the safety guardrails")
        XCTAssertTrue(AppleFMBackend.backendError(for: CancellationError()) is CancellationError)
        #else
        throw XCTSkip("no FoundationModels in this SDK")
        #endif
    }

    private var testStyle: StylePreset {
        StylePreset(
            id: "test", displayKey: "test.name", blurbKey: "test.blurb", icon: "star",
            tier: .free, temperature: 0.8, tags: [], systemPreamble: "Be witty.",
            examples: [], localesSupported: nil)
    }
}

/// Same shape as iOS/macOS 27's `LanguageModelError` (a `LocalizedError`
/// whose description is "May contain unsafe content"), without needing the
/// iOS 27 runtime: the point is that the engine has never heard of the type.
struct StandInLanguageModelError: Error, LocalizedError, CustomStringConvertible, Sendable {
    var description: String { "May contain unsafe content" }
    var errorDescription: String? { "The model's safety guardrails were triggered." }
}

/// Scripted on-device backend. Each call consumes the next step.
actor FakeFMBackend: FMBackend {
    enum Step: Sendable {
        case text(String)
        case languageModelLikeError
        case foreignNSError
        case generation
        case cancellation
    }

    nonisolated let isAvailable: Bool
    private var cachedSteps: [Step]
    private var freshSteps: [Step]
    private(set) var freshGuardrails: [FMGuardrails] = []
    private(set) var freshInstructions: [String] = []
    private(set) var freshPrompts: [String] = []

    init(available: Bool = true, cached: [Step] = [], fresh: [Step] = []) {
        self.isAvailable = available
        self.cachedSteps = cached
        self.freshSteps = fresh
    }

    func respondCached(
        instructions: String, to prompt: String,
        temperature: Double, maxTokens: Int,
        sessionKey: String, keepSession: Bool
    ) async throws -> String {
        try play(cachedSteps.isEmpty ? .text("1. scripted") : cachedSteps.removeFirst())
    }

    func respondFresh(
        instructions: String, to prompt: String,
        temperature: Double, maxTokens: Int,
        guardrails: FMGuardrails
    ) async throws -> String {
        freshGuardrails.append(guardrails)
        freshInstructions.append(instructions)
        freshPrompts.append(prompt)
        return try play(freshSteps.isEmpty ? .text("scripted") : freshSteps.removeFirst())
    }

    func reset() async {}

    private func play(_ step: Step) throws -> String {
        switch step {
        case .text(let t): return t
        case .languageModelLikeError: throw StandInLanguageModelError()
        case .foreignNSError: throw NSError(domain: "FoundationModels.LanguageModelError", code: 2)
        case .generation: throw FMBackendError.generation(.guardrail)
        case .cancellation: throw CancellationError()
        }
    }
}

/// Cloud that always fails, so a Vent falls through to the on-device path.
struct FailingCloudVentService: CloudVentService {
    func generate(_ req: CloudVentRequest, authToken: String?) async throws -> CloudVentResponse {
        throw CloudVentError.http(status: 502, body: nil)
    }
}
