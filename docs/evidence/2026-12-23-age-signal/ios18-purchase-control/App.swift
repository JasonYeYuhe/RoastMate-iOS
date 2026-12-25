import SwiftUI
import StoreKit

/// Nothing but one purchase, with none of RoastMate's own code.
@main struct BareApp: App { var body: some Scene { WindowGroup { Bare() } } }

struct Bare: View {
    @State private var result = "idle"
    @State private var product: Product?
    var body: some View {
        VStack(spacing: 30) {
            Text(result).accessibilityIdentifier("result")
            Button("Buy") {
                Task {
                    result = "buying"
                    do {
                        switch try await product!.purchase() {
                        case .success(let v):
                            if case .verified(let t) = v { await t.finish() }
                            result = "success"
                        case .pending: result = "pending"
                        case .userCancelled: result = "cancelled"
                        @unknown default: result = "unknown"
                        }
                    } catch { result = "error \(error)" }
                }
            }.disabled(product == nil)
        }
        .task { product = try? await Product.products(for: ["yyh.roastmate.app.pro.yearly"]).first }
    }
}
