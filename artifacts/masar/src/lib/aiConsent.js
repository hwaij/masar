// موافقة المستخدم قبل إرسال أي من بياناته لخدمة ذكاء اصطناعي خارجية (شرط
// أبل 5.1.2(i)). تُفحص في مكان واحد (callGemini في gemini.js) فلا تفلت منها
// أي ميزة. الموافقة محفوظة لكل حساب على هذا الجهاز، والرفض لا يُحفظ: تُسأل
// مرة أخرى عند الاستخدام التالي.

const consentKey = (userId) => `masar_ai_consent::${userId}`;
let showDialog = null;
let pending = null;

export function hasAiConsent(userId) {
  try { return localStorage.getItem(consentKey(userId)) === "1"; } catch { return false; }
}

export function setAiConsent(userId, granted) {
  try {
    if (granted) localStorage.setItem(consentKey(userId), "1");
    else localStorage.removeItem(consentKey(userId));
  } catch {}
}

// تسجّلها AiConsentDialog عند تركيبها. show(resolve) تعرض السؤال ثم تنادي
// resolve(true/false) بجواب المستخدم.
export function registerAiConsentDialog(show) {
  showDialog = show;
  return () => { if (showDialog === show) showDialog = null; };
}

export async function requestAiConsent(userId) {
  if (hasAiConsent(userId)) return true;
  if (!showDialog) return false;
  pending = pending || new Promise(showDialog).finally(() => { pending = null; });
  const granted = await pending;
  if (granted) setAiConsent(userId, true);
  return granted;
}
