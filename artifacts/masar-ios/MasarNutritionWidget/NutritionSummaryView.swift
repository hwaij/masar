import SwiftUI

// الواجهة المشتركة الحقيقية بين الـWidget (MasarNutritionWidget.swift) وشاشة
// التصحيح في التطبيق المضيف (DebugPreviewView.swift) - نفس كائن الواجهة
// بالحرف، لا نسخة موازية. هذا ما يجعل لقطة شاشة CI دليلاً حقيقياً على شكل
// الـWidget الفعلي، لا تخميناً.
struct NutritionSummaryView: View {
    let summary: NutritionSummary.Summary
    let waterCups: Int
    let waterGoal: Int?
    let lastUpdated: Date
    var caloriesBurned: Double = 0

    private static let numberFormatter: NumberFormatter = {
        let f = NumberFormatter()
        f.maximumFractionDigits = 0
        return f
    }()

    private func fmt(_ value: Double?) -> String {
        guard let value else { return "—" }
        return Self.numberFormatter.string(from: NSNumber(value: value)) ?? "0"
    }

    var body: some View {
        VStack(alignment: .trailing, spacing: 10) {
            HStack {
                Spacer()
                Text("🥗 مسار — التغذية")
                    .font(.headline)
            }

            if summary.source == .none {
                Text("أكمل بياناتك في «أنت» لعرض هدفك اليومي")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                HStack {
                    Spacer()
                    (Text(fmt(summary.caloriesConsumed)).bold().font(.title2)
                        + Text(" / \(fmt(summary.calorieGoal)) سعرة").font(.subheadline))
                }
                if let remaining = summary.caloriesRemaining {
                    // إضافة سعرات الحركة المحروقة (HealthKit) لرصيد السعرات المتبقي -
                    // "حرقت رياضة = تقدر تاكل أكثر اليوم".
                    let adjustedRemaining = remaining + caloriesBurned
                    HStack {
                        Spacer()
                        Text(adjustedRemaining >= 0 ? "تبقّى لك \(fmt(adjustedRemaining)) سعرة اليوم" : "تجاوزت الهدف بـ\(fmt(-adjustedRemaining)) سعرة")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if caloriesBurned > 0 {
                        HStack {
                            Spacer()
                            Text("🔥 حرقت \(fmt(caloriesBurned)) سعرة بالرياضة اليوم (أُضيفت لرصيدك)")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                HStack(spacing: 14) {
                    macroChip(label: "بروتين متبقي", remaining: summary.proteinRemaining)
                    macroChip(label: "كارب متبقي", remaining: summary.carbsRemaining)
                    macroChip(label: "دهون متبقية", remaining: summary.fatRemaining)
                }
            }

            Divider()

            HStack {
                Spacer()
                Text("💧 \(waterCups)\(waterGoal.map { " / \($0)" } ?? "") كوب")
                    .font(.subheadline)
            }

            HStack {
                Spacer()
                Text("آخر تحديث: \(lastUpdated.formatted(date: .omitted, time: .shortened))")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding()
        .environment(\.layoutDirection, .rightToLeft)
    }

    @ViewBuilder
    private func macroChip(label: String, remaining: Double?) -> some View {
        VStack {
            Text(remaining != nil ? "\(fmt(remaining))غ" : "—")
                .font(.caption)
                .bold()
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    NutritionSummaryView(
        summary: NutritionSummary.summarize(
            totals: NutritionSummary.Totals(calories: 1523.7, protein: 88.2, carbs: 150.4, fat: 45.9),
            healthProfile: NutritionSummary.HealthProfile(tee: 2210, weightKg: 78),
            nutritionPlan: nil
        ),
        waterCups: 4,
        waterGoal: 10,
        lastUpdated: Date()
    )
}
