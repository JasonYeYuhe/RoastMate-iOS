import SwiftUI
import SwiftData
import StoreKit

/// v1.2 hybrid monetization paywall. **Pro is PRIMARY** — it is the
/// only thing that unlocks the marquee modes (Feral / Savage; Vent became
/// free in v1.6) +
/// unlimited + every style, so it is the hero and shown first. Credit
/// packs are honest pay-as-you-go *overflow* (no subscription, quantity
/// only) shown second. This corrects the v1.1 "consumables-primary"
/// framing, which foregrounded packs while the things users actually
/// want stayed Pro-gated (the "monetization theater" both the Gemini
/// 3.1 Pro and Codex reviews flagged). No pricing / SKU / entitlement
/// change — packs still never unlock a Pro capability.
///
/// This screen is intent-triggered (it fires at the peak moment the
/// user reaches for a generation with an empty wallet, or taps a
/// Pro-only capability) — never gated onto onboarding.
struct PaywallView: View {
    @Binding var isPresented: Bool
    @Environment(\.modelContext) private var context
    @Query private var settingsQuery: [UserSettings]
    @State private var store = StoreService.shared
    /// What to tell the buyer after a purchase or restore attempt: a failure
    /// other than backing out, Ask to Buy waiting for approval, an unverified
    /// transaction, a failed restore, or nothing to restore. Mapping lives in
    /// `PurchaseNotice` (Shared, unit-tested).
    @State private var notice: PurchaseNotice?
    /// Set when Pro turns on while this sheet is up (purchase, restore, or an
    /// Ask-to-Buy approval arriving through `Transaction.updates`).
    @State private var showProConfirmation = false
    /// A6: intro-offer eligibility per plan, resolved before the trial line
    /// renders. Missing = unknown = no trial line.
    @State private var trialEligible: [String: Bool] = [:]
    /// Confirms purchases in this sheet's scene (see `StoreService.Purchaser`).
    @Environment(\.purchase) private var purchaseAction

    private var settings: UserSettings {
        settingsQuery.first ?? HistoryService.userSettings(context: context)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                if settings.availableCreditsNow() == 0 {
                    outOfCreditsBanner
                }
                proSection
                Divider()
                creditPacksSection

                Button {
                    Task { @MainActor in
                        notice = PurchaseNotice.forRestore(await store.restorePurchases())
                    }
                } label: {
                    HStack(spacing: 8) {
                        Text("paywall.restore")
                        if store.activity == .restoring { ProgressView().controlSize(.small) }
                    }
                }
                .font(.footnote)
                .frame(maxWidth: .infinity)
                .disabled(store.activity != nil)

                Button("paywall.continue_free") {
                    isPresented = false
                }
                .frame(maxWidth: .infinity)

                legalFooter
            }
            .padding(24)
            // Separate view from the success alert below so both can attach.
            .purchaseNoticeAlert($notice)
        }
        .frame(minWidth: 360, minHeight: 480)
        // After purchase: say what Pro gives ON THIS DEVICE, then close the
        // sheet. Every presenter passes its own `isPresented` binding, so
        // closing it here closes the paywall wherever it was opened. Before
        // 1.7.1 nothing reacted to `isPro`: the buy buttons and "continue
        // free" simply stayed on screen after a successful purchase.
        .onChange(of: store.isPro) { wasPro, isPro in
            if !wasPro && isPro { showProConfirmation = true }
        }
        .alert("paywall.success.title", isPresented: $showProConfirmation) {
            Button("paywall.success.done") { isPresented = false }
        } message: {
            Text(LocalizedStringKey(PurchaseNotice.proActive(
                onDeviceModelAvailable: RoastEngine.isOnDeviceModelAvailable).messageKey ?? ""))
        }
        // α3: callers tag the impression with a source via
        // `EventLedger.shared.recordPaywallImpression(source:)` at the
        // trigger site BEFORE setting `showPaywall = true`. PaywallView
        // itself no longer bumps the impression counter — that prevents
        // double-counting and keeps the source attribution accurate.
        .task {
            installSettlerIfNeeded()
            await store.loadProducts()
            await store.settleConsumables()
        }
        // Whichever load fills the list, a late one or a retry included.
        .task(id: store.products.map(\.id)) {
            for product in store.products {
                guard let subscription = product.subscription,
                      subscription.introductoryOffer?.paymentMode == .freeTrial else { continue }
                trialEligible[product.id] = await subscription.isEligibleForIntroOffer
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Image(systemName: "flame.fill")
                .font(.largeTitle)
                .foregroundStyle(.orange)
            VStack(alignment: .leading) {
                Text("paywall.title").font(.title2.bold())
                // Device-honest header: without the on-device model, Savage,
                // the styles, 3 versions and the simulator can only show
                // curated examples, so the header leads with what does work.
                Text(RoastEngine.isOnDeviceModelAvailable
                     ? LocalizedStringKey("paywall.body")
                     : LocalizedStringKey("paywall.body.curated"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                isPresented = false
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
    }

    private var outOfCreditsBanner: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("paywall.out_of_credits.title")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.orange)
            Text("paywall.out_of_credits.body")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.orange.opacity(0.10))
        )
    }

    // MARK: - Credit packs (overflow — honest pay-as-you-go, never unlocks Pro)

    private var creditPacksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("paywall.credits.title").font(.headline)
                Text("paywall.credits.subtitle")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if settings.availableCreditsNow() > 0 {
                    Text(String(format: String(localized: "paywall.credits.balance"),
                                settings.availableCreditsNow()))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.orange)
                }
            }
            if store.creditProducts.isEmpty {
                loadingRow
            } else {
                ForEach(store.creditProducts, id: \.id) { product in
                    creditPackRow(product)
                }
            }
            Text("paywall.credits.note")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
    }

    private func creditPackRow(_ product: Product) -> some View {
        let credits = CreditCatalog.credits(forProductID: product.id) ?? 0
        let isBest = CreditCatalog.Pack(rawValue: product.id)?.isBestValue ?? false
        return Button {
            buy { try await store.purchaseCredits(product, using: { try await purchaseAction($0) }) }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(String(format: String(localized: "paywall.credits.pack"), credits))
                        .font(.headline)
                    if isBest {
                        Text("paywall.credits.bestvalue")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.orange)
                    }
                }
                Spacer()
                price(product)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.orange.opacity(isBest ? 0.14 : 0.07))
            )
        }
        .buttonStyle(.plain)
        .disabled(store.activity != nil)
    }

    // MARK: - Pro (PRIMARY — unlocks the marquee modes + unlimited + every style)

    private var proSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 8) {
                    Text("paywall.pro.title").font(.headline)
                    Text("paywall.pro.recommended")
                        .font(.caption2.weight(.bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Color.orange.opacity(0.18)))
                        .foregroundStyle(.orange)
                }
                Text("paywall.pro.subtitle")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            featureCallouts
            ForEach(store.products, id: \.id) { product in
                productRow(product)
            }
            if store.products.isEmpty {
                loadingRow
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.orange.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(Color.orange.opacity(0.25), lineWidth: 1)
        )
    }

    private var featureCallouts: some View {
        VStack(alignment: .leading, spacing: 10) {
            featureRow(
                icon: "flame.fill",
                tint: .orange,
                title: "paywall.feature.feral",
                detail: "paywall.feature.feral.detail"
            )
            // Savage is a SENDABLE mode, so it runs on the on-device model —
            // and on a device without one it can only return curated examples.
            // Selling it as a working benefit at the point of sale on such a
            // device would be the same defect v1.5.0 removed from the credit
            // path, so the row says so. (Feral is cloud-routed and works on
            // every device after consent.)
            featureRow(
                icon: "bolt.fill",
                tint: .red,
                title: "paywall.feature.savage",
                detail: RoastEngine.isOnDeviceModelAvailable
                    ? "paywall.feature.savage.detail"
                    : "paywall.feature.savage.detail.curated"
            )
            featureRow(
                icon: "infinity",
                tint: .blue,
                title: "paywall.feature.unlimited",
                detail: "paywall.feature.unlimited.detail"
            )
        }
    }

    private func featureRow(
        icon: String,
        tint: Color,
        title: LocalizedStringResource,
        detail: LocalizedStringResource
    ) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.body.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: 22, alignment: .center)
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.weight(.semibold))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }

    private func productRow(_ product: Product) -> some View {
        Button {
            buy { try await store.purchase(product, using: { try await purchaseAction($0) }) }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    if let copy = PlanCopy.keys(forProductID: product.id,
                                               onDeviceModelAvailable: RoastEngine.isOnDeviceModelAvailable) {
                        Text(LocalizedStringKey(copy.name))
                            .font(.headline)
                        Text(LocalizedStringKey(copy.detail))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        Text(product.displayName.isEmpty ? product.id : product.displayName)
                            .font(.headline)
                        Text(product.description.isEmpty ? product.id : product.description)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if let period = product.subscription?.subscriptionPeriod {
                        Text(periodLabel(period))
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                    // A6: smaller than the billed price on the right, which
                    // stays the most prominent (3.1.2(c)).
                    if let trial = trialLine(product) {
                        Text(trial)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.orange)
                            .accessibilityIdentifier("paywall.trial")
                    }
                    if let monthly = perMonthLine(product) {
                        Text(monthly)
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
                Spacer()
                price(product)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.secondary.opacity(0.08))
            )
        }
        .buttonStyle(.plain)
        .disabled(store.activity != nil)
        .accessibilityIdentifier("paywall.plan.\(product.id)")
    }

    @ViewBuilder
    private func price(_ product: Product) -> some View {
        if store.activity == .buying(product.id) {
            ProgressView().controlSize(.small)
        } else {
            Text(product.displayPrice)
                .font(.body.weight(.semibold))
                .foregroundStyle(.orange)
        }
    }

    /// Runs a purchase and reports anything except success or the buyer
    /// cancelling: errors, Ask to Buy waiting for approval, and unverified
    /// transactions (all three were silent until 1.7.1). Success needs no
    /// handling here: Pro arrives through `store.isPro` (see `.onChange`
    /// above) and credits through the settler.
    private func buy(_ purchase: @escaping @MainActor () async throws -> PurchaseOutcome) {
        Task { @MainActor in
            do {
                notice = PurchaseNotice.forPurchase(try await purchase())
            } catch {
                notice = PurchaseNotice.forPurchaseError(error)
            }
        }
    }

    /// "1 week free · then NT$690/year", only for an eligible buyer of a plan
    /// with a free-trial intro offer (`PaywallGate.showsTrialLine`).
    private func trialLine(_ product: Product) -> String? {
        guard let subscription = product.subscription,
              let offer = subscription.introductoryOffer,
              PaywallGate.showsTrialLine(offerIsFreeTrial: offer.paymentMode == .freeTrial,
                                         eligible: trialEligible[product.id]) else { return nil }
        return String(format: String(localized: "paywall.trial.line"),
                      periodLabel(offer.period), product.displayPrice)
    }

    /// "≈ NT$58 / month" under the yearly plan.
    private func perMonthLine(_ product: Product) -> String? {
        guard let period = product.subscription?.subscriptionPeriod,
              period.unit == .year, period.value == 1 else { return nil }
        let monthly = (product.price / 12).formatted(product.priceFormatStyle)
        return String(format: String(localized: "paywall.yearly.per_month"), monthly)
    }

    private func periodLabel(_ period: Product.SubscriptionPeriod) -> String {
        let count = period.value
        let key: String.LocalizationValue
        switch period.unit {
        case .day:   key = "paywall.length.day"
        case .week:  key = "paywall.length.week"
        case .month: key = "paywall.length.month"
        case .year:  key = "paywall.length.year"
        @unknown default: return ""
        }
        return String(format: String(localized: key), count)
    }

    // MARK: - Legal footer (Apple 3.1.2(c) — EULA + Privacy + auto-renew disclosure)

    private var legalFooter: some View {
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                Link(destination: URL(string: "https://jasonyeyuhe.github.io/RoastMate/terms.html")!) {
                    Text("paywall.legal.terms")
                        .underline()
                }
                Text("·").foregroundStyle(.tertiary)
                Link(destination: URL(string: "https://jasonyeyuhe.github.io/RoastMate/privacy.html")!) {
                    Text("paywall.legal.privacy")
                        .underline()
                }
            }
            .font(.footnote)
            .frame(maxWidth: .infinity)

            Text("paywall.legal.note")
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 4)
        }
        .padding(.top, 8)
    }

    /// In place of prices that aren't there: still loading, or tap to retry.
    @ViewBuilder
    private var loadingRow: some View {
        if store.productLoadEnded {
            Button {
                Task { await store.loadProducts() }
            } label: {
                Label("paywall.load_failed", systemImage: "arrow.clockwise")
                    .font(.callout)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
            }
            .accessibilityIdentifier("paywall.retry")
        } else {
            Text("paywall.loading")
                .font(.callout)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
        }
    }

    // MARK: - Wallet settlement

    /// The app installs the durable-first settler at bootstrap. As a
    /// safety net (e.g. paywall reached before bootstrap completed),
    /// install an equivalent one bound to this view's context if none
    /// exists. Idempotent: the wallet write is keyed by transaction id.
    private func installSettlerIfNeeded() {
        guard store.creditSettler == nil else { return }
        let ctx = context
        store.creditSettler = { txID, credits in
            let s = settingsQuery.first ?? HistoryService.userSettings(context: ctx)
            if s.hasGrantedCreditTx(txID) { return true }
            // β3: pass context so the grant lands as a
            // CreditLedgerEntry(.grant, txID:) — cross-device safe.
            // Gemini's W2 review caught this fallback-settler bypassing
            // the ledger via the old default-nil signature.
            s.applyCreditGrant(txID: txID, credits: credits, context: ctx)
            do {
                try ctx.save()
                return true
            } catch {
                ctx.rollback()
                return false
            }
        }
    }
}

extension View {
    /// Shows a `PurchaseNotice`; the paywall and Settings share it.
    func purchaseNoticeAlert(_ notice: Binding<PurchaseNotice?>) -> some View {
        alert(
            LocalizedStringKey(notice.wrappedValue?.titleKey ?? "paywall.error.title"),
            isPresented: Binding(
                get: { notice.wrappedValue != nil },
                set: { if !$0 { notice.wrappedValue = nil } }
            ),
            presenting: notice.wrappedValue
        ) { _ in
            Button("common.ok", role: .cancel) {}
        } message: { notice in
            if let key = notice.messageKey {
                Text(LocalizedStringKey(key))
            } else {
                Text(notice.detail ?? "")
            }
        }
    }
}
