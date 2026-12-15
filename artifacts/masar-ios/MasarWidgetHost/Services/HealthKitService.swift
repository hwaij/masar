import Foundation
import HealthKit

// قراءة فقط (لا كتابة) لسعرات الحركة المحروقة اليوم من تطبيق الصحة
// (Apple Health)، سواء جاءت من Apple Watch أو أي مصدر آخر مسجَّل بالصحة
// (مثل تطبيقات رياضة أخرى). تُستخدم لإضافتها لرصيد السعرات المتبقي في
// NutritionSummaryView - "حرقت رياضة = تقدر تاكل أكثر اليوم"، نفس منطق
// معظم تطبيقات التغذية المعروفة.
//
// ملاحظة مهمة وصادقة: محاكي Xcode لا يملك بيانات صحة حقيقية من ساعة أبل -
// هذا يعمل فقط على جهاز حقيقي مع صحة/ساعة فعليتين. لا طريقة لاختبار هذا
// فعلياً في بيئة التطوير الحالية (بلا Mac/جهاز) - يحتاج تجربة المستخدم
// نفسه على جهازه بعد التثبيت عبر Sideloadly.
enum HealthKitService {
    static var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    private static let store = HKHealthStore()

    enum HealthKitError: Error {
        case unavailable
    }

    static func requestAuthorization() async throws {
        guard isAvailable else { throw HealthKitError.unavailable }
        guard let activeEnergy = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) else { return }
        try await store.requestAuthorization(toShare: [], read: [activeEnergy])
    }

    /// مجموع سعرات الحركة المحروقة منذ بداية اليوم الحالي (منتصف الليل بتوقيت الجهاز) حتى الآن.
    static func fetchTodayActiveEnergyBurned() async throws -> Double {
        guard isAvailable else { throw HealthKitError.unavailable }
        guard let activeEnergy = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) else { return 0 }

        let startOfDay = Calendar.current.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date(), options: .strictStartDate)

        return try await withCheckedThrowingContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: activeEnergy,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, result, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                let kcal = result?.sumQuantity()?.doubleValue(for: .kilocalorie()) ?? 0
                continuation.resume(returning: kcal)
            }
            store.execute(query)
        }
    }
}
