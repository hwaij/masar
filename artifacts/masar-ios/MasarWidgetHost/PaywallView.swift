import SwiftUI
import StoreKit

// شاشة اشتراك بسيطة تعرض الخطط الثلاث (أسبوعي/شهري/سنوي) من
// SubscriptionManager وتُفعّل الشراء الحقيقي عبر StoreKit 2. تعمل بالمحاكي
// فوراً مع Masar.storekit (Xcode → Edit Scheme → Options → StoreKit
// Configuration → اختَر Masar.storekit) بلا أي حساب Apple Developer مدفوع؛
// للبيع الحقيقي على App Store لاحقاً، تُنشأ نفس معرّفات المنتجات
// (com.masar.app.subscription.*) في App Store Connect - لا تغيير بالكود هنا.
struct PaywallView: View {
    @StateObject private var manager = SubscriptionManager.shared
    @Environment(\.dismiss) private var dismiss
    @State private var purchaseError: String?
    @State private var purchasing = false

    var body: some View {
        VStack(spacing: 20) {
            if manager.isActiveSubscriber {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(.green)
                Text("أنت مشترك الآن")
                    .font(.title3).bold()
                if let id = manager.activeProductID {
                    Text(id)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Button("إغلاق") { dismiss() }
                    .buttonStyle(.borderedProminent)
            } else {
                Text("اشترك في مسارك")
                    .font(.title2).bold()
                Text("افتح كل ميزات مسارك - اختر المدة المناسبة لك.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                if manager.products.isEmpty {
                    ProgressView()
                } else {
                    ForEach(manager.products, id: \.id) { product in
                        Button {
                            Task { await purchase(product) }
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(product.displayName).bold()
                                    Text(product.description)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(product.displayPrice).bold()
                            }
                            .padding()
                            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
                        }
                        .disabled(purchasing)
                    }
                }

                if let purchaseError {
                    Text(purchaseError)
                        .font(.caption)
                        .foregroundStyle(.red)
                }

                Button("استعادة المشتريات") {
                    Task { await manager.restorePurchases() }
                }
                .font(.footnote)
            }
        }
        .padding()
        .environment(\.layoutDirection, .rightToLeft)
        .task { await manager.loadProducts() }
    }

    private func purchase(_ product: Product) async {
        purchasing = true
        purchaseError = nil
        do {
            try await manager.purchase(product)
        } catch {
            purchaseError = "تعذّر إتمام الشراء: \(error.localizedDescription)"
        }
        purchasing = false
    }
}
