import Foundation
import StoreKit

// يدير اشتراكات مسارك عبر StoreKit 2 (الإطار الرسمي الوحيد المسموح به من
// أبل لمبيعات اشتراكات داخل تطبيق iOS - Stripe أو أي بوابة دفع خارجية
// ممنوعة هنا بسياسة أبل، بصرف النظر عمّا يُستخدَم بتطبيق الويب). معرّفات
// المنتجات هنا يجب أن تطابق حرفياً ما في Masar.storekit (للاختبار المحلي
// بالمحاكي، بلا حاجة لحساب Apple Developer مدفوع) ولاحقاً App Store Connect
// (للبيع الحقيقي - يحتاج حساب مطوّر وقتها فقط).
//
// isActiveSubscriber هنا تطابق قصداً نفس الاسم والمنطق في
// src/lib/subscription.js (تطبيق الويب) - "آخر إيصال معاملة غير منتهية
// الصلاحية" هو المصدر الوحيد للحقيقة هنا (لا تاريخ محلي كما بالويب)، لأن
// StoreKit 2 يتحقق من صحة الإيصال تلقائياً ولا داعي لإعادة تطبيق منطق
// انتهاء الصلاحية يدوياً.
enum MasarProductID: String, CaseIterable {
    case weekly = "com.masar.app.subscription.weekly"
    case monthly = "com.masar.app.subscription.monthly"
    case yearly = "com.masar.app.subscription.yearly"
}

@MainActor
final class SubscriptionManager: ObservableObject {
    static let shared = SubscriptionManager()

    @Published private(set) var products: [Product] = []
    @Published private(set) var isActiveSubscriber: Bool = false
    @Published private(set) var activeProductID: String?

    private var updatesTask: Task<Void, Never>?

    private init() {
        updatesTask = listenForTransactionUpdates()
        Task {
            await loadProducts()
            await refreshSubscriptionStatus()
        }
    }

    deinit {
        updatesTask?.cancel()
    }

    func loadProducts() async {
        do {
            products = try await Product.products(for: MasarProductID.allCases.map(\.rawValue))
                .sorted { $0.price < $1.price }
        } catch {
            print("[SubscriptionManager] failed to load products: \(error)")
        }
    }

    func purchase(_ product: Product) async throws {
        let result = try await product.purchase()
        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            await transaction.finish()
            await refreshSubscriptionStatus()
        case .userCancelled, .pending:
            break
        @unknown default:
            break
        }
    }

    func restorePurchases() async {
        try? await AppStore.sync()
        await refreshSubscriptionStatus()
    }

    /// يفحص أحدث معاملة فعّالة لكل منتج اشتراك معروف - صحيح لأي من
    /// الاشتراكات الثلاثة (أسبوعي/شهري/سنوي) طالما إحداها فعّالة الآن.
    func refreshSubscriptionStatus() async {
        var foundActive = false
        var foundProductID: String?
        for await result in Transaction.currentEntitlements {
            guard let transaction = try? checkVerified(result) else { continue }
            if MasarProductID.allCases.map(\.rawValue).contains(transaction.productID) {
                foundActive = true
                foundProductID = transaction.productID
                break
            }
        }
        isActiveSubscriber = foundActive
        activeProductID = foundProductID
    }

    private func listenForTransactionUpdates() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                guard let transaction = try? await self?.checkVerified(result) else { continue }
                await transaction.finish()
                await self?.refreshSubscriptionStatus()
            }
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw SubscriptionError.failedVerification
        case .verified(let safe):
            return safe
        }
    }
}

enum SubscriptionError: Error {
    case failedVerification
}
