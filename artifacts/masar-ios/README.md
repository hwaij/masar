# Masar Nutrition Widget (iOS)

Widget حقيقي (WidgetKit) لشاشة iPhone الرئيسية يعرض ملخّص تغذية اليوم من
حسابك الحقيقي في Supabase — سعرات/بروتين/كارب/دهون مقابل هدفك، وكوب الماء.
لا علاقة له بتطبيق الويب (PWA) تقنياً — WidgetKit لا يمكن تشغيله إلا داخل
تطبيق iOS أصلي مبني بـXcode، هذا قيد من Apple لا حل بديل له (راجع النقاش
في المحادثة الأصلية لو احتجت التفاصيل).

## بلا Mac؟ — التحقق عبر GitHub Actions

إن كنت تعمل من بيئة بلا macOS (مثل هذا المستودع نفسه)، **لا تحتاج Xcode
محلياً للتحقق أن الكود يعمل**: `.github/workflows/ios-widget-ci.yml` يبني
المشروع فعلياً على macOS runner مجاني من GitHub، يُشغّله في محاكي iOS
حقيقي، يسجّل دخول تلقائياً بحساب اختباري، ويلتقط لقطة شاشة حقيقية لنفس
الواجهة (`NutritionSummaryView`) المستخدَمة في الـWidget الفعلي حرفياً —
تجدها كـ`build artifact` قابل للتنزيل بعد نجاح التشغيلة في تبويب Actions.

**قبل أول تشغيلة**: أضف 4 قيم في إعدادات المستودع (Settings → Secrets and
variables → Actions → New repository secret):
- `SUPABASE_URL`, `SUPABASE_ANON_KEY` — نفس القيمتين المستخدَمتين فعلاً في
  Netlify (`VITE_SUPABASE_URL`/`VITE_SUPABASE_ANON_KEY`)، أو من Supabase
  Dashboard → Settings → API.
- `TEST_ACCOUNT_EMAIL`, `TEST_ACCOUNT_PASSWORD` — حساب مسار حقيقي (يفضَّل
  حساب اختباري منفصل) لديه بيانات تغذية اليوم مسجَّلة فعلاً، حتى تظهر أرقام
  حقيقية في اللقطة لا أصفاراً.

هذا يثبت أن الكود **يُصرَّف وينفّذ ويجلب بيانات حقيقية بشكل صحيح** — لا أنه
"widget مُثبَّت على شاشة هاتف حقيقية"؛ تلك الخطوة الأخيرة تحتاج جهاز Mac
فعلي (ولو مؤقتاً/مستأجراً) لا بديل تقني عنه.

## عند توفّر Mac

1. ثبّت [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).
2. انسخ `MasarWidgetHost/Secrets.swift.example` إلى
   `MasarWidgetHost/Secrets.swift` واملأ قيمتَي Supabase الحقيقيتين.
3. من هذا المجلد: `xcodegen generate` — يُنشئ `MasarWidgetHost.xcodeproj`.
4. افتحه بـXcode، اختر جهازك الحقيقي أو محاكياً، Run.
5. سجّل الدخول بحساب مسار الحقيقي، ثم من شاشة الهاتف الرئيسية: اضغط مطولاً
   → زر `+` أعلى اليسار → ابحث عن "Masar" → أضف الـwidget.
6. غيّر `com.masar.app` في `project.yml` (`bundleIdPrefix`) و`group.com.masar.app.shared`
   (App Group في كلا الهدفين + `SharedSession.appGroupID`) لمعرّفات فريدة
   خاصة بحساب Apple Developer الخاص بك لو أردت تثبيتاً دائماً/توزيعاً حقيقياً
   (المعرّفات الحالية صالحة للتشغيل على المحاكي فقط، تحتاج بصمة فريدة
   لأي توزيع حقيقي عبر App Store/TestFlight).

## البنية

- `MasarWidgetHost/` — تطبيق مضيف صغير: شاشة دخول (بريد/كلمة مرور Supabase،
  نفس مسار `signInWithEmail` في تطبيق الويب)، وشاشة معاينة تعرض نفس واجهة
  الـWidget بالضبط.
- `MasarNutritionWidget/` — الـWidget Extension الحقيقي (WidgetKit).
- `MasarWidgetHost/Services/` — منطق مشترك بلا أي مكتبة خارجية (REST عبر
  `URLSession` فقط): `SupabaseClient.swift` (مصادقة + قراءة)،
  `NutritionSummary.swift` (منفذ Swift لـ`getDailyNutritionSummary()` من
  `artifacts/masar/src/lib/nutrition-plan.js` — **حافظ على تطابقهما يدوياً
  عند أي تعديل مستقبلي على أي منهما**)، `SharedSession.swift` (مشاركة
  الجلسة بين التطبيق والـWidget عبر App Group).

## تثبيت فعلي على آيفونك (بلا حساب مطوّر مدفوع) - عبر Sideloadly

بما إنه لا يوجد حساب Apple Developer مدفوع، App Store وTestFlight غير
متاحين. البديل المجاني: ملف `.ipa` غير موقَّع يُبنى تلقائياً من مهمة
`build-ipa-for-sideload` بسير عمل CI (`ios-widget-ci.yml`)، تحمّله من
تبويب Actions لآخر تشغيل ناجح، وتثبّته بنفسك عبر:

1. ثبّت برنامج **Sideloadly** (مجاني) على كمبيوترك (ويندوز أو ماك):
   https://sideloadly.io
2. وصّل آيفونك بالكمبيوتر بسلك.
3. افتح Sideloadly، اسحب ملف `MasarWidgetHost.ipa` عليه، أدخل Apple ID
   عادي (مجاني - ليس حساب مطوّر)، واضغط Start.
4. على الآيفون: الإعدادات > عام > VPN وإدارة الجهاز > ثق بحساب Apple ID
   هذا، ثم افتح التطبيق.
5. **قيد أبل على الحسابات المجانية**: التطبيق يتوقف عن العمل بعد 7 أيام
   ويحتاج إعادة تثبيت بنفس الطريقة (تجديد تلقائي إن أبقيت Sideloadly
   شغّالاً وجهازك متصلاً بالإنترنت، أو يدوي كل أسبوع). هذا قيد من أبل نفسها
   ولا يوجد حل تقني له بدون حساب مطوّر مدفوع ($99/سنة).

## الاشتراكات (StoreKit 2) — مُضافة، تحتاج اختباراً على Mac

أُضيف نظام اشتراكات حقيقي (أسبوعي/شهري/سنوي) بـStoreKit 2 — الإطار
الرسمي الوحيد المسموح به من أبل لبيع اشتراكات داخل تطبيق iOS (بوابات دفع
خارجية كـStripe ممنوعة هنا بسياسة أبل، بصرف النظر عن استخدامها بتطبيق
الويب):
- `MasarWidgetHost/Masar.storekit` — تعريف المنتجات الثلاثة محلياً
  للاختبار بالمحاكي **بلا أي حساب Apple Developer مدفوع** (الاختبار
  بالمحاكي مجاني دائماً؛ الحساب المدفوع (99$/سنة) لازم فقط عند النشر
  الحقيقي على App Store).
- `MasarWidgetHost/Services/SubscriptionManager.swift` — يدير التحقق من
  الشراء/الاستعادة/حالة الاشتراك الحالية (نفس مبدأ `isActiveSubscriber`
  بتطبيق الويب، لكن عبر التحقق من إيصال StoreKit الموثَّق تلقائياً، لا
  تاريخ محلي).
- `MasarWidgetHost/PaywallView.swift` — شاشة اشتراك فعلية (3 أزرار
  أسعار)، تُفتَح بزر "الاشتراك" من شاشة المعاينة.

**للاختبار على Mac عند توفّره**: Xcode → Edit Scheme → Run → Options →
StoreKit Configuration → اختر `Masar.storekit` → Run. تقدر تشتري
وتسترجع وتلغي كل الخطط الثلاث بالمحاكي مجاناً بلا أي مبلغ حقيقي.
**للبيع الحقيقي لاحقاً**: تُنشأ نفس معرّفات المنتجات
(`com.masar.app.subscription.weekly/monthly/yearly`) في App Store
Connect بعد فتح حساب مطوّر — لا تغيير بالكود هنا.

## Apple Watch (`MasarWatchApp/`) — مُضافة، إثبات تصريف فقط حتى الآن

تطبيق ساعة أبل **مستقل تماماً** (لا WatchConnectivity مع الآيفون بهذه
المرحلة - أبسط وأقل عرضة للخطأ أولاً): يسجّل دخول بحسابه الخاص مباشرة عبر
`SupabaseClient.signIn` نفسه، ويعرض نفس `NutritionSummaryView` المشتركة
حرفياً مع الـWidget وتطبيق الآيفون - لا نسخة موازية من منطق الشبكة أو
العرض.

- `MasarWatchApp/MasarWatchAppApp.swift`, `WatchContentView.swift`,
  `WatchLoginView.swift`, `WatchSession.swift` - الكود الخاص بالساعة فقط.
- يُعاد استخدام `SupabaseClient.swift`, `NutritionSummary.swift`,
  `NutritionSummaryView.swift` من المضيف/الـWidget (نفس الملفات بالحرف،
  مُضافة لمصادر هدف الساعة في `project.yml`).

**الحالة الحالية**: مُتحقَّق منها فقط أنها **تُصرَّف بلا أخطاء** على
macOS runner حقيقي (`build-watch-app` بسير عمل CI) - لم تُختبَر بعد
بتثبيت/تشغيل فعلي على محاكي ساعة (يحتاج إقران محاكي ساعة بمحاكي آيفون،
أعقد من إثبات الـWidget، أُجِّل عمداً كخطوة تالية منفصلة بعد التأكد من
نجاح التصريف أولاً - نفس منهجية هذا المشروع بالضبط: خطوة مُتحقَّق منها
فعلياً، ثم التالية).

**عند توفّر Mac**: نفس خطوات القسم أعلاه، لكن اختر Scheme
`MasarWatchApp` بدل `MasarWidgetHost`، وشغّله على محاكي ساعة (Xcode يطلب
إقرانه بمحاكي آيفون تلقائياً عند أول تشغيل).

## المرحلة التالية (لاحقاً، غير مُنفَّذة بعد)

Live Activity لجلسة التمرين (ActivityKit) — تُبنى بنفس النمط بعد التأكد من
نجاح هذه المرحلة.
