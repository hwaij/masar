import SwiftUI

// دخول بريد/كلمة مرور Supabase مكيَّف لشاشة الساعة الصغيرة - نفس منطق
// LoginView.swift بالضبط (SupabaseClient.signIn نفسه، لا مسار موازٍ)، بدون
// استيراد WidgetKit (غير مطلوب هنا - لا widget على الساعة في هذه المرحلة)
// وبدون .keyboardType(.emailAddress) (لا دعم له على watchOS - لوحة
// الإدخال/الإملاء الافتراضية تكفي). جلسة منفصلة عن جلسة الآيفون عمداً (لا
// App Group مشترك بين iOS وwatchOS بهذا الشكل) - كل جهاز يسجّل دخوله
// بنفسه، تماماً كأي تطبيق مستقل آخر على الساعة.
struct WatchLoginView: View {
    var onLoggedIn: () -> Void

    @State private var email = ""
    @State private var password = ""
    @State private var loading = false
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Text("مسارك")
                    .font(.headline)

                TextField("البريد الإلكتروني", text: $email)
                    .textContentType(.username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                SecureField("كلمة المرور", text: $password)
                    .textContentType(.password)

                if let errorMessage {
                    Text(errorMessage)
                        .font(.caption2)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                }

                Button {
                    Task { await signIn() }
                } label: {
                    if loading {
                        ProgressView()
                    } else {
                        Text("دخول").bold()
                    }
                }
                .disabled(loading || email.isEmpty || password.isEmpty)
            }
            .padding()
        }
        .environment(\.layoutDirection, .rightToLeft)
        .task {
            // دخول تلقائي بالـCI فقط (راجع LoginView.swift لنفس المبدأ
            // بالضبط) - متغيّرات اسمها مختلفة عمداً حتى لا تتعارض مع تشغيلة
            // CI الخاصة بـMasarWidgetHost لو شُغِّلتا معاً مستقبلاً.
            let env = ProcessInfo.processInfo.environment
            if let ciEmail = env["MASAR_WATCH_CI_EMAIL"], let ciPassword = env["MASAR_WATCH_CI_PASSWORD"], !loading {
                email = ciEmail
                password = ciPassword
                await signIn()
            }
        }
    }

    private func signIn() async {
        loading = true
        errorMessage = nil
        do {
            let session = try await SupabaseClient.signIn(email: email, password: password)
            WatchSession.save(accessToken: session.accessToken, refreshToken: session.refreshToken, userId: session.userId)
            onLoggedIn()
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }
}
