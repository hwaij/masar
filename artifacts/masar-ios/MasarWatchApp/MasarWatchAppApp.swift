import SwiftUI

// تطبيق ساعة أبل المستقل لمسارك - يسجّل دخول بنفس حساب Supabase (مباشرة من
// الساعة، لا عبر مزامنة WatchConnectivity مع الآيفون - أبسط وأقل عرضة للخطأ
// لأول نسخة، ويعمل حتى لو الساعة بعيدة عن الآيفون طالما متصلة بالواي فاي أو
// الخلوي الخاص بها). يعيد استخدام نفس خدمات Foundation البحتة
// (SharedSession/SupabaseClient/NutritionSummary) من MasarWidgetHost حرفياً
// - لا نسخة موازية لمنطق الشبكة أو الحساب.
@main
struct MasarWatchAppApp: App {
    var body: some Scene {
        WindowGroup {
            WatchContentView()
        }
    }
}
