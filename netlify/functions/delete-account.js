// Netlify Function: حذف الحساب نهائياً من داخل التطبيق (شرط أبل 5.1.1(v)).
//
// الهوية تُؤخذ حصراً من accessToken بعد التحقق منه لدى Supabase Auth - لا
// يُقبل أي معرّف من جسم الطلب، فلا يستطيع أحد حذف حساب غيره. الحذف نفسه
// يستخدم SUPABASE_SERVICE_ROLE_KEY لأن بعض الجداول (كالاشتراكات) بلا سياسة
// حذف للمستخدم، ولأن حذف مستخدم المصادقة لا يتم إلا بهذا المفتاح.
//
// الترتيب مقصود: حساب الدخول يُحذف آخراً، فإن فشلت أي خطوة قبله يبقى
// المستخدم قادراً على الدخول وإعادة المحاولة (كل الخطوات آمنة للتكرار).

const PHOTO_BUCKET = "product-photos";
const PHOTO_PAGE_SIZE = 100;

// حذف صفوف هذين الجدولين يُشغّل triggers تعيد كتابة group_daily_stats لنفس
// المستخدم، لذا يُحذفان قبل بقية الجداول لا بالتوازي معها.
const TABLES_WITH_STATS_TRIGGERS = ["focus_sessions", "fitness_log"];

// كل جدول يحمل بيانات مستخدم: [الجدول، العمود]. أي جدول جديد فيه عمود owner
// يجب أن يُضاف هنا. blocked_users مستثنى عمداً (قائمة حظر).
const USER_TABLES = [
  ...[
    "achieve", "adhkar_progress", "admin_message_receipts", "azkar_log", "bill_payments", "bills",
    "budget_categories", "budgets", "categories", "chat_messages", "commitments", "custom_foods",
    "entries", "fitness_profile", "gamify", "goals", "group_activity_pings", "group_daily_stats",
    "group_shared_profile", "health_log", "health_profile", "hidden_budget_categories", "istighfar",
    "mandatory_log", "mental_health_log", "notification_log", "notification_preferences",
    "nutrition_log", "points_log", "prayer_log", "profile", "push_subscriptions", "quran_progress",
    "religious_tasks", "reports", "savings_goals", "sleep_log", "steps_log", "study_groups",
    "subscriptions", "tasks", "tips_log", "user_diet_plan", "user_nutrition_plan", "vault",
    "vault_accounts", "vault_transactions", "water_log", "weight_log", "workout_log", "workout_program",
  ].map((table) => [table, "owner"]),
  ["group_members", "member_owner"],
  ["group_reactions", "from_owner"],
  ["group_reactions", "to_owner"],
];

function readSupabaseEnv() {
  const url = (process.env.SUPABASE_URL || process.env.VITE_SUPABASE_URL || "").trim();
  const anonKey = (
    process.env.SUPABASE_ANON_KEY ||
    process.env.VITE_SUPABASE_ANON_KEY ||
    process.env.VITE_SUPABASE_PUBLISHABLE_KEY ||
    ""
  ).trim();
  const serviceRoleKey = (process.env.SUPABASE_SERVICE_ROLE_KEY || "").trim();
  return { url, anonKey, serviceRoleKey };
}

function json(statusCode, body) {
  return { statusCode, headers: { "Content-Type": "application/json" }, body: JSON.stringify(body) };
}

async function resolveUserId(url, anonKey, accessToken) {
  const res = await fetch(`${url}/auth/v1/user`, {
    headers: { Authorization: `Bearer ${accessToken}`, apikey: anonKey },
  });
  if (res.status === 401 || res.status === 403) return null;
  if (!res.ok) throw new Error(`auth lookup: HTTP ${res.status}`);
  return (await res.json())?.id || null;
}

function createAdminRequest(url, serviceRoleKey) {
  return async function request(method, path, body) {
    const res = await fetch(`${url}${path}`, {
      method,
      headers: {
        apikey: serviceRoleKey,
        Authorization: `Bearer ${serviceRoleKey}`,
        ...(body ? { "Content-Type": "application/json" } : {}),
      },
      ...(body ? { body: JSON.stringify(body) } : {}),
    });
    if (!res.ok) throw new Error(`${method} ${path.split("?")[0]}: HTTP ${res.status}`);
    return res;
  };
}

async function deletePhotos(request, userId) {
  // تُقرأ الصفحة الأولى في كل مرة لأن المحذوف يختفي منها.
  for (;;) {
    const res = await request("POST", `/storage/v1/object/list/${PHOTO_BUCKET}`, { prefix: userId, limit: PHOTO_PAGE_SIZE });
    const files = await res.json();
    if (!files.length) return;
    const removed = await request("DELETE", `/storage/v1/object/${PHOTO_BUCKET}`, {
      prefixes: files.map((f) => `${userId}/${f.name}`),
    });
    if (!(await removed.json()).length) throw new Error("photos: nothing was removed");
  }
}

// مجموعة فيها أعضاء آخرون تنتقل لأقدم عضو بدل أن تختفي من عندهم. المجموعة
// التي لا عضو آخر فيها تُحذف لاحقاً مع بقية الجداول.
async function handOverGroups(request, userId) {
  const groups = await (await request("GET", `/rest/v1/study_groups?owner=eq.${userId}&select=id`)).json();
  for (const { id } of groups) {
    const others = await (await request(
      "GET",
      `/rest/v1/group_members?group_id=eq.${id}&member_owner=neq.${userId}&select=member_owner&order=joined_at.asc&limit=1`,
    )).json();
    if (others.length) await request("PATCH", `/rest/v1/study_groups?id=eq.${id}`, { owner: others[0].member_owner });
  }
}

exports.handler = async (event) => {
  if (event.httpMethod !== "POST") return json(405, { error: "Method not allowed" });

  const { url, anonKey, serviceRoleKey } = readSupabaseEnv();
  if (!url || !anonKey || !serviceRoleKey) {
    console.error("[delete-account] missing Supabase environment variables");
    return json(500, { error: "NOT_CONFIGURED" });
  }

  const authHeader = event.headers?.authorization || event.headers?.Authorization || "";
  const accessToken = authHeader.startsWith("Bearer ") ? authHeader.slice(7) : "";
  if (!accessToken) return json(401, { error: "NOT_SIGNED_IN" });

  try {
    const userId = await resolveUserId(url, anonKey, accessToken);
    if (!userId) return json(401, { error: "NOT_SIGNED_IN" });

    const request = createAdminRequest(url, serviceRoleKey);
    const deleteRows = ([table, column]) => request("DELETE", `/rest/v1/${table}?${column}=eq.${userId}`);

    await deletePhotos(request, userId);
    await handOverGroups(request, userId);
    await Promise.all(TABLES_WITH_STATS_TRIGGERS.map((table) => deleteRows([table, "owner"])));
    await Promise.all(USER_TABLES.map(deleteRows));
    await request("DELETE", `/rest/v1/gemini_usage_log?identity=eq.user:${userId}`);
    await request("DELETE", `/auth/v1/admin/users/${userId}`);
    return json(200, { deleted: true });
  } catch (e) {
    console.error("[delete-account] failed:", e);
    return json(500, { error: "UNKNOWN" });
  }
};
