import SwiftUI

// الشاشة الرئيسية لتطبيق الساعة - يحوّل بين الدخول وملخّص التغذية حسب وجود
// جلسة محفوظة، بنفس مبدأ ContentView في MasarWidgetHostApp.swift بالضبط.
struct WatchContentView: View {
    @State private var loggedIn = WatchSession.hasSession

    var body: some View {
        if loggedIn {
            WatchSummaryView(onSignOut: {
                WatchSession.clear()
                loggedIn = false
            })
        } else {
            WatchLoginView(onLoggedIn: { loggedIn = true })
        }
    }
}

// يجلب نفس ملخّص التغذية المعروض بالـWidget وبشاشة تصحيح الآيفون، ويعرضه
// بنفس NutritionSummaryView المشتركة حرفياً (لا نسخة موازية) - الساعة فقط
// تستدعي نفس خدمات REST مباشرة بجلستها الخاصة (WatchSession لا SharedSession).
struct WatchSummaryView: View {
    var onSignOut: () -> Void

    @State private var summary: NutritionSummary.Summary?
    @State private var waterCups = 0
    @State private var waterGoal: Int?
    @State private var loading = true
    @State private var errorMessage: String?
    @State private var lastUpdated = Date()
    @State private var caloriesBurned: Double = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                if loading {
                    ProgressView()
                } else if let errorMessage {
                    Text(errorMessage)
                        .font(.caption2)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                } else if let summary {
                    NutritionSummaryView(summary: summary, waterCups: waterCups, waterGoal: waterGoal, lastUpdated: lastUpdated, caloriesBurned: caloriesBurned)
                }

                Button("تحديث") { Task { await load() } }
                    .font(.caption)
                Button("خروج", role: .destructive) { onSignOut() }
                    .font(.caption)
            }
            .padding(.horizontal, 4)
        }
        .environment(\.layoutDirection, .rightToLeft)
        .task { await load() }
    }

    private func load() async {
        guard let userId = WatchSession.userId, let accessToken = WatchSession.accessToken else {
            errorMessage = "لا توجد جلسة محفوظة."
            loading = false
            return
        }
        loading = true
        errorMessage = nil
        do {
            async let entries = SupabaseClient.fetchTodayNutritionEntries(userId: userId, accessToken: accessToken)
            async let healthProfile = SupabaseClient.fetchHealthProfile(userId: userId, accessToken: accessToken)
            async let plan = SupabaseClient.fetchActiveNutritionPlan(userId: userId, accessToken: accessToken)
            async let water = SupabaseClient.fetchTodayWaterCups(userId: userId, accessToken: accessToken)

            let totals = NutritionSummary.sumEntries(try await entries)
            let hp = try await healthProfile
            let np = try await plan
            summary = NutritionSummary.summarize(totals: totals, healthProfile: hp, nutritionPlan: np)
            waterGoal = NutritionSummary.waterGoalCups(weightKg: hp?.weightKg)
            waterCups = try await water
            lastUpdated = Date()
        } catch {
            errorMessage = "تعذّر تحميل البيانات: \(error.localizedDescription)"
        }
        loading = false

        // نفس مبدأ DebugPreviewView: HealthKit اختياري، فشله لا يمنع عرض
        // التغذية - الساعة هي المصدر الأهم فعلياً لبيانات الحركة (نفسها
        // تجمع نشاط المستخدم مباشرة، لا حاجة لجهاز iPhone مقترن).
        if HealthKitService.isAvailable {
            do {
                try await HealthKitService.requestAuthorization()
                caloriesBurned = try await HealthKitService.fetchTodayActiveEnergyBurned()
            } catch {
                caloriesBurned = 0
            }
        }
    }
}
