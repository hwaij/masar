import Foundation

// تخزين جلسة Supabase الخاصة بتطبيق الساعة - UserDefaults.standard عادية
// (لا App Group؛ الساعة تطبيق مستقل تماماً هنا، لا تشارك تخزيناً مع
// MasarWidgetHost على الآيفون) - نفس أسماء المفاتيح المنطقية المستخدَمة في
// SharedSession.swift للتطبيق المضيف، لإبقاء النمط موحَّداً وسهل المقارنة.
enum WatchSession {
    private static let accessTokenKey = "masar_watch_access_token"
    private static let refreshTokenKey = "masar_watch_refresh_token"
    private static let userIdKey = "masar_watch_user_id"

    static var hasSession: Bool {
        UserDefaults.standard.string(forKey: accessTokenKey) != nil && userId != nil
    }

    static var accessToken: String? {
        UserDefaults.standard.string(forKey: accessTokenKey)
    }

    static var userId: String? {
        UserDefaults.standard.string(forKey: userIdKey)
    }

    static func save(accessToken: String, refreshToken: String, userId: String) {
        UserDefaults.standard.set(accessToken, forKey: accessTokenKey)
        UserDefaults.standard.set(refreshToken, forKey: refreshTokenKey)
        UserDefaults.standard.set(userId, forKey: userIdKey)
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: accessTokenKey)
        UserDefaults.standard.removeObject(forKey: refreshTokenKey)
        UserDefaults.standard.removeObject(forKey: userIdKey)
    }
}
