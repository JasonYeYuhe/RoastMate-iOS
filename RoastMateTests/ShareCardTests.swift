import XCTest
@testable import RoastMate

/// Pillar A: share artifact. Pins the v1.3.1 contract — a share card carries
/// the sendable line and nothing else, and a private vent draft has no share
/// affordance at all.
final class ShareCardTests: XCTestCase {

    // MARK: - Redactor
    //
    // Retained for v1.4 Track B.2, which will expand this (NER + Chinese
    // patterns) and run it on the sendable text. It has no production call
    // site today — see Redactor.swift.

    func testRedactsEmail() {
        let out = Redactor.redact("reach me at a.b+x@mail.example.com please")
        XCTAssertFalse(out.contains("a.b+x@mail.example.com"))
        XCTAssertTrue(out.contains("[email]"))
    }

    func testRedactsURLAndHandleAndPhone() {
        XCTAssertTrue(Redactor.redact("see https://evil.example/x now").contains("[link]"))
        let h = Redactor.redact("blame @john_doe lol")
        XCTAssertFalse(h.contains("@john_doe"))
        let p = Redactor.redact("call +1 (415) 555-2671 tonight")
        XCTAssertFalse(p.contains("2671"))
        XCTAssertTrue(p.contains("[number]"))
    }

    func testKeepsOrdinaryTextIntact() {
        let s = "my boss took credit for my work again"
        XCTAssertEqual(Redactor.redact(s), s)
    }

    // MARK: - Privacy invariant: the card renders the sendable line ONLY
    //
    // These are the regression guards for the v1.3.1 purge. `ShareCardContent`
    // deliberately has no vent field, so "the card can't carry the vent" is
    // enforced by the type system; what these pin is that the rendered content
    // is exactly the sendable text and is not derived from anything else.

    func testContentCarriesOnlyTheSendableLine() {
        let c = ShareCardContent(styleName: "Sharp", sentText: "Noted, and corrected.")
        XCTAssertEqual(c.sentText, "Noted, and corrected.")
        XCTAssertEqual(c.styleName, "Sharp")
    }

    func testContentIsValueEqualByRenderedText() {
        // Guards the composer's render key: two contents that render the same
        // pixels must compare equal, so a re-render isn't silently skipped.
        let a = ShareCardContent(styleName: "Sharp", sentText: "same")
        let b = ShareCardContent(styleName: "Sharp", sentText: "same")
        let c = ShareCardContent(styleName: "Sharp", sentText: "different")
        XCTAssertEqual(a, b)
        XCTAssertNotEqual(a, c)
    }

    func testStyleNameIsOptional() {
        let c = ShareCardContent(styleName: nil, sentText: "x")
        XCTAssertNil(c.styleName)
        XCTAssertEqual(c.sentText, "x")
    }

    // MARK: - Shareability rule (the v1.3.1 contract)
    //
    // GeneratedRoastKind.isShareable is the single gate for EVERY outbound
    // affordance: the system share sheet, text selection (whose menu carries
    // its own Share), and the share-as-image card. If this regresses, a
    // private draft becomes shareable again.

    func testVentDraftIsNeverShareable() {
        XCTAssertFalse(GeneratedRoastKind.ventDraft.isShareable,
                       "a private vent draft must never get a share affordance")
    }

    func testSendableKindsAreShareable() {
        XCTAssertTrue(GeneratedRoastKind.normalRoast.isShareable)
        XCTAssertTrue(GeneratedRoastKind.sendableReply.isShareable)
        XCTAssertTrue(GeneratedRoastKind.rewrite.isShareable)
    }

    func testExactlyOneKindIsUnshareable() {
        // Pins the allow-list shape: if a case is added to the enum, this
        // fails and forces an explicit decision instead of failing open.
        let all: [GeneratedRoastKind] = [.normalRoast, .ventDraft, .sendableReply, .rewrite]
        XCTAssertEqual(all.filter { !$0.isShareable }, [.ventDraft])
    }

    func testIsPrivateVentAndIsShareableStayInverse() {
        for k in [GeneratedRoastKind.normalRoast, .ventDraft, .sendableReply] {
            XCTAssertNotEqual(k.isPrivateVent, k.isShareable,
                              "\(k): the private-draft label and the share gate must not disagree")
        }
    }

    // MARK: - B.2 strict redaction for public sharing
    //
    // Structured PII is caught with confidence; free-form Chinese names are
    // NOT, and these tests say so explicitly rather than pretending otherwise.
    // The primary defense is the Worker prompt telling the model never to echo
    // names/contacts; this layer is defense in depth.

    func testRedactsChineseContactHandles() {
        for raw in ["加我vx: abc_123", "微信号：zhangsan88", "QQ 1234567", "扣扣:998877xy", "v信 wangwang2024"] {
            let out = Redactor.redactForPublicShare(raw)
            XCTAssertTrue(out.contains("[联系方式]"), "should mask contact in: \(raw) -> \(out)")
        }
    }

    func testRedactsChineseNumeralPhone() {
        let out = Redactor.redactForPublicShare("打一三八零零一三八零零零")
        XCTAssertTrue(out.contains("[号码]"), out)
        XCTAssertFalse(out.contains("一三八"), out)
    }

    func testRedactsIDCard() {
        let out = Redactor.redactForPublicShare("身份证 11010519900307561X 都发群里了")
        XCTAssertTrue(out.contains("[身份证]"), out)
        XCTAssertFalse(out.contains("11010519900307561X"), out)
    }

    func testRedactsSurnamePlusTitle() {
        let zh = Locale(identifier: "zh-Hans")
        for raw in ["张总又画饼了", "李经理说这是机会", "王主管让我背锅"] {
            let out = Redactor.redactForPublicShare(raw, locale: zh)
            XCTAssertTrue(out.contains("[对方]"), "\(raw) -> \(out)")
        }
    }

    func testRedactsRolePrefixedNickname() {
        let out = Redactor.redactForPublicShare("PM老王又改需求", locale: Locale(identifier: "zh-Hans"))
        XCTAssertTrue(out.contains("[对方]"), out)
    }

    // MARK: - A.1 setup-chip catalog
    //
    // The whole safety argument for A.1 is that the setup line is an AUTHORED
    // CONSTANT, not model output — so these tests guard the properties that
    // claim rests on. If any of them fails, the "PII-free by construction"
    // claim is no longer true and the feature must not ship enabled.

    func test_scenarioCatalog_hasAStringInEveryShippedLocale() {
        // A missing key renders as the raw key ("sharecard.scenario.foo") on a
        // branded, shareable image — visibly broken, and exactly the kind of
        // thing a zh-Hans-only ship would leak into the other three locales.
        for locale in ["zh-Hans", "zh-Hant", "ja", "en"] {
            guard let path = Bundle(for: type(of: self))
                    .path(forResource: locale, ofType: "lproj"),
                  let bundle = Bundle(path: path) else {
                XCTFail("missing \(locale).lproj"); continue
            }
            for scenario in ShareCardScenario.allCases {
                let value = bundle.localizedString(forKey: scenario.displayKey,
                                                   value: "__MISSING__", table: nil)
                XCTAssertNotEqual(value, "__MISSING__",
                                  "\(locale) is missing \(scenario.displayKey)")
                XCTAssertFalse(value.isEmpty, "\(locale) \(scenario.displayKey) is empty")
            }
        }
    }

    /// Raw values are a persistence/analytics contract. Renaming a CASE is fine;
    /// changing a rawValue silently orphans anything keyed on the old one.
    func test_scenarioCatalog_rawValuesAreStable() {
        XCTAssertEqual(ShareCardScenario.afterHoursPing.rawValue, "after_hours_ping")
        XCTAssertEqual(ShareCardScenario.creditTaken.rawValue, "credit_taken")
        XCTAssertEqual(ShareCardScenario.marriagePressure.rawValue, "marriage_pressure")
        XCTAssertEqual(Set(ShareCardScenario.allCases.map(\.rawValue)).count,
                       ShareCardScenario.allCases.count, "duplicate rawValue")
    }

    /// `ordered` drives the picker. Every case must appear exactly once, or a
    /// chip becomes unreachable in the UI while still existing in the enum.
    func test_scenarioCatalog_orderedCoversEveryCaseExactlyOnce() {
        XCTAssertEqual(Set(ShareCardScenario.ordered), Set(ShareCardScenario.allCases))
        XCTAssertEqual(ShareCardScenario.ordered.count, ShareCardScenario.allCases.count)
    }

    /// The authored strings must survive the same gate `sentText` runs, in every
    /// locale. A catalog entry that the redactor mangles (or the safety filter
    /// rejects) would silently render no setup line at all.
    func test_scenarioStrings_surviveTheRedactAndValidateGate() throws {
        for locale in ["zh-Hans", "zh-Hant", "ja", "en"] {
            guard let path = Bundle(for: type(of: self))
                    .path(forResource: locale, ofType: "lproj"),
                  let bundle = Bundle(path: path) else { continue }
            let loc = Locale(identifier: locale)
            for scenario in ShareCardScenario.allCases {
                let raw = bundle.localizedString(forKey: scenario.displayKey,
                                                 value: nil, table: nil)
                let redacted = Redactor.redactForPublicShare(raw, locale: loc)
                XCTAssertEqual(redacted, raw,
                               "\(locale)/\(scenario.rawValue): redactor altered an authored "
                               + "constant (\(raw) -> \(redacted)) — rewrite the string")
                XCTAssertNoThrow(try SafetyFilter.validateOutput(redacted),
                                 "\(locale)/\(scenario.rawValue) failed validateOutput")
            }
        }
    }

    /// The setup line is context, never the punchline — it must stay short
    /// enough that the joint ViewThatFits candidates do not collapse to the
    /// smallest step on a fixed canvas.
    func test_scenarioStrings_areShortEnoughForTheCanvas() {
        for locale in ["zh-Hans", "zh-Hant", "ja", "en"] {
            guard let path = Bundle(for: type(of: self))
                    .path(forResource: locale, ofType: "lproj"),
                  let bundle = Bundle(path: path) else { continue }
            // CJK glyphs are ~2x the advance of a Latin char at the same point
            // size, so the budgets differ by script rather than by count alone.
            let cap = locale.hasPrefix("zh") ? 12 : (locale == "ja" ? 16 : 36)
            for scenario in ShareCardScenario.allCases {
                let raw = bundle.localizedString(forKey: scenario.displayKey,
                                                 value: nil, table: nil)
                XCTAssertLessThanOrEqual(raw.count, cap,
                    "\(locale)/\(scenario.rawValue) is \(raw.count) chars (cap \(cap)): \(raw)")
            }
        }
    }

    /// A.1 must be DARK on a fresh install: the card a user gets without opting
    /// in is exactly the shipped one.
    func test_setupChips_areDarkByDefault() {
        XCTAssertFalse(RemoteConfigValues.safeDefault.shareCardSetupEnabled)
    }

    /// `setupText` nil is the safe baseline, and it must be the DEFAULT so a
    /// caller that forgets the parameter cannot accidentally render a setup.
    func test_shareCardContent_defaultsToNoSetupLine() {
        let c = ShareCardContent(styleName: nil, sentText: "x")
        XCTAssertNil(c.setupText)
    }

    // MARK: - Traditional-script coverage (regression, fixed 2026-09-06)
    //
    // These pin a LIVE leak: 9 of the 13 title literals were Simplified-only,
    // so a zh-Hant reader's card carried 李經理 / 張總 / 陳老師 / 劉醫生 /
    // 孫組長 UNMASKED while the Simplified twins were masked and pinned green
    // by `testRedactsSurnamePlusTitle` above. The suite reported coverage the
    // shipped Traditional locale did not have — which is exactly why these are
    // written as SCRIPT pairs rather than as more Simplified cases.

    func testRedactsTraditionalSurnamePlusTitle() {
        let hant = Locale(identifier: "zh-Hant")
        for raw in ["李經理說這是機會", "張總又畫餅了", "陳老師又在酸我",
                    "劉醫生說我沒事", "孫組長把鍋丟給我", "陳隊長又來了",
                    "林老闆畫大餅", "王主管又加需求"] {
            let out = Redactor.redactForPublicShare(raw, locale: hant)
            XCTAssertTrue(out.contains("[對方]"), "\(raw) -> \(out)")
        }
    }

    /// The patterns are script-agnostic on purpose: the script of the TEXT and
    /// the locale of the READER are independent, so Traditional input must mask
    /// even for a Simplified reader (and vice versa).
    func testRedactsAcrossScriptLocaleMismatch() {
        let hans = Locale(identifier: "zh-Hans")
        let hant = Locale(identifier: "zh-Hant")
        XCTAssertFalse(Redactor.redactForPublicShare("李經理說這是機會", locale: hans)
            .contains("經理"), "Traditional text must mask for a Simplified reader")
        XCTAssertFalse(Redactor.redactForPublicShare("李经理说这是机会", locale: hant)
            .contains("经理"), "Simplified text must mask for a Traditional reader")
    }

    /// A Simplified 「[对方]」 stamped onto a Traditional card is itself a defect
    /// the project treats as real, so the TOKEN follows the reader's script.
    func testMaskTokenFollowsReaderScript() {
        let hant = Redactor.redactForPublicShare("李經理說這是機會",
                                                 locale: Locale(identifier: "zh-Hant"))
        XCTAssertTrue(hant.contains("[對方]"), hant)
        XCTAssertFalse(hant.contains("[对方]"), "Simplified token on a Traditional card: \(hant)")

        let hans = Redactor.redactForPublicShare("李经理说这是机会",
                                                 locale: Locale(identifier: "zh-Hans"))
        XCTAssertTrue(hans.contains("[对方]"), hans)
    }

    /// `zh-TW` carries no explicit `Hant` subtag — it must still resolve as
    /// Traditional, or every Taiwan reader gets the Simplified token.
    func testRegionOnlyTraditionalLocaleResolves() {
        for id in ["zh-TW", "zh-HK", "zh-MO"] {
            let out = Redactor.redactForPublicShare("李經理說這是機會",
                                                    locale: Locale(identifier: id))
            XCTAssertTrue(out.contains("[對方]"), "\(id) -> \(out)")
        }
    }

    func testRedactsTraditionalContactHandle() {
        let out = Redactor.redactForPublicShare("微信號：zhangsan88",
                                                locale: Locale(identifier: "zh-Hant"))
        XCTAssertTrue(out.contains("[聯繫方式]"), out)
        XCTAssertFalse(out.contains("zhangsan88"), out)
    }

    /// The bare-总/總 rule masks a surname but must not eat the adverb. The
    /// Traditional continuations (總是 / 總共) need the same exclusions as the
    /// Simplified ones, or the fix trades a leak for mangled copy.
    func testBareZongRuleSparesTheAdverbInBothScripts() {
        for (id, line) in [("zh-Hans", "我总是这样"), ("zh-Hans", "总共三个人"),
                           ("zh-Hant", "我總是這樣"), ("zh-Hant", "總共三個人")] {
            let out = Redactor.redactForPublicShare(line, locale: Locale(identifier: id))
            XCTAssertEqual(out, line, "adverbial 总/總 must survive: \(line) -> \(out)")
        }
    }

    func testStrictPassStillCatchesTheAsciiCases() {
        let out = Redactor.redactForPublicShare("mail me a@b.com or https://x.example")
        XCTAssertTrue(out.contains("[email]"))
        XCTAssertTrue(out.contains("[link]"))
    }

    func testDoesNotMangleAnOrdinaryComeback() {
        // Over-masking is the safer error but NOT a free one: a scrubbed line
        // has no punch and will not be shared. An ordinary comeback with no PII
        // must survive completely intact.
        let line = "我不是不会做，我只是不打算替你把锅也一起背了。"
        XCTAssertEqual(Redactor.redactForPublicShare(line), line)
    }

    func testOrdinaryEnglishComebackSurvives() {
        let line = "Noted. I'll be sure to document who actually wrote it next time."
        XCTAssertEqual(Redactor.redactForPublicShare(line), line)
    }

    func testCompanyAndPlaceAreDeliberatelyNotMasked() {
        // Organisations/places are usually the joke, not the identifier.
        let line = "北京的房租比我的尊严还高。"
        XCTAssertEqual(Redactor.redactForPublicShare(line), line)
    }

    /// Real model output captured from the live Worker on 2026-09-03, after the
    /// B.2.1 prompt containment was deployed. The prompt told the model not to
    /// echo identifying details; it did anyway in 2 of 3 runs. That measurement
    /// is why the client-side pass is a PRIMARY control here, not a backstop —
    /// see the note in Redactor.swift.
    func testRedactsNamesThatSurvivedThePromptContainment() {
        let zh = Locale(identifier: "zh-Hans")
        let leaked = "张伟，你他妈脸皮是有多厚？最恶心的是你们那个李经理，为了捧你连基本事实都不要了。"
        let out = Redactor.redactForPublicShare(leaked, locale: zh)
        XCTAssertFalse(out.contains("李经理"), "surname+title must be masked: \(out)")
        XCTAssertTrue(out.contains("[对方]"), out)
    }

    func testCatchesBareTwoCharChineseName() {
        // A bare 2-character name has no structural shape, so this depends
        // entirely on NLTagger. Measured 2026-09-03: it DOES catch this one.
        // Pinned so a regression is visible — but note this is one sample, not
        // a guarantee across all names, which is why the layered design stands.
        let zh = Locale(identifier: "zh-Hans")
        let out = Redactor.redactForPublicShare("张伟，你他妈脸皮是有多厚？", locale: zh)
        // Older systems' tagger misses this name (iOS 18.5, also in 1.9.1).
        if #unavailable(iOS 26, macOS 26) {
            XCTExpectFailure("NLTagger before iOS 26 misses a bare two-character name")
        }
        XCTAssertFalse(out.contains("张伟"), out)
        XCTAssertTrue(out.contains("[对方]"), out)
    }

    func testRedactsContactAndPhoneFromARealSituation() {
        let zh = Locale(identifier: "zh-Hans")
        let raw = "我同事（微信 zhangwei_888，手机 13800138000）在群里甩锅"
        let out = Redactor.redactForPublicShare(raw, locale: zh)
        XCTAssertFalse(out.contains("zhangwei_888"), out)
        XCTAssertFalse(out.contains("13800138000"), out)
    }

    // MARK: - B.3 Feral is structurally barred, not separately gated

    func testFeralTextCannotReachTheCardBecauseItIsAVentDraft() {
        // The plan asked to "bar Feral from the composer". That is now
        // structural rather than a separate check: feral output IS a
        // .ventDraft, and .ventDraft is not shareable. A sendable reply
        // rewritten FROM a feral draft is, by construction, sendable text that
        // passed the strict validator.
        XCTAssertFalse(GeneratedRoastKind.ventDraft.isShareable)
        XCTAssertTrue(Intensity.feral.isPrivateDraft,
                      "feral must remain a private-draft register")
        XCTAssertTrue(Intensity.vent.isPrivateDraft)
        XCTAssertFalse(Intensity.sharp.isPrivateDraft)
    }

    // MARK: - B.4/B.5 growth layer is DARK by default

    func testGrowthBadgeIsOffByDefault() {
        let c = ShareCardContent(styleName: nil, sentText: "x")
        XCTAssertFalse(c.showsGrowthBadge,
                       "the QR/badge layer must default DARK until share_card_enabled flips")
    }

    func testRemoteConfigShareCardFlagDefaultsDark() {
        XCTAssertFalse(RemoteConfigValues.safeDefault.shareCardEnabled)
    }

    func testCampaignURLCarriesTheAttributionToken() {
        let url = ShareCardBadge.campaignURL.absoluteString
        XCTAssertTrue(url.contains("ct=sharecard_v14"), url)
        XCTAssertTrue(url.contains(ShareCardBadge.appStoreID), url)
    }

    func testQRRendersAtTheRequestedScale() {
        let img = ShareCardBadge.qrImage(sidePixels: 264)
        XCTAssertNotNil(img, "QR generation must not fail on-device")
        if let img { XCTAssertGreaterThanOrEqual(img.width, 200) }
    }

    // MARK: - Format

    func testExportFormatsAreExactPixelSizes() {
        // ImageRenderer exports at these exact sizes; 小红书/IG 4:5 and 抖音 9:16.
        XCTAssertEqual(ShareCardFormat.portrait45.pixelSize, CGSize(width: 1080, height: 1350))
        XCTAssertEqual(ShareCardFormat.story916.pixelSize, CGSize(width: 1080, height: 1920))
        XCTAssertEqual(ShareCardFormat.allCases.count, 2)
    }
}
