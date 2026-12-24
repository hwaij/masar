-- مسار — Supabase schema (complete)
-- شغّل هذا الملف كاملاً في: Supabase Dashboard > SQL Editor > New query > Run
-- آمن لإعادة التشغيل (يستخدم create table if not exists).

-- التصنيفات
-- للجدول القديم (مفتاح id فقط): ترقية للمفتاح المركّب (owner, id) تتم في قسم ترقيات المفاتيح أدناه.
create table if not exists categories (
  id          text not null,
  owner       text not null default 'solo',
  name        text not null,
  color       text,
  created_at  timestamptz default now(),
  primary key (owner, id)
);

-- سجلات الوقت
create table if not exists entries (
  id          text primary key,
  owner       text not null default 'solo',
  date        text not null,
  cat_id      text,
  start_time  text,
  end_time    text,
  note        text default '',
  created_at  timestamptz default now()
);

-- المهام
create table if not exists tasks (
  id          text primary key,
  owner       text not null default 'solo',
  title       text not null,
  cat_id      text,
  due         text,
  done        boolean not null default false,
  created_at  timestamptz default now()
);

-- التقارير
create table if not exists reports (
  id          text primary key,
  owner       text not null default 'solo',
  kind        text,
  date        text,
  payload     jsonb,
  gist        text,
  created_at  timestamptz default now()
);

-- الملف الشخصي
create table if not exists profile (
  owner                  text primary key default 'solo',
  about                  text default '',
  hobbies                text default '',
  field                  text default '',
  tour_seen              boolean not null default false,
  theme                  text not null default 'dark' check (theme in ('dark', 'light', 'pink', 'blue', 'system')),
  notifications_enabled  boolean not null default false,
  notifications_asked    boolean not null default false,
  updated_at             timestamptz default now()
);
-- ترقية للجداول القديمة التي أُنشئت قبل إضافة الجولة التعريفية ووضع العرض
-- وتفضيل الإشعارات.
alter table profile add column if not exists tour_seen boolean not null default false;
alter table profile add column if not exists theme text not null default 'dark';
alter table profile add column if not exists notifications_enabled boolean not null default false;
alter table profile add column if not exists notifications_asked boolean not null default false;
alter table profile add column if not exists language text not null default 'ar';
alter table profile add column if not exists name text default '';
-- إتاحة الوصول (Accessibility): حجم الخط، وضع التباين العالي، والتباعد
-- الموسّع بين العناصر - ثلاثة محاور مستقلة يمكن الجمع بينها معاً.
alter table profile add column if not exists font_size text not null default 'normal';
alter table profile add column if not exists high_contrast boolean not null default false;
alter table profile add column if not exists spacious boolean not null default false;
-- وضع الاحتياجات الخاصة: يفعّل قراءة صوتية تلقائية (Web Speech API) عند
-- دخول كل قسم رئيسي - مستقل عن المحاور الثلاثة أعلاه، مُطفأ افتراضياً.
alter table profile add column if not exists accessibility_mode boolean not null default false;
-- ألوان مخصّصة لكل قسم (الدفعة الرابعة): اختياري بحت، مُطفأ افتراضياً - لا
-- يغيّر شيئاً في الهوية الموحدة الذهبية/الكحلية إلا إن فعّله المستخدم صراحة
-- واختار ألواناً من نفس القائمة المحدودة المنسجمة مع الهوية.
alter table profile add column if not exists custom_colors_enabled boolean not null default false;
alter table profile add column if not exists section_colors jsonb not null default '{}';
-- مؤثرات صوتية خفيفة (الدفعة الرابعة): مُطفأة افتراضياً (Opt-in) نظراً
-- لطبيعة مسار كتطبيق قد يُستخدم في أماكن هادئة (الصلاة، الدراسة...).
alter table profile add column if not exists sound_enabled boolean not null default false;
-- تتبّع دقيق لتقدّم الجولة التفاعلية (MASAR JOURNEY، رحلة واحدة مترابطة
-- عبر التطبيق مقسّمة لمراحل): يُبنى فوق tour_seen الموجود أعلاه بلا تغيير
-- معناه أو شرط ظهوره إطلاقاً (tour_seen يبقى العلم الوحيد لـ"الرحلة
-- اكتملت أو تُخطّيت"، ونفس سلوكه القديم للمستخدمين الحاليين - لا تظهر لهم
-- الرحلة الجديدة تلقائياً أبداً، فقط عبر "إعادة تشغيل الجولة" الاختيارية).
-- core.{stage,step} يحفظ المرحلة والخطوة الحاليتين معاً لاستئناف الرحلة من
-- نفس النقطة تماماً إن أُغلق التطبيق في المنتصف (بديل عن الشكل الأقدم
-- core.{step} فقط، من الجولة الأساسية السابقة ذات الـ6 خطوات - أي بيانات
-- قديمة بهذا الشكل تُقرأ بأمان كبداية جديدة من المرحلة الأولى، لا كموضع
-- خاطئ). modules.<name>.done تبقى كما هي لحالة كل جولة سياقية مستقلة لكل
-- قسم. أي مفتاح غير موجود في الـjsonb يُقرأ في الكود كـfalse/0 افتراضياً -
-- لا حاجة لأي ترحيل بيانات.
alter table profile add column if not exists tour_progress jsonb not null default '{}'::jsonb;
-- أذان محافظات الكويت (اختياري بالكامل، مُطفأ افتراضياً - لا شيء يعمل حتى
-- يفعّله المستخدم صراحة عبر athan_notifications_enabled). prayer_region
-- يحمل أحد معرّفات KUWAIT_GOVERNORATES (مثل "capital"، "hawalli"...)، أو
-- يبقى null فيُستخدم DEFAULT_PRAYER_REGION ("capital") كافتراض آمن مطابق
-- لحساب الصلاة الحالي في التطبيق بلا أي تغيير للمستخدمين الحاليين.
alter table profile add column if not exists prayer_region text;
alter table profile add column if not exists athan_notifications_enabled boolean not null default false;
-- الرقم الجامعي (اختياري بحت، بجانب name لا بديلاً عنه - name ما زال
-- يُستخدَم فعلياً لتخصيص سياق المساعد الذكي "أنجز"). الحقل المعرِّف الوحيد
-- المستخدَم في شاشة التقرير الإداري (netlify/functions/admin-report.js) -
-- لا قيد unique عمداً (لو أدخل طالبان نفس الرقم خطأً، لا يجوز أن يفشل حفظ
-- ملفهما الشخصي بسبب هذا؛ الشاشة الإدارية تُرجع أول تطابق فقط، حالة نادرة
-- مقبولة الأثر لهذا الاستخدام تحديداً).
alter table profile add column if not exists university_id text;
create index if not exists profile_university_id on profile (university_id);

-- قسم "أنت": بيانات صحية أساسية + القيم المحسوبة منها (BMI/IBW/REE/TEE)
-- مخزّنة جاهزة حتى تقرأها أقسام التغذية والرياضة لاحقاً دون إعادة حسابها.
-- لا علاقة لهذا الجدول بأي حالة اشتراك — ميزة أساسية متاحة للجميع.
create table if not exists health_profile (
  owner           text primary key default 'solo',
  height_cm       numeric,
  weight_kg       numeric,
  age             integer,
  gender          text check (gender in ('male', 'female')),
  activity_level  text check (activity_level in ('sedentary', 'light', 'moderate', 'active', 'very_active')),
  conditions      jsonb not null default '[]',
  bmi             numeric,
  bmi_category    text,
  ibw_kg          numeric,
  ree             numeric,
  tee             numeric,
  updated_at      timestamptz default now()
);

-- تفضيلات شخصية إضافية لقسم "أنت" (أطعمة محبَّبة/مرفوضة وتفضيلات نمط
-- حياة عامة) - نص حر يقرأه المساعد الذكي ومولّد الخطط الغذائية كسياق
-- إضافي، بلا أي تأثير على حسابات BMI/IBW/REE/TEE أعلاه.
alter table health_profile add column if not exists food_likes text default '';
alter table health_profile add column if not exists food_dislikes text default '';
alter table health_profile add column if not exists lifestyle_preferences text default '';
-- هدف الخطوات اليومي: رقم شخصي يحدده المستخدم بنفسه، لا قيمة افتراضية
-- مفروضة (لا 10000 كـ"معيار عالمي") - يبقى null حتى يضبطه المستخدم بنفسه.
alter table health_profile add column if not exists daily_steps_goal integer check (daily_steps_goal is null or daily_steps_goal > 0);

-- قسم "الرياضة": إعداد أولي (هدف/معدات/أيام أسبوعياً) وسجل بسيط لأيام
-- التمرين المكتملة. الجدول الأسبوعي نفسه (تمارينه وتفاصيلها) يُولَّد
-- بالكامل في الكود من قاعدة تمارين ثابتة محلية — لا يُخزَّن هنا.
create table if not exists fitness_profile (
  owner          text primary key default 'solo',
  goal           text check (goal in ('lose_weight', 'build_muscle', 'general_fitness')),
  equipment      text check (equipment in ('gym', 'home_no_equipment', 'home_light_weights')),
  days_per_week  integer check (days_per_week between 2 and 6),
  updated_at     timestamptz default now()
);

create table if not exists fitness_log (
  owner          text not null default 'solo',
  date           text not null,
  day_completed  boolean not null default false,
  updated_at     timestamptz default now(),
  primary key (owner, date)
);

-- ترقية "المدرب الشخصي الذكي": توسيع ملف الرياضة الأولي (fitness_profile)
-- بأعمدة تقييم إضافية (مستوى الخبرة، مدة الحصة، الإصابات) بلا كسر الأعمدة
-- القديمة (goal/equipment/days_per_week تبقى كما هي، فقط نطاق القيم
-- المسموحة اتّسع). goal يضيف 'maintain_weight' (رابع أهداف مذكورة في
-- الطلب)، equipment يضيف 'home_full_equipment' (بيئة رابعة).
alter table fitness_profile drop constraint if exists fitness_profile_goal_check;
alter table fitness_profile add constraint fitness_profile_goal_check
  check (goal in ('lose_weight', 'build_muscle', 'general_fitness', 'maintain_weight'));
alter table fitness_profile drop constraint if exists fitness_profile_equipment_check;
alter table fitness_profile add constraint fitness_profile_equipment_check
  check (equipment in ('gym', 'home_full_equipment', 'home_light_weights', 'home_no_equipment'));
alter table fitness_profile add column if not exists experience text check (experience in ('beginner', 'intermediate', 'advanced'));
alter table fitness_profile add column if not exists session_minutes integer check (session_minutes in (30, 45, 60, 90));
-- قائمة مناطق إصابة/حساسية مفصلية نصّية (مثال: ["knee","lower_back"]) -
-- jsonb بدل text[] لتوافقها المباشر مع بنية fitness-engine.js في الواجهة
-- بلا أي تحويل صيغة إضافي عند القراءة/الكتابة.
alter table fitness_profile add column if not exists injuries jsonb not null default '[]'::jsonb;

-- البرنامج المولَّد الحالي لكل مستخدم (نتيجة fitness-engine.js) - يُخزَّن
-- كاملاً بدل إعادة توليده في كل زيارة، حتى يبقى مستقراً عبر الأجهزة/
-- الجلسات ولا يتغيّر إلا بفعل صريح (تعديل الملف، زر "نوّع البرنامج"،
-- أو دورة التدوير الأسبوعي إن فُعِّلت). seed يحفظ بذرة التوليد المستخدَمة
-- (انظر seedFromOwner/buildProgram في fitness-engine.js) لإعادة إنتاج نفس
-- النتيجة عند إعادة التحميل دون تغييرها بلا سبب.
create table if not exists workout_program (
  owner                   text primary key default 'solo',
  program                 jsonb not null,
  seed                    bigint not null,
  week_rotation_enabled   boolean not null default false,
  rotation_frequency      text check (rotation_frequency in ('weekly', 'biweekly') or rotation_frequency is null),
  last_rotated_at         timestamptz,
  updated_at              timestamptz default now()
);

-- سجل أداء كل تمرين (وزن × تكرارات × مجموعات منجزة) - أساس التطوّر
-- التلقائي (progressive overload) في suggestProgression بـfitness-engine.js.
-- منفصل تماماً عن fitness_log (يوم مكتمل/غير مكتمل فقط، يبقى كما هو
-- بلا أي تغيير حتى لا يُكسر مزامنة إحصاءات الجروبات القائمة عليه).
create table if not exists workout_log (
  id              text primary key,
  owner           text not null default 'solo',
  date            text not null,
  exercise_id     text not null,
  weight          numeric,
  reps            integer,
  sets_completed  integer,
  created_at      timestamptz default now()
);
create index if not exists workout_log_owner_exercise on workout_log (owner, exercise_id, date);

-- قسم "الأنظمة الغذائية": النظام المختار وخطته الشخصية المولَّدة عبر
-- Gemini (بناءً على مبادئ ثابتة من diet-systems.js، لا اختراعاً). صف واحد
-- فقط لكل مستخدم (آخر خطة نشطة) - إعادة البناء تستبدله لا تراكمه، تماماً
-- كمبدأ upsert المستخدَم في fitness_profile/workout_program. assessment
-- يحفظ لقطة من مدخلات البناء (دولة/ميزانية/تفضيلات/حساسية + وزن ونشاط
-- وهدف وقت البناء) لاكتشاف حاجة التحديث لاحقاً إن تغيّرت في "أنت".
create table if not exists user_diet_plan (
  owner        text primary key default 'solo',
  system_id    text not null,
  plan_text    text not null,
  assessment   jsonb not null default '{}'::jsonb,
  generated_at timestamptz default now(),
  updated_at   timestamptz default now()
);

-- قسم "النظام الغذائي" (الخطة الشخصية الحيّة - منفصل تماماً عن "الأنظمة
-- الغذائية"/user_diet_plan أعلاه، وهو تثقيف بأنظمة جاهزة كـDASH لا يُلمَس
-- هنا). الأرقام (daily_calories/protein_g/carbs_g/fat_g/fiber_g/meals)
-- كلها محسوبة حسابياً في nutrition-plan.js بلا أي مدخل AI - Gemini يملأ
-- فقط meal_suggestions_text (نص واحد على مستوى الخطة يغطي كل الوجبات،
-- اختيارياً لمشتركي مسار الكامل) ونص last_advice_text (نصيحة اليوم
-- المخزَّنة - تُحدَّث مرة واحدة يومياً كحد أقصى تلقائياً، لا مع كل زيارة،
-- توفيراً لتكلفة الاستدعاء). activity_source بنية جاهزة لمصدر نشاط خارجي
-- مستقبلي (Apple Health/Google Fit) بلا أي ربط فعلي حالياً - قيمته
-- 'manual' دائماً اليوم.
create table if not exists user_nutrition_plan (
  owner                   text primary key default 'solo',
  daily_calories          numeric not null,
  protein_g               numeric not null,
  carbs_g                 numeric not null,
  fat_g                   numeric not null,
  fiber_g                 numeric not null,
  meals                   jsonb not null default '[]'::jsonb,
  assessment              jsonb not null default '{}'::jsonb,
  activity_source         text not null default 'manual' check (activity_source in ('manual', 'apple_health', 'google_fit')),
  meal_suggestions_text   text,
  meal_suggestions_date   text,
  last_advice_text        text,
  last_advice_date        text,
  generated_at            timestamptz default now(),
  updated_at              timestamptz default now()
);

-- قسم "الصحة النفسية": تسجيل يومي واحد لكل يوم (مزاج/توتر/طاقة/ملاحظة
-- اختيارية)، مع علم flagged_risk عند اكتشاف كلمات خطر في الملاحظة (يُستخدم
-- فقط لعرض بطاقة توجيه لمصادر دعم حقيقية، وليس أي تشخيص أو تدخل علاجي).
create table if not exists mental_health_log (
  owner          text not null default 'solo',
  date           text not null,
  mood           integer check (mood between 1 and 5),
  stress         integer check (stress between 1 and 5),
  energy         integer check (energy between 1 and 5),
  note           text,
  flagged_risk   boolean not null default false,
  updated_at     timestamptz default now(),
  primary key (owner, date)
);

-- قسم "التغذية": سجل ما استُهلك يومياً (عبر باركود Open Food Facts، بحث
-- بالاسم، أو إدخال يدوي)، ذاكرة الإدخالات اليدوية لإعادة استخدامها بنفس
-- الباركود لاحقاً دون كتابتها من جديد، وسجل أكواب الماء اليومي.
create table if not exists nutrition_log (
  id            text primary key,
  owner         text not null default 'solo',
  date          text not null,
  food_name     text not null,
  calories      numeric not null default 0,
  protein       numeric not null default 0,
  carbs         numeric not null default 0,
  fat           numeric not null default 0,
  serving_info  text default '',
  source        text check (source in ('barcode', 'manual', 'search', 'ai_photo', 'label')),
  created_at    timestamptz default now()
);
create index if not exists nutrition_log_owner_date on nutrition_log (owner, date);
alter table nutrition_log add column if not exists fiber numeric not null default 0;
alter table nutrition_log add column if not exists sugar numeric not null default 0;
alter table nutrition_log add column if not exists sodium numeric not null default 0;
-- source كان يمنع القيمة الجديدة 'ai_photo' (تصوير الوجبة بالذكاء الاصطناعي)
-- عبر check constraint قديم لا يعرفها؛ يُعاد إنشاؤه هنا ليشملها أيضاً.
-- أُضيفت لاحقاً 'label' (تصوير الملصق الغذائي وقراءته بالذكاء الاصطناعي) لنفس السبب.
-- أُضيفت لاحقاً 'common' (اختيار سريع من قائمة "أطعمة شائعة" الثابتة في
-- common-foods.js - بيض/أرز/تفاح... بلا باركود أو بحث) لنفس السبب.
-- أُضيفت لاحقاً 'ai_estimate' (بطلب صريح: تقدير غذائي مباشر من الذكاء
-- الاصطناعي - صورة أو اسم نصي - بلا أي مطابقة قاعدة بيانات، يعاكس عمداً
-- 'ai_photo' التي تبقى تعني "AI حدّد الهوية فقط ثم طوبقت مع قاعدة حقيقية").
-- التمييز بينهما يفيد لاحقاً لتحليل دقة كل مصدر بمعزل عن الآخر.
alter table nutrition_log drop constraint if exists nutrition_log_source_check;
alter table nutrition_log add constraint nutrition_log_source_check check (source in ('barcode', 'manual', 'search', 'ai_photo', 'label', 'common', 'ai_estimate'));
-- وحدة القياس التي اختارها المستخدم فعلياً عند التسجيل (غرام افتراضياً)،
-- تُحفظ منفصلة حتى يظهر السجل لاحقاً بنفس الوحدة، حتى لو كانت القيم
-- الغذائية نفسها محسوبة مسبقاً بمكافئها بالغرام.
alter table nutrition_log add column if not exists unit text not null default 'g';
-- الفيتامينات والمعادن الفعلية المستهلكة لهذا الإدخال (إن توفّرت من مصدر
-- حقيقي: باركود Open Food Facts أو قراءة ملصق غذائي بالذكاء الاصطناعي) -
-- بنفس نمط micronutrients في custom_foods (jsonb بمفاتيح مرنة، لا تعديل
-- بنيوي لإضافة عنصر جديد مستقبلاً). كائن فارغ يعني لا بيانات متوفرة لهذا
-- الإدخال تحديداً، لا صفراً حقيقياً.
alter table nutrition_log add column if not exists micronutrients jsonb not null default '{}'::jsonb;

-- تصنيف الوجبة (فطور/غداء/عشاء/سناك) - يُختار من 4 أزرار في شاشة تأكيد
-- الكمية عند كل إضافة (باركود/بحث/يدوي/تصوير/ملصق)، بتخمين أولي حسب وقت
-- اليوم قابل للتغيير الفوري. null يعني إدخالاً قديماً قبل هذه الميزة (أو من
-- معالج "إضافة منتج جديد" الذي لا يعرض هذا الاختيار) - يُعرض في مجموعة
-- "غير مصنّف" منفصلة بدل تعطّل العرض. يفتح الباب لاحقاً لتحليلات لكل وجبة
-- (مثال: "فطورك دائماً منخفض البروتين") بمجرد تصفية nutrition_log بهذا
-- العمود، دون أي تعديل بنيوي إضافي.
alter table nutrition_log add column if not exists meal_type text;
alter table nutrition_log drop constraint if exists nutrition_log_meal_type_check;
alter table nutrition_log add constraint nutrition_log_meal_type_check check (meal_type is null or meal_type in ('breakfast', 'lunch', 'dinner', 'snack'));

-- true فقط لإدخالات مصدرها "تقدير عام تقريبي" من قاعدة generic-foods.js
-- المحلية (أطعمة أساسية شائعة كالبيض والسبانخ، مرجعية USDA للصنف تحديداً -
-- انظر تعليق micronutrients في generic-foods.js) لا بيانات دقيقة فعلية
-- لمنتج بعينه (باركود Open Food Facts أو قراءة ملصق حقيقي بالذكاء
-- الاصطناعي، كلاهما false هنا لأنهما دقيقان فعلاً). تُستخدم لعرض علامة "≈
-- تقريبي" واضحة في ملخص فيتامينات/معادن اليوم، تمييزاً كاملاً عن القيم
-- الحقيقية.
alter table nutrition_log add column if not exists micro_approx boolean not null default false;

-- الكوليسترول (Priority 6) - نفس معاملة الصوديوم بالضبط (عمود numeric
-- صريح بالميليغرام، لا micronutrients jsonb، لأنه معروض في كل مكان تُعرض
-- فيه الماكروز الأساسية لا كفيتامين/معدن ثانوي). يُستخرَج فقط من مصادر
-- توفّره فعلياً (باركود Open Food Facts، قراءة ملصق بالذكاء الاصطناعي،
-- USDA) - صفر افتراضي يعني "غير متوفر من هذا المصدر" لا "صفر حقيقي مؤكَّد"،
-- تماماً كصفر الصوديوم الافتراضي أعلاه.
alter table nutrition_log add column if not exists cholesterol numeric not null default 0;

-- تحسينات التغذية (4 نقاط): تعديل كمية صنف مسجَّل بدقة، فصل حقيقي بين
-- الوزن (g) والحجم (ml)، وتمييز تقدير الذكاء الاصطناعي للفيتامينات عن
-- المصدر المرجعي الموثوق.
-- quantity/product_basis: لقطة الكمية المُدخَلة وأساس حساب المنتج (لكل
-- 100غ أو لكل 100مل) وقت الإضافة - تتيح إعادة حساب دقيقة لاحقاً عند تعديل
-- الكمية من بطاقة الوجبة. nullable لأن الصفوف قبل هذا التحديث لا تملك هذه
-- اللقطة؛ تلك الصفوف تبقى قابلة للتعديل بالطريقة القديمة (كتابة الأرقام
-- يدوياً) فقط، بلا كسر لأي بيانات موجودة.
alter table nutrition_log add column if not exists quantity numeric;
alter table nutrition_log add column if not exists product_basis jsonb;
-- true فقط لتقدير عام بالذكاء الاصطناعي (Gemini) لفيتامينات/معادن صنف لا
-- يملك بيانات مرجعية دقيقة (لا generic-foods.js ولا USDA ولا ملصق واضح).
-- عمود منفصل تماماً عن micro_approx أعلاه (ذاك موثَّق صراحة بأنه لمصدر
-- generic-foods.js فقط) حتى تبقى شارة "≈ تقريبي" الموثوقة مختلفة تماماً
-- بصرياً ونصياً عن شارة "تقدير AI عام - غير موثّق علمياً" الجديدة. القيمة
-- هنا لغرض العرض الإرشادي فقط، ولا تُستخدم أبداً في أي حساب أو توصية طبية.
alter table nutrition_log add column if not exists micro_ai_estimated boolean not null default false;

-- ربط المزاج/التوتر بتسجيل الطعام: عمودان مباشران على nutrition_log (لا
-- جدول منفصل) لأن العلاقة 1:1 صارمة (كل "طعام مسجَّل" له مزاج/توتر واحد
-- بالضبط وقت تسجيله، لا أكثر) - جدول منفصل كان سيحتاج قيد UNIQUE على معرّف
-- الصف بلا أي فائدة إضافية حقيقية. والأهم: تحليل الأسبوع (الربط بين
-- المزاج/التوتر والاستهلاك الغذائي) يحتاج القيمتين مع الماكروز/السعرات
-- لنفس الصف بالضبط - عمودان مباشران يعنيان استعلاماً واحداً بلا JOIN. كلا
-- العمودين nullable: يُملآن فقط بعد إجابة المستخدم على شاشة المزاج/التوتر
-- التالية لكل تسجيل طعام ناجح (عبر تحديث لاحق، لا وقت الإضافة الأولى) -
-- صف لم يُجَب عنه بعد أو مسجَّل قبل هذا التحديث يبقى ببساطة بلا هاتين
-- القيمتين، بلا أي كسر لأي حساب/عرض قائم.
alter table nutrition_log add column if not exists mood smallint check (mood between 0 and 5);
alter table nutrition_log add column if not exists stress smallint check (stress between 0 and 5);

-- وقت تناول الوجبة الفعلي (نص "HH:MM"، لا timestamptz) - يُملأ مرة واحدة
-- فقط لكل الأصناف بنفس جلسة الوجبة (mealSessionIds) عند ضغط "إنهاء الوجبة"
-- في NutritionView.jsx، بنفس آلية mood/stress أعلاه بالضبط (تحديث لاحق عبر
-- updateNutritionEntry، لا وقت الإضافة الأولى لكل صنف). عمود منفصل تماماً
-- عن created_at (ذاك وقت كتابة الصف في القاعدة لكل صنف على حدة، يختلف بين
-- أصناف نفس الوجبة إن أُضيفت على دفعات) - هذا هو "متى أكل المستخدم هذه
-- الوجبة" كما أدخله هو، لا وقت تسجيل تقني. nullable: صف لم تُنهَ وجبته بعد
-- (أو مسجَّل قبل هذا التحديث) يبقى بلا قيمة، بلا أي كسر لأي حساب/عرض قائم.
alter table nutrition_log add column if not exists meal_time text;

-- خلل حقيقي وُجد وأُصلح هنا (مراجعة كود كاملة لمصادر بيانات الأكل): الأمر
-- الصوتي لتسجيل الطعام يحفظ source='voice' (NutritionView.jsx) منذ ميزة
-- "الاستماع المستمر" - لكن nutrition_log_source_check أعلاه لم يكن يعرف
-- هذه القيمة إطلاقاً، فكل محاولة حفظ صوتية كانت ستفشل فعلياً على قاعدة
-- إنتاج حقيقية بخطأ "check constraint violation" (نفس فئة خلل 'ai_estimate'
-- الذي أُصلح سابقاً أعلاه) - يُعاد إنشاء القيد هنا ليشملها.
alter table nutrition_log drop constraint if exists nutrition_log_source_check;
alter table nutrition_log add constraint nutrition_log_source_check check (source in ('barcode', 'manual', 'search', 'ai_photo', 'label', 'common', 'ai_estimate', 'voice'));

-- data_origin: من أين جاءت القيم الغذائية فعلياً لهذا الإدخال - مختلف تماماً
-- عن source أعلاه (الذي يصف طريقة الإضافة: بحث/باركود/صوت/صورة...، لا من
-- أين البيانات). القيم الممكنة:
--   'generic'       قائمة مسار المحلية (generic-foods.js، مبنية على USDA)
--   'usda'          USDA FoodData Central (Foundation/SR Legacy/Survey)
--   'usda_branded'  USDA FoodData Central - نوع Branded (منتج تجاري)
--   'off'           Open Food Facts
--   'custom_foods'  أضافه مستخدم آخر (أو نفس المستخدم) يدوياً - غير موثَّق
-- null يعني عمداً "غير معروف/غير قابل للتحديد" - يشمل كل الصفوف المسجَّلة
-- قبل هذا العمود (لا تُخمَّن قيمة لها بأثر رجعي)، وأيضاً إدخالات لا "منتج"
-- حقيقي وراءها أصلاً (تقدير AI مباشر من صورة/اسم - source='ai_estimate'،
-- أو قراءة ملصق - source='label') حيث يبقى source نفسه كافياً لوصف الحالة
-- بدقة بلا حاجة لـdata_origin. راجع src/lib/foodSource.js للعرض الفعلي في
-- الواجهة (عرض فقط - لا يؤثر على أي حساب غذائي أو منطق بحث).
alter table nutrition_log add column if not exists data_origin text;
alter table nutrition_log drop constraint if exists nutrition_log_data_origin_check;
alter table nutrition_log add constraint nutrition_log_data_origin_check check (data_origin is null or data_origin in ('generic', 'usda', 'usda_branded', 'off', 'custom_foods'));

-- مفتاحها (owner, barcode) — لو أدخل المستخدم منتجاً يدوياً لباركود غير
-- موجود في Open Food Facts، يُستخدم هذا الصف تلقائياً في المرة القادمة
-- لنفس الباركود قبل حتى محاولة الاتصال بالـ API.
--
-- قرار هندسي مهم (قابلية التوسع): عمود micronutrients من نوع jsonb بدل
-- عمود منفصل لكل فيتامين/معدن مستقبلي (فيتامين د، حديد، كالسيوم، أوميغا 3...).
-- إضافة عنصر غذائي جديد لاحقاً تصبح مجرد مفتاح جديد داخل هذا الـJSON دون
-- أي ALTER TABLE على الإطلاق. الحقول الستة الأساسية (سعرات/بروتين/كارب/
-- دهون/ألياف/سكر/صوديوم) بقيت أعمدة numeric صريحة لأنها معروفة ومُستخدَمة
-- فعلياً في حسابات وواجهة القسم الآن، بخلاف الفيتامينات/المعادن المستقبلية
-- التي لا صيغة نهائية لها بعد.
create table if not exists custom_foods (
  owner       text not null default 'solo',
  barcode     text not null,
  food_name   text not null,
  calories    numeric not null default 0,
  protein     numeric not null default 0,
  carbs       numeric not null default 0,
  fat         numeric not null default 0,
  updated_at  timestamptz default now(),
  primary key (owner, barcode)
);
alter table custom_foods add column if not exists brand text default '';
alter table custom_foods add column if not exists country text default '';
alter table custom_foods add column if not exists serving_size_label text default '';
alter table custom_foods add column if not exists serving_grams numeric;
alter table custom_foods add column if not exists fiber numeric not null default 0;
alter table custom_foods add column if not exists sugar numeric not null default 0;
alter table custom_foods add column if not exists sodium numeric not null default 0;
alter table custom_foods add column if not exists cholesterol numeric not null default 0;
alter table custom_foods add column if not exists image_url text default '';
alter table custom_foods add column if not exists micronutrients jsonb not null default '{}'::jsonb;
-- "g" أو "ml" - هل القيم الغذائية المخزَّنة لكل 100غ أو لكل 100مل (سائل).
-- بلا هذا العمود، كل إعادة مسح لمنتج سائل مُصحَّح سابقاً (عبر ProductEditForm)
-- كانت ستفقد وسم "مل" الصحيح وتعود لافتراض "غ" الخاطئ من جديد في كل مرة.
alter table custom_foods add column if not exists per100_basis text default 'g';

-- فهرسة على الباركود بمفرده (منفصلة عن المفتاح الأساسي المركّب owner+barcode
-- الذي لا يخدم بحثاً "بالباركود فقط بغض النظر عن المالك" بكفاءة)، وعلى اسم
-- المنتج، حتى يبقى البحث سريعاً حتى لو كبر الجدول لملايين الصفوف مستقبلاً.
create index if not exists custom_foods_barcode on custom_foods (barcode);
create index if not exists custom_foods_food_name on custom_foods (food_name);

-- جدول مرادفات بسيط قابل للنمو بإضافة صفوف فقط (لا تعديل بنية أبداً)، يسمح
-- بالبحث بالعربي حتى لو كان اسم المنتج مخزَّناً بالإنجليزي في Open Food
-- Facts (وهو الغالب) عبر إعادة المحاولة بالمصطلح الإنجليزي المقابل عند
-- فشل البحث المباشر. term_ar فريد لأن كل مرادف عربي يقابله مصطلح قانوني
-- واحد يُعاد به البحث.
create table if not exists food_synonyms (
  id              bigint generated always as identity primary key,
  term_ar         text not null unique,
  term_en         text not null,
  canonical_term  text not null,
  created_at      timestamptz default now()
);
create index if not exists food_synonyms_term_ar on food_synonyms (term_ar);
create index if not exists food_synonyms_term_en on food_synonyms (term_en);

create table if not exists water_log (
  owner       text not null default 'solo',
  date        text not null,
  cups_count  integer not null default 0,
  updated_at  timestamptz default now(),
  primary key (owner, date)
);

-- الإنجازات والأهداف
create table if not exists achieve (
  id          text primary key,
  owner       text not null default 'solo',
  kind        text,
  title       text,
  detail      text,
  steps       jsonb default '[]',
  topic       text,
  done        boolean not null default false,
  created_at  timestamptz default now()
);

-- جلسات التركيز
create table if not exists focus_sessions (
  id          text primary key,
  owner       text not null default 'solo',
  date        text not null,
  minutes     integer not null default 0,
  label       text default '',
  is_study    boolean not null default false,
  start_time  text,
  end_time    text,
  created_at  timestamptz default now()
);
-- ترقية للجداول القديمة: وقت الجلسة اختياري (NULL) للجلسات المسجّلة قبل
-- هذه الإضافة، فلا تُفقد أي بيانات — فقط لن تظهر تلك الجلسات القديمة في
-- دائرة اليوم لأنها لم تُسجَّل بوقت محدد أصلاً.
alter table focus_sessions add column if not exists start_time text;
alter table focus_sessions add column if not exists end_time text;

-- الالتزامات
create table if not exists commitments (
  id            text primary key,
  owner         text not null default 'solo',
  title         text not null,
  target_minutes integer,
  cat_id        text,
  log           jsonb default '{}',
  created_at    timestamptz default now()
);

-- سجل الصلوات
create table if not exists prayer_log (
  id          text primary key,
  owner       text not null default 'solo',
  date        text not null,
  prayer_id   text not null,
  done_at     timestamptz default now(),
  unique (owner, date, prayer_id)
);
-- عدد الدقائق بين وقت الأذان ووقت تسجيل الصلاة (يُحسب لحظة التسجيل على
-- جهاز المستخدم) لعرض رسالة تحفيزية والإحصائية الأسبوعية. عمود قابل
-- لأن يكون فارغاً حتى لا تتأثر أي صلوات مسجّلة قبل هذا التحديث.
alter table prayer_log add column if not exists minutes_after_adhan integer;

-- المهام الدينية
create table if not exists religious_tasks (
  id            text primary key,
  owner         text not null default 'solo',
  date          text not null,
  task_key      text,
  title         text,
  target_count  integer,
  target_minutes integer,
  minutes_spent integer default 0,
  done          boolean not null default false,
  done_at       timestamptz,
  created_at    timestamptz default now()
);

-- النقاط والشارات
create table if not exists gamify (
  owner       text primary key default 'solo',
  points      integer not null default 0,
  badges      jsonb default '[]',
  updated_at  timestamptz default now()
);

-- سجل المهام الأساسية اليومية
create table if not exists mandatory_log (
  id          text primary key default gen_random_uuid()::text,
  owner       text not null default 'solo',
  date        text not null,
  task_key    text not null,
  done        boolean not null default false,
  updated_at  timestamptz default now(),
  unique (owner, date, task_key)
);

-- سجل أذكار الصباح والمساء
create table if not exists azkar_log (
  id          text primary key default gen_random_uuid()::text,
  owner       text not null default 'solo',
  date        text not null,
  session     text not null,  -- 'morning' or 'evening'
  done        boolean not null default false,
  updated_at  timestamptz default now(),
  unique (owner, date, session)
);

-- تقدّم ختم القرآن (30 جزءاً)
create table if not exists quran_progress (
  juz_num     integer not null,
  owner       text not null default 'solo',
  done        boolean not null default false,
  updated_at  timestamptz default now(),
  primary key (owner, juz_num)
);

-- سجل النقاط (المكتسبة والمخصومة)
create table if not exists points_log (
  id          text primary key,
  owner       text not null default 'solo',
  date        text not null,
  amount      integer not null,
  reason      text not null,
  created_at  timestamptz default now()
);
create index if not exists points_log_owner_date on points_log (owner, date desc);

-- عدّاد الاستغفار (تنازلي يومي + المجموع التراكمي)
create table if not exists istighfar (
  owner       text primary key default 'solo',
  daily       jsonb not null default '{}',
  total       integer not null default 0,
  updated_at  timestamptz default now()
);

-- سجل الصحة اليومي (إدخال يدوي: خطوات، نوم، ماء، وزن، طاقة)
create table if not exists health_log (
  id          text primary key,
  owner       text not null default 'solo',
  date        text not null,
  steps       integer default 0,
  sleep_hours numeric default 0,
  water_cups  integer default 0,
  weight      numeric,
  energy      text,
  note        text default '',
  updated_at  timestamptz default now(),
  unique (owner, date)
);

-- محادثة مساعد أنجز (كل رسالة سطر مستقل، لا تُحذف تلقائياً أبداً)
create table if not exists chat_messages (
  id          text primary key,
  owner       text not null default 'solo',
  role        text not null check (role in ('user', 'assistant')),
  content     text not null,
  created_at  timestamptz default now()
);
create index if not exists chat_messages_owner_created on chat_messages (owner, created_at);

-- تقدّم قسم "أذكار" اليومي (عدّاد كل ذكر لكل فئة، يُعاد ضبطه تلقائياً كل يوم لأنه مرتبط بالتاريخ)
create table if not exists adhkar_progress (
  id          text primary key default gen_random_uuid()::text,
  owner       text not null default 'solo',
  date        text not null,
  category    text not null,
  item_id     text not null,
  remaining   integer not null default 0,
  done        boolean not null default false,
  updated_at  timestamptz default now(),
  unique (owner, date, category, item_id)
);
create index if not exists adhkar_progress_owner_date on adhkar_progress (owner, date);

-- سجل نصيحة اليوم (قسم "بصيرة"): صف واحد لكل مستخدم لكل تاريخ — نفس
-- النصيحة تُحفظ فور ظهورها ولا تُعاد لاحقاً حتى لو تغيّر يوم الدخول،
-- ويوم لم يدخل فيه المستخدم لا يترك أثراً (لا تراكم لنصائح فائتة).
create table if not exists tips_log (
  owner       text not null default 'solo',
  date        text not null,
  tip_id      text not null,
  seen_at     timestamptz default now(),
  primary key (owner, date)
);

-- قسم "أهداف": كل هدف يحمل خطته الكاملة محسوبة عند الإنشاء (خلايا
-- التقويم ومواعيد المراجعة)، فلا تتأثر أهداف قديمة إن تغيّر منطق
-- البناء لاحقاً. failures يجمع كل مرات "لم أحقق الهدف" لهذا الهدف
-- بعينه (يتكرر أكثر من مرة للهدف السنوي ذي المراجعات الشهرية).
create table if not exists goals (
  id                text primary key,
  owner             text not null default 'solo',
  title             text not null,
  period            text not null check (period in ('weekly', 'monthly', 'yearly')),
  created_date      text not null,
  cells             jsonb not null default '[]',
  checkpoints       jsonb not null default '[]',
  checkpoint_index  integer not null default 0,
  status            text not null default 'active' check (status in ('active', 'done', 'failed')),
  failures          jsonb not null default '[]',
  created_at        timestamptz default now()
);
create index if not exists goals_owner_created on goals (owner, created_at desc);

-- قسم "خزنة" (التتبّع المالي): صف واحد لكل مستخدم يحمل رصيده الحالي
-- وعملته المختارة. كل حركة (صرف/إضافة) تُسجَّل كصف مستقل في
-- vault_transactions بتاريخها ومبلغها وسببها الإلزامي، بترتيب زمني
-- عكسي عند العرض.
create table if not exists vault (
  owner       text primary key default 'solo',
  balance     numeric not null default 0,
  currency    text not null default 'KWD',
  updated_at  timestamptz default now()
);

create table if not exists vault_transactions (
  id          text primary key,
  owner       text not null default 'solo',
  date        text not null,
  amount      numeric not null,
  type        text not null check (type in ('expense', 'income')),
  reason      text not null,
  created_at  timestamptz default now()
);
create index if not exists vault_transactions_owner_created on vault_transactions (owner, created_at desc);

-- ===== تطوير "الخزنة" إلى نظام ميزانية (Budgeting) =====

-- حسابات المستخدم المالية (كاش، بنكي...). "type" مقيَّد بقائمة صريحة قابلة
-- للتوسع لاحقاً (محفظة إلكترونية، بطاقة ائتمانية...) بمجرد تعديل الـcheck
-- constraint وحدها - بلا أي تغيير بنيوي آخر. كل حساب يحمل عملته الخاصة
-- (لا عملة واحدة إلزامية على كل حسابات المستخدم) لأن بعض المستخدمين فعلاً
-- يملكون حسابات بعملات مختلفة (حساب بنكي محلي + آخر بعملة أجنبية مثلاً).
create table if not exists vault_accounts (
  id          text primary key,
  owner       text not null default 'solo',
  name        text not null,
  type        text not null default 'cash' check (type in ('cash', 'bank')),
  balance     numeric not null default 0,
  currency    text not null default 'KWD',
  created_at  timestamptz default now(),
  updated_at  timestamptz default now()
);
create index if not exists vault_accounts_owner on vault_accounts (owner);

-- ربط كل معاملة بحساب وتصنيف محدَّدين، ودعم المعاملات المتكررة (فواتير/
-- رواتب شهرية ثابتة). account_id/category_id نصّيان بلا قيد FK صارم:
-- category_id قد يكون أحد مفاتيح DEFAULT_BUDGET_CATEGORIES الثابتة في
-- src/lib/budget.js (ليست صفوفاً في القاعدة أصلاً، تماماً كمبدأ
-- DEFAULT_CATEGORIES المستخدم أصلاً في قسم "اليوم") أو معرّف تصنيف مخصّص
-- من جدول budget_categories أدناه - عمود واحد يخدم الحالتين بلا تعقيد.
-- account_id مرتبط فعلياً بـvault_accounts (on delete set null: حذف حساب
-- لا يحذف تاريخ معاملاته، فقط يفصلها عنه) لأن العلاقة هنا حقيقية ومحدَّدة
-- دائماً بمعرّف حساب فعلي أنشأه نفس المستخدم.
alter table vault_transactions add column if not exists account_id text references vault_accounts(id) on delete set null;
alter table vault_transactions add column if not exists category_id text;
alter table vault_transactions add column if not exists is_recurring boolean not null default false;
alter table vault_transactions add column if not exists recurring_frequency text check (recurring_frequency in ('monthly') or recurring_frequency is null);
-- أول معاملة يُفعَّل لها التكرار هي "القالب" (recurring_source_id فارغ)؛
-- كل نسخة شهرية لاحقة تُنشئها الواجهة تلقائياً تشير لمعرّف القالب هنا -
-- هذا ما يسمح باكتشاف "هل طُبِّق هذا الشهر فعلياً؟" بفحص المعاملات
-- المحمَّلة فقط، بلا أي عمود "آخر شهر طُبِّق فيه" منفصل (انظر
-- findDueRecurringTemplates في src/lib/budget.js).
alter table vault_transactions add column if not exists recurring_source_id text references vault_transactions(id) on delete set null;
create index if not exists vault_transactions_account on vault_transactions (account_id);
create index if not exists vault_transactions_category on vault_transactions (owner, category_id);
create index if not exists vault_transactions_recurring_source on vault_transactions (recurring_source_id);

-- تصنيفات مصاريف مخصَّصة أضافها المستخدم بنفسه (التصنيفات الجاهزة الإحدى
-- عشرة لا تُخزَّن كصفوف هنا إطلاقاً - قائمة ثابتة في budget.js، بلا حاجة
-- لأي seeding لكل مستخدم جديد). icon/color نصّان حرّان (اسم أيقونة من
-- مجموعة Lucide منسّقة ولون hex من لوحة ألوان منسّقة، تُفرَض الواجهة لا
-- القاعدة) - لا اختراع قيمة افتراضية لهما هنا.
create table if not exists budget_categories (
  id          text primary key,
  owner       text not null default 'solo',
  name        text not null,
  icon        text not null default 'Tag',
  color       text not null default '#C9A24B',
  created_at  timestamptz default now()
);
create index if not exists budget_categories_owner on budget_categories (owner);

-- ميزانية شهرية واحدة لكل تصنيف لكل شهر - صف واحد يُستبدَل (upsert) عند أي
-- تعديل بدل تراكم صفوف قديمة لنفس الشهر. month بصيغة نصية 'YYYY-MM' (نفس
-- مبدأ التخزين النصي لسهولة الفرز/الفلترة بلا تعقيد تحويل تاريخ).
create table if not exists budgets (
  owner       text not null default 'solo',
  category_id text not null,
  month       text not null,
  amount      numeric not null default 0,
  created_at  timestamptz default now(),
  updated_at  timestamptz default now(),
  primary key (owner, category_id, month)
);
create index if not exists budgets_owner_month on budgets (owner, month);

-- أهداف ادخار مالية (مبلغ مستهدف + مبلغ حالي) - منفصلة تماماً عن جدول
-- "goals" العام (تتبّع عادات أسبوعية/شهرية/سنوية بلا مبالغ مالية إطلاقاً)
-- لأن طبيعة البيانات مختلفة جذرياً (مبلغ مستهدف/حالي لا خلايا تقويم/فترات
-- مراجعة) - قرار هندسي: دمجها في جدول goals كان سيفرض حقولاً مالية على كل
-- هدف عادة غير مالية إطلاقاً، فأُفرِد لها جدول خاص أنظف وأبسط.
create table if not exists savings_goals (
  id             text primary key,
  owner          text not null default 'solo',
  name           text not null,
  target_amount  numeric not null,
  current_amount numeric not null default 0,
  currency       text not null default 'KWD',
  created_at     timestamptz default now(),
  updated_at     timestamptz default now()
);
create index if not exists savings_goals_owner on savings_goals (owner);

-- التصنيفات الجاهزة الإحدى عشرة ثابتة في الكود (DEFAULT_BUDGET_CATEGORIES
-- في budget.js) ولا تُخزَّن كصفوف لكل مستخدم - لذا "حذف" تصنيف جاهز لا
-- يحذف صفاً فعلياً بل يسجّل معرّفه هنا كمخفي لهذا المستخدم تحديداً. قرار
-- هندسي متعمَّد: أبسط وأمتن بكثير من تحويل كل التصنيفات الجاهزة لصفوف
-- حقيقية لكل مستخدم (كان سيتطلّب seeding لكل مستخدم جديد وهجرة لكل مستخدم
-- قديم، بلا أي فائدة إضافية تُذكر مقابل هذا التعقيد).
create table if not exists hidden_budget_categories (
  owner       text not null default 'solo',
  category_id text not null,
  created_at  timestamptz default now(),
  primary key (owner, category_id)
);
create index if not exists hidden_budget_categories_owner on hidden_budget_categories (owner);

-- ===== "الفواتير الشهرية" داخل الخزنة (bills.js) =====
-- كل فاتورة توصف مرة واحدة: قيمتها ثابتة أو متغيّرة (تُطلب عند الدفع)،
-- حسابها المصدر (account_id)، تصنيفها الاختياري (نفس عمود category_id
-- النصّي المستخدم في vault_transactions - إما أحد DEFAULT_BUDGET_CATEGORIES
-- الثابتة أو معرّف من budget_categories)، وتكرارها (شهري: due_day يوم من
-- الشهر / سنوي: due_date أول تاريخ ثم يتكرر بنفس الشهر واليوم / فترة
-- مخصّصة: due_date أول تاريخ ثم + custom_interval_days كل دورة).
-- next_due_date هو مرجع الاستحقاق الوحيد المخزَّن - يُحسَب حسابياً بالكامل
-- في bills.js عند الإنشاء (computeInitialNextDueDate) ويتقدَّم حسابياً بعد
-- كل دفعة (advanceDueDate) - بلا أي دالة أو محفّز (trigger) في القاعدة،
-- بنفس مبدأ حساب رصيد vault_accounts بالكامل من الواجهة لا من القاعدة.
-- is_active يوقف تتبّع فاتورة مؤقتاً (اشتراك مجمَّد مثلاً) دون حذف تاريخها.
create table if not exists bills (
  id                    text primary key,
  owner                 text not null default 'solo',
  name                  text not null,
  amount_type           text not null default 'fixed' check (amount_type in ('fixed', 'variable')),
  amount                numeric,
  account_id            text references vault_accounts(id) on delete set null,
  category_id           text,
  recurrence            text not null default 'monthly' check (recurrence in ('monthly', 'yearly', 'custom')),
  due_day               integer check (due_day between 1 and 31),
  due_date              date,
  custom_interval_days  integer check (custom_interval_days > 0),
  next_due_date         date not null,
  is_active             boolean not null default true,
  created_at            timestamptz default now(),
  updated_at            timestamptz default now()
);
create index if not exists bills_owner on bills (owner);
create index if not exists bills_next_due on bills (owner, next_due_date);

-- سجل الدفع الفعلي لكل دورة استحقاق. due_date_for_cycle يحفظ تاريخ
-- الاستحقاق الذي كانت الفاتورة عليه لحظة الدفع (قيمة ثابتة تاريخياً - على
-- عكس bills.next_due_date المتقدِّم دائماً للأمام) - هذا ما يبقي السجل
-- الشهري لكل فاتورة عبر الأشهر صحيحاً حتى بعد تقدُّم next_due_date لدورة
-- لاحقة. transaction_id يربط الدفعة بمعاملة الخزنة الفعلية التي أُنشئت
-- تلقائياً عند الضغط على "تم الدفع" (on delete set null: حذف المعاملة
-- لاحقاً من سجل الخزنة يدوياً لا يمحو تاريخ أنها دُفعت، فقط يفصل الرابط).
create table if not exists bill_payments (
  id                  text primary key,
  owner               text not null default 'solo',
  bill_id             text not null references bills(id) on delete cascade,
  due_date_for_cycle  date not null,
  amount              numeric not null,
  paid_date           text not null,
  transaction_id      text references vault_transactions(id) on delete set null,
  created_at          timestamptz default now()
);
create index if not exists bill_payments_bill on bill_payments (bill_id);
create index if not exists bill_payments_owner on bill_payments (owner);

-- تتبّع النوم (قسم "التقارير"): صف واحد لكل مستخدم لكل تاريخ — التاريخ
-- هو يوم الاستيقاظ (بالتاريخ المحلي، localDayKey). sleep_time/wake_time
-- تُملآن إن سجّل المستخدم الوقتين، وتبقيان فارغتين إن أدخل عدد الساعات
-- مباشرة بدلاً من ذلك؛ hours محسوبة دائماً وتبقى المرجع الأساسي للعرض.
create table if not exists sleep_log (
  id          text primary key,
  owner       text not null default 'solo',
  date        text not null,
  sleep_time  text,
  wake_time   text,
  hours       numeric not null,
  created_at  timestamptz default now(),
  unique (owner, date)
);
create index if not exists sleep_log_owner_date on sleep_log (owner, date);

-- نظام الاشتراكات (المرحلة الأولى: أساس الصلاحيات فقط، بلا قفل ميزات
-- بعد). صف واحد لكل مستخدم. is_vip = عضوية دائمة مجانية لا تنتهي أبداً.
-- subscription_end تاريخ تقويمي بسيط (لا وقت ولا منطقة زمنية) يقارَن
-- بالتاريخ المحلي للمستخدم (localDayKey) في الكود، لا UTC.
-- أمان متعمّد: لا توجد أي سياسة insert/update/delete لدور authenticated
-- أدناه، فتُرفض هذه العمليات تلقائياً بمجرد تفعيل RLS — التفعيل يتم
-- حصراً يدوياً من لوحة Supabase (بصلاحية service_role التي تتجاوز RLS).
create table if not exists subscriptions (
  owner              text primary key,
  is_subscriber      boolean not null default false,
  subscription_end   date,
  is_vip             boolean not null default false,
  subscription_type  text check (subscription_type in ('monthly', 'yearly')),
  updated_at         timestamptz default now()
);

-- المرحلة الثانية: قفل فعلي على مستوى قاعدة البيانات، لا بصري فقط —
-- هذا هو المصدر الوحيد للحقيقة على الخادم، مطابق لمنطق isActiveSubscriber()
-- في src/lib/subscription.js من حيث الفكرة (VIP دائم، أو مشترك لم ينتهِ
-- اشتراكه)، لكنه يقارن بتاريخ الخادم (current_date) لأن هذا فحص صلاحية
-- خادم لا عرض واجهة. security definer عمداً: تُستدعى هذه الدالة من داخل
-- سياسات RLS نفسها على جداول لا تملك المستخدم صلاحية قراءة subscriptions
-- الخاصة بغيره أصلاً، لكن الدالة تحتاج قراءة صف اشتراكه هو تحديداً بمعزل
-- عن أي سياسة أخرى قد تمنع ذلك أثناء تقييم شرط آخر.
-- راية عامة واحدة (feature flag) للفتح المجاني المؤقت لكل الميزات لكل
-- المستخدمين (بمن فيهم الضيوف). صف واحد ثابت المعرّف 'global'. قراءة
-- عامة (anon + authenticated) حتى تعمل للضيوف غير المسجّلين أيضاً، لكن
-- بلا أي سياسة insert/update/delete — التبديل يتم حصراً من لوحة Supabase
-- (Table Editor) أو عبر SQL Editor بصلاحية owner/service_role.
create table if not exists app_flags (
  id            text primary key default 'global',
  free_for_all  boolean not null default false,
  updated_at    timestamptz default now()
);
insert into app_flags (id, free_for_all) values ('global', false) on conflict (id) do nothing;

alter table app_flags enable row level security;
drop policy if exists app_flags_public_read on app_flags;
create policy app_flags_public_read on app_flags for select to anon, authenticated using (true);

-- مفتاح أمان (Master Switch) لنظام الإشعارات المجدولة (Phase 3) - يُقرأ من
-- netlify/functions/scheduled-prayer-reminders.js قبل أي إرسال فعلي. طالما
-- false (الافتراضي)، الدالة المجدولة تُنفَّذ (كل 5 دقائق) لكن تخرج فوراً
-- بلا قراءة أي بيانات مستخدم وبلا إرسال أي شيء لأي أحد - هذا الخط الفاصل
-- الحقيقي الوحيد بين "منشور ويعمل بجدول زمني" و"يرسل فعلياً". لا سياسة
-- insert/update/delete لدور anon/authenticated (نفس نمط free_for_all
-- أعلاه) - التفعيل يدوي فقط من لوحة Supabase (SQL Editor أو Table Editor)
-- بصلاحية المالك، لا من أي مسار في التطبيق نفسه.
alter table app_flags add column if not exists prayer_reminders_live boolean not null default false;

-- إصلاح أمني (تدقيق شامل): كانت هذه الدالة تقبل check_owner كمعامل خارجي
-- حر - لكن كل استدعاء فعلي لها في هذا الملف بالكامل يمرر auth.uid()::text
-- فقط (فحص اشتراك المستخدم لنفسه دائماً)، فالمعامل لم يكن ضرورياً لأي
-- استخدام حقيقي. المشكلة: كونها security definer قابلة للاستدعاء مباشرة
-- كـRPC من العميل (Postgres يمنح EXECUTE لـPUBLIC تلقائياً عند الإنشاء ما
-- لم يُسحَب صراحة)، فكان بإمكان أي مستخدم مصادَق استدعاءها بمعرّف مستخدم
-- آخر عشوائي (`supabase.rpc('is_active_subscriber', {check_owner: 'uuid-غيري'})`)
-- ليعرف حالة اشتراك ذلك المستخدم - تسريب خصوصية يتجاوز RLS الحقيقي على
-- جدول subscriptions (الذي يقتصر أصلاً على قراءة المستخدم لصفّه هو فقط).
-- الإصلاح: إزالة المعامل نهائياً واستخدام auth.uid()::text داخلياً حصراً -
-- لا تغيير وظيفي على أي سياسة موجودة (كل الاستدعاءات كانت تمرر نفس القيمة
-- أصلاً)، لكن الدالة الآن لا يمكنها إطلاقاً الإجابة عن أي مستخدم غير
-- المتصل بالجلسة الحالية، مهما استُدعيت مباشرة.
drop function if exists is_active_subscriber(text);

create or replace function is_active_subscriber()
returns boolean
language sql
security definer
set search_path = public
stable
as $$
  select
    coalesce((select f.free_for_all from app_flags f where f.id = 'global'), false)
    or exists (
      select 1 from subscriptions s
      where s.owner = auth.uid()::text
        and (s.is_vip = true or (s.is_subscriber = true and s.subscription_end is not null and s.subscription_end >= current_date))
    );
$$;
revoke all on function is_active_subscriber() from public;
grant execute on function is_active_subscriber() to authenticated;

-- حدّ 3 مهام و5 فئات للنسخة المجانية — فحص "before insert" فقط (لا
-- يعترض تعديل مهمة/فئة موجودة أصلاً عبر upsert، لأن ON CONFLICT DO
-- UPDATE في Postgres يُشغّل مرحلة BEFORE INSERT أيضاً حتى لو انتهى الأمر
-- تحديثاً لا إدراجاً — لذلك يُستثنى الصف إن كان معرّفه موجوداً سلفاً).
create or replace function enforce_tasks_free_limit()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if is_active_subscriber() then
    return NEW;
  end if;
  if exists (select 1 from tasks where id = NEW.id) then
    return NEW;
  end if;
  if (select count(*) from tasks where owner = NEW.owner) >= 3 then
    raise exception 'FREE_TIER_TASK_LIMIT' using errcode = 'P0001';
  end if;
  return NEW;
end;
$$;

drop trigger if exists tasks_free_limit on tasks;
create trigger tasks_free_limit before insert on tasks
  for each row execute function enforce_tasks_free_limit();

create or replace function enforce_categories_free_limit()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if is_active_subscriber() then
    return NEW;
  end if;
  if exists (select 1 from categories where owner = NEW.owner and id = NEW.id) then
    return NEW;
  end if;
  if (select count(*) from categories where owner = NEW.owner) >= 5 then
    raise exception 'FREE_TIER_CATEGORY_LIMIT' using errcode = 'P0001';
  end if;
  return NEW;
end;
$$;

drop trigger if exists categories_free_limit on categories;
create trigger categories_free_limit before insert on categories
  for each row execute function enforce_categories_free_limit();

-- ============================================================
-- فهارس الأداء: هذه الجداول مفتاحها الأساسي id فقط (بدون owner)، وكل
-- قراءة تفلتر بـ owner ثم ترتّب بعمود تاريخ — بدون فهرس هنا كل تحميل
-- صفحة يفحص الجدول كاملاً (كل المستخدمين) بدل صف هذا المستخدم فقط.
-- الجداول الأخرى مفهرسة أصلاً لأن owner جزء من مفتاحها الأساسي أو من
-- قيد unique عليها. آمنة لإعادة التشغيل.
-- ============================================================
create index if not exists entries_owner_date on entries (owner, date);
create index if not exists tasks_owner_created on tasks (owner, created_at);
create index if not exists reports_owner_created on reports (owner, created_at);
create index if not exists achieve_owner_created on achieve (owner, created_at);
create index if not exists focus_sessions_owner_created on focus_sessions (owner, created_at);
create index if not exists commitments_owner_created on commitments (owner, created_at);
create index if not exists religious_tasks_owner_created on religious_tasks (owner, created_at);

-- ============================================================
-- ترقية المفاتيح لتكون مخصّصة لكل مستخدم (تمنع تصادم بيانات حسابين)
-- categories: المفتاح صار (owner, id) لأن التصنيفات الافتراضية تشترك بنفس id.
-- health_log: نزيل مفتاح id العام ونعتمد على فرادة (owner, date) للحفظ.
-- آمن لإعادة التشغيل (يستخدم drop ... if exists).
-- ============================================================
alter table categories drop constraint if exists categories_pkey;
alter table categories add primary key (owner, id);

alter table health_log drop constraint if exists health_log_pkey;

-- ============================================================
-- أمان الصفوف (RLS): عزل بيانات كل مستخدم على مستوى الخادم
-- المستخدم المسجّل بـ Google يرى بياناته فقط (owner = معرّفه).
-- الزوار غير المسجّلين (anon) ممنوعون تماماً من الوصول لأي صف عبر
-- Supabase — التطبيق يخزّن بياناتهم محلياً فقط (localStorage) ولا
-- يرسلها للسحابة إطلاقاً. لا توجد أي سياسة لدور anon هنا عمداً؛
-- بدون سياسة مطابقة، RLS يرفض الوصول افتراضياً (deny by default).
-- شغّل هذا في Supabase SQL Editor لتفعيل الحماية الكاملة.
-- إذا كانت لديك سياسات anon قديمة من نسخة سابقة من هذا الملف، هذا
-- التحديث يحذفها صراحةً (drop policy if exists) قبل ما يوقف عندها.
-- ============================================================

alter table categories enable row level security;
drop policy if exists categories_anon_solo on categories;
drop policy if exists categories_user_own on categories;
create policy categories_user_own on categories for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table entries enable row level security;
drop policy if exists entries_anon_solo on entries;
drop policy if exists entries_user_own on entries;
create policy entries_user_own on entries for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table tasks enable row level security;
drop policy if exists tasks_anon_solo on tasks;
drop policy if exists tasks_user_own on tasks;
create policy tasks_user_own on tasks for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table reports enable row level security;
drop policy if exists reports_anon_solo on reports;
drop policy if exists reports_user_own on reports;
create policy reports_user_own on reports for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table profile enable row level security;
drop policy if exists profile_anon_solo on profile;
drop policy if exists profile_user_own on profile;
create policy profile_user_own on profile for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table health_profile enable row level security;
drop policy if exists health_profile_anon_solo on health_profile;
drop policy if exists health_profile_user_own on health_profile;
create policy health_profile_user_own on health_profile for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table fitness_profile enable row level security;
drop policy if exists fitness_profile_anon_solo on fitness_profile;
drop policy if exists fitness_profile_user_own on fitness_profile;
create policy fitness_profile_user_own on fitness_profile for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table fitness_log enable row level security;
drop policy if exists fitness_log_anon_solo on fitness_log;
drop policy if exists fitness_log_user_own on fitness_log;
create policy fitness_log_user_own on fitness_log for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table workout_program enable row level security;
drop policy if exists workout_program_user_own on workout_program;
create policy workout_program_user_own on workout_program for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table workout_log enable row level security;
drop policy if exists workout_log_user_own on workout_log;
create policy workout_log_user_own on workout_log for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table user_diet_plan enable row level security;
drop policy if exists user_diet_plan_user_own on user_diet_plan;
create policy user_diet_plan_user_own on user_diet_plan for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table user_nutrition_plan enable row level security;
drop policy if exists user_nutrition_plan_user_own on user_nutrition_plan;
create policy user_nutrition_plan_user_own on user_nutrition_plan for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table mental_health_log enable row level security;
drop policy if exists mental_health_log_anon_solo on mental_health_log;
drop policy if exists mental_health_log_user_own on mental_health_log;
create policy mental_health_log_user_own on mental_health_log for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table nutrition_log enable row level security;
drop policy if exists nutrition_log_anon_solo on nutrition_log;
drop policy if exists nutrition_log_user_own on nutrition_log;
create policy nutrition_log_user_own on nutrition_log for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

-- قرار هندسي مهم (قابلية التوسع): custom_foods كانت خاصة بكل مستخدم على
-- حدة (كل مستخدم يبني نسخته الخاصة من ذاكرة الباركودات). الآن تصبح قاعدة
-- بيانات منتجات "مُجتمعية" مشتركة - أي منتج يُضاف يدوياً من أي مستخدم
-- يستفيد منه أي مستخدم آخر يبحث بنفس الباركود لاحقاً (كلما كبر عدد
-- المستخدمين، كبرت قاعدة البيانات المشتركة بلا أي جهد إضافي). القراءة
-- عامة لكل مصادَق (SELECT true) بينما الكتابة/التعديل/الحذف تبقى مقتصرة
-- على صاحب الصف فقط (owner) - لا يستطيع مستخدم تعديل أو حذف مساهمة مستخدم
-- آخر. هذا آمن لأن الجدول لا يحوي أصلاً أي بيانات شخصية حساسة عن المُساهِم
-- سوى معرّف owner نفسه (UUID لا يكشف شيئاً بمفرده)، فقط بيانات عامة عن
-- المنتج (اسم، سعرات، ماكروز...).
alter table custom_foods enable row level security;
drop policy if exists custom_foods_anon_solo on custom_foods;
drop policy if exists custom_foods_user_own on custom_foods;
drop policy if exists custom_foods_select_shared on custom_foods;
drop policy if exists custom_foods_write_own on custom_foods;
drop policy if exists custom_foods_update_own on custom_foods;
drop policy if exists custom_foods_delete_own on custom_foods;
create policy custom_foods_select_shared on custom_foods for select to authenticated using (true);
create policy custom_foods_write_own on custom_foods for insert to authenticated with check (owner = auth.uid()::text);
create policy custom_foods_update_own on custom_foods for update to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);
create policy custom_foods_delete_own on custom_foods for delete to authenticated using (owner = auth.uid()::text);

-- جدول مرجعي عام (نفس نمط app_flags): يقرؤه الجميع، ولا يملك أي سياسة
-- insert/update/delete لـ authenticated/anon - يُدار حصراً من SQL Editor.
alter table food_synonyms enable row level security;
drop policy if exists food_synonyms_public_read on food_synonyms;
create policy food_synonyms_public_read on food_synonyms for select to anon, authenticated using (true);

insert into food_synonyms (term_ar, term_en, canonical_term) values
  ('موز', 'banana', 'Banana'),
  ('تفاح', 'apple', 'Apple'),
  ('حليب', 'milk', 'Milk'),
  ('بيض', 'egg', 'Egg'),
  ('دجاج', 'chicken', 'Chicken'),
  ('لحم', 'meat', 'Beef'),
  ('رز', 'rice', 'Rice'),
  ('أرز', 'rice', 'Rice'),
  ('خبز', 'bread', 'Bread'),
  ('تمر', 'dates', 'Dates'),
  ('عدس', 'lentils', 'Lentils'),
  ('برتقال', 'orange', 'Orange'),
  ('بطاطا', 'potato', 'Potato'),
  ('بطاطس', 'potato', 'Potato'),
  ('طماطم', 'tomato', 'Tomato'),
  ('جبن', 'cheese', 'Cheese'),
  ('زبادي', 'yogurt', 'Yogurt'),
  ('سمك', 'fish', 'Fish'),
  ('عسل', 'honey', 'Honey'),
  ('شوفان', 'oats', 'Oats'),
  ('مكسرات', 'nuts', 'Nuts'),
  ('لوز', 'almonds', 'Almonds'),
  ('فراولة', 'strawberry', 'Strawberry'),
  ('عنب', 'grapes', 'Grapes'),
  ('خيار', 'cucumber', 'Cucumber'),
  ('جزر', 'carrot', 'Carrot'),
  ('سبانخ', 'spinach', 'Spinach'),
  ('قهوة', 'coffee', 'Coffee'),
  ('شاي', 'tea', 'Tea'),
  ('عصير', 'juice', 'Juice')
on conflict (term_ar) do nothing;

-- توسيع جدول المرادفات (نفس الجدول القائم أعلاه، لا تعديل بنيوي - مجرد
-- صفوف إضافية) ليغطي الأطعمة الأساسية الجديدة المضافة في generic-foods.js،
-- تحسيناً لمسار البحث الثانوي (Open Food Facts) عندما لا يُعثر على نتيجة
-- محلية أو من custom_foods. term_ar فريد (unique) فلا خطر تعارض مع الدفعة
-- الأولى أعلاه.
insert into food_synonyms (term_ar, term_en, canonical_term) values
  ('خس', 'lettuce', 'Lettuce'),
  ('بصل', 'onion', 'Onion'),
  ('بسمتي', 'basmati', 'Basmati rice'),
  ('توست', 'toast', 'Toast bread'),
  ('صمون', 'pita', 'Pita bread'),
  ('معكرونة', 'pasta', 'Pasta'),
  ('باستا', 'pasta', 'Pasta'),
  ('برغل', 'bulgur', 'Bulgur'),
  ('كينوا', 'quinoa', 'Quinoa'),
  ('فخذ دجاج', 'chicken thigh', 'Chicken thigh'),
  ('غنم', 'lamb', 'Lamb'),
  ('خروف', 'mutton', 'Lamb'),
  ('سلمون', 'salmon', 'Salmon'),
  ('تونة', 'tuna', 'Tuna'),
  ('بلطي', 'tilapia', 'Tilapia'),
  ('روبيان', 'shrimp', 'Shrimp'),
  ('جمبري', 'prawns', 'Shrimp'),
  ('بروكلي', 'broccoli', 'Broccoli'),
  ('فلفل', 'bell pepper', 'Bell pepper'),
  ('باذنجان', 'eggplant', 'Eggplant'),
  ('كوسا', 'zucchini', 'Zucchini'),
  ('كوسة', 'zucchini', 'Zucchini'),
  ('مانجو', 'mango', 'Mango'),
  ('بطيخ', 'watermelon', 'Watermelon'),
  ('رمان', 'pomegranate', 'Pomegranate'),
  ('كيوي', 'kiwi', 'Kiwi'),
  ('حمص', 'chickpeas', 'Chickpeas'),
  ('فول', 'fava beans', 'Fava beans'),
  ('فاصوليا', 'kidney beans', 'Kidney beans'),
  ('لبن', 'buttermilk', 'Buttermilk'),
  ('كاجو', 'cashews', 'Cashews'),
  ('فستق', 'pistachios', 'Pistachios'),
  ('فول سوداني', 'peanuts', 'Peanuts'),
  ('جوز', 'walnuts', 'Walnuts'),
  ('زيت زيتون', 'olive oil', 'Olive oil'),
  ('سمن', 'ghee', 'Ghee'),
  ('كولا', 'cola', 'Cola')
on conflict (term_ar) do nothing;

-- إصلاح: البحث العربي كان يفشل حتى لما تكون الكلمة الأساسية موجودة فعلاً في
-- الجدول (مثلاً "دجاج" موجودة)، لأن lookupFoodSynonym() يطابق النص كاملاً
-- (.eq) لا جزئياً - فأي عبارة موصوفة كـ"دجاج مشوي" أو "بيض مسلوق" لن تُطابَق
-- أبداً ما لم تكن هي نفسها صفاً مستقلاً هنا. هذه الدفعة تضيف: (أ) عبارات
-- موصوفة شائعة (طريقة الطهي/الصفة + الطعام) و(ب) أطعمة ولحوم/أسماك/خضروات/
-- فواكه ووجبات خليجية/عربية شائعة أخرى غير مغطاة في الدفعتين أعلاه. لا تُبطئ
-- البحث - القاموس يبقى أول مسار فوري كما هو، وهذه الدفعة توسّعه فقط. الطبقة
-- الاحتياطية الذكية عبر Gemini (translateFoodTermForUsda في nutrition.js)
-- تبقى الحل العام لأي عبارة مستقبلية غير مغطاة هنا.
insert into food_synonyms (term_ar, term_en, canonical_term) values
  -- عبارات موصوفة شائعة (صفة/طريقة طهي + طعام) - هذه أهم إضافة لأنها أكثر
  -- ما يكتبه المستخدمون فعلياً في البحث، لا الكلمة المفردة وحدها
  ('دجاج مشوي', 'grilled chicken', 'Chicken, broilers or fryers, breast, meat only, cooked, grilled'),
  ('دجاج مقلي', 'fried chicken', 'Chicken, broilers or fryers, breast, meat only, cooked, fried'),
  ('دجاج مسلوق', 'boiled chicken', 'Chicken, broilers or fryers, breast, meat only, cooked, boiled'),
  ('صدر دجاج', 'chicken breast', 'Chicken breast'),
  ('صدور دجاج', 'chicken breast', 'Chicken breast'),
  ('ورك دجاج', 'chicken thigh', 'Chicken thigh'),
  ('جناح دجاج', 'chicken wing', 'Chicken wing'),
  ('أجنحة دجاج', 'chicken wings', 'Chicken wings'),
  ('بيض مسلوق', 'boiled egg', 'Egg, whole, boiled'),
  ('بيض مقلي', 'fried egg', 'Egg, whole, fried'),
  ('بيض مخفوق', 'scrambled egg', 'Egg, whole, scrambled'),
  ('بياض بيض', 'egg white', 'Egg white'),
  ('صفار بيض', 'egg yolk', 'Egg yolk'),
  ('لحم مشوي', 'grilled meat', 'Beef, grilled'),
  ('لحم مقلي', 'fried meat', 'Beef, fried'),
  ('لحم مسلوق', 'boiled meat', 'Beef, boiled'),
  ('لحم مفروم', 'ground beef', 'Ground beef'),
  ('كباب', 'kebab', 'Beef kebab'),
  ('شيش طاووق', 'chicken shish tawook', 'Grilled chicken skewers'),
  ('سمك مشوي', 'grilled fish', 'Fish, grilled'),
  ('سمك مقلي', 'fried fish', 'Fish, fried'),
  ('أرز أبيض', 'white rice', 'White rice, cooked'),
  ('أرز بني', 'brown rice', 'Brown rice, cooked'),
  ('أرز بسمتي', 'basmati rice', 'Basmati rice, cooked'),
  ('خبز أبيض', 'white bread', 'White bread'),
  ('خبز أسمر', 'whole wheat bread', 'Whole wheat bread'),
  ('خبز بر', 'whole wheat bread', 'Whole wheat bread'),
  ('حليب كامل الدسم', 'whole milk', 'Whole milk'),
  ('حليب قليل الدسم', 'low fat milk', 'Low fat milk'),
  ('حليب خالي الدسم', 'skim milk', 'Skim milk'),
  -- لحوم ودواجن وأسماك إضافية
  ('لحم بقري', 'beef', 'Beef'),
  ('لحم ضأن', 'lamb', 'Lamb'),
  ('لحم إبل', 'camel meat', 'Camel meat'),
  ('كبدة', 'liver', 'Liver'),
  ('كبد', 'liver', 'Liver'),
  ('نقانق', 'sausage', 'Sausage'),
  ('سجق', 'sausage', 'Sausage'),
  ('هوت دوج', 'hot dog', 'Hot dog'),
  ('برجر', 'burger patty', 'Beef burger patty'),
  ('هامبرغر', 'hamburger', 'Hamburger'),
  ('ديك رومي', 'turkey', 'Turkey'),
  ('حبار', 'squid', 'Squid'),
  ('سلطعون', 'crab', 'Crab'),
  ('محار', 'oyster', 'Oyster'),
  ('هامور', 'grouper', 'Grouper'),
  ('زبيدي', 'pomfret', 'Pomfret'),
  -- خضروات وفواكه إضافية
  ('ثوم', 'garlic', 'Garlic'),
  ('فلفل أخضر', 'green pepper', 'Green pepper'),
  ('فلفل أحمر', 'red pepper', 'Red pepper'),
  ('فلفل حار', 'chili pepper', 'Chili pepper'),
  ('قرنبيط', 'cauliflower', 'Cauliflower'),
  ('ملفوف', 'cabbage', 'Cabbage'),
  ('كرنب', 'cabbage', 'Cabbage'),
  ('فطر', 'mushroom', 'Mushroom'),
  ('عيش الغراب', 'mushroom', 'Mushroom'),
  ('ذرة', 'corn', 'Corn'),
  ('بازلاء', 'peas', 'Peas'),
  ('بامية', 'okra', 'Okra'),
  ('لفت', 'turnip', 'Turnip'),
  ('فجل', 'radish', 'Radish'),
  ('كرفس', 'celery', 'Celery'),
  ('بقدونس', 'parsley', 'Parsley'),
  ('نعناع', 'mint', 'Mint'),
  ('أفوكادو', 'avocado', 'Avocado'),
  ('أناناس', 'pineapple', 'Pineapple'),
  ('خوخ', 'peach', 'Peach'),
  ('مشمش', 'apricot', 'Apricot'),
  ('كمثرى', 'pear', 'Pear'),
  ('إجاص', 'pear', 'Pear'),
  ('كرز', 'cherry', 'Cherry'),
  ('جوافة', 'guava', 'Guava'),
  ('ليمون', 'lemon', 'Lemon'),
  ('يوسفي', 'tangerine', 'Tangerine'),
  ('مندرين', 'mandarin', 'Mandarin'),
  -- أطباق ووجبات خليجية/عربية شائعة
  ('كبسة', 'kabsa', 'Kabsa (rice and meat dish)'),
  ('مندي', 'mandi', 'Mandi (rice and meat dish)'),
  ('مجبوس', 'machboos', 'Machboos (rice and meat dish)'),
  ('برياني', 'biryani', 'Biryani'),
  ('حمص بطحينة', 'hummus', 'Hummus'),
  ('متبل', 'baba ghanoush', 'Baba ghanoush'),
  ('تبولة', 'tabbouleh', 'Tabbouleh'),
  ('فتوش', 'fattoush', 'Fattoush'),
  ('ورق عنب', 'stuffed grape leaves', 'Stuffed grape leaves'),
  ('محشي', 'stuffed vegetables', 'Stuffed vegetables'),
  ('شاورما', 'shawarma', 'Shawarma'),
  ('فلافل', 'falafel', 'Falafel'),
  ('سمبوسة', 'samosa', 'Samosa'),
  ('مقلوبة', 'maqluba', 'Maqluba (upside-down rice dish)'),
  ('ملوخية', 'molokhia', 'Molokhia'),
  ('عدس شوربة', 'lentil soup', 'Lentil soup'),
  ('شوربة عدس', 'lentil soup', 'Lentil soup'),
  ('كنافة', 'kunafa', 'Kunafa'),
  ('بقلاوة', 'baklava', 'Baklava'),
  ('لقيمات', 'luqaimat', 'Luqaimat (sweet dumplings)'),
  ('جريش', 'jareesh', 'Jareesh (cracked wheat dish)'),
  ('هريس', 'harees', 'Harees (wheat and meat dish)'),
  ('بلح الشام', 'balah el sham', 'Balah el sham (fried pastry)')
on conflict (term_ar) do nothing;

alter table water_log enable row level security;
drop policy if exists water_log_anon_solo on water_log;
drop policy if exists water_log_user_own on water_log;
create policy water_log_user_own on water_log for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

-- المرحلة الثانية: "أنجز" ميزة مدفوعة — لا يكفي إخفاؤها في الواجهة، إذ
-- يستطيع مستخدم غير مشترك يتلاعب بالطلبات مباشرة القراءة/الكتابة هنا
-- لولا هذا الشرط في RLS نفسه.
alter table achieve enable row level security;
drop policy if exists achieve_anon_solo on achieve;
drop policy if exists achieve_user_own on achieve;
create policy achieve_user_own on achieve for all to authenticated
  using (owner = auth.uid()::text and is_active_subscriber())
  with check (owner = auth.uid()::text and is_active_subscriber());

alter table focus_sessions enable row level security;
drop policy if exists focus_sessions_anon_solo on focus_sessions;
drop policy if exists focus_sessions_user_own on focus_sessions;
create policy focus_sessions_user_own on focus_sessions for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table commitments enable row level security;
drop policy if exists commitments_anon_solo on commitments;
drop policy if exists commitments_user_own on commitments;
create policy commitments_user_own on commitments for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table prayer_log enable row level security;
drop policy if exists prayer_log_anon_solo on prayer_log;
drop policy if exists prayer_log_user_own on prayer_log;
create policy prayer_log_user_own on prayer_log for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table religious_tasks enable row level security;
drop policy if exists religious_tasks_anon_solo on religious_tasks;
drop policy if exists religious_tasks_user_own on religious_tasks;
create policy religious_tasks_user_own on religious_tasks for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table gamify enable row level security;
drop policy if exists gamify_anon_solo on gamify;
drop policy if exists gamify_user_own on gamify;
create policy gamify_user_own on gamify for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

-- إصلاح خلل حقيقي (تقرير: "المستوى رجع فجأة لمستوى منخفض بدل الاستمرار
-- بالتصاعد"): كانت كل زيادة/نقصان نقاط تُحسَب بالكامل بجانب العميل (القيمة
-- الحالية بذاكرة React + n) ثم تُكتَب كقيمة مطلقة فوق عمود points (upsert)،
-- بلا أي زيادة ذرية ولا إعادة مزامنة دورية بعد التحميل الأول. أي تبويب/جهاز
-- ثانٍ لنفس الحساب بحالة قديمة بالذاكرة (تبويب تُرك مفتوحاً طويلاً، أو جهاز
-- لم يُحدَّث بعد) كان يكتب فوق الرصيد الحقيقي بـ"قيمته القديمة + n" الخاصة
-- به، فيمحو كل تقدّم حصل بمكان آخر منذ ذلك الحين - وحساب المستوى نفسه
-- (getLevel بـhelpers.js) سليم تماماً وبلا حد أعلى أو إعادة تعيين، المشكلة
-- كانت في مصدر رقم النقاط نفسه لا في طريقة حساب المستوى منه. هذه الدالة
-- تُنفِّذ الزيادة/النقصان بجملة SQL ذرية واحدة (points = points + delta)
-- مباشرة بالقاعدة بدل قراءة-ثم-كتابة من العميل، وتُرجع الرصيد الحقيقي بعد
-- التحديث - يُستدعى عبر supabase.rpc("increment_gamify_points", ...) من
-- store.js (incrementGamifyPoints)، بديلاً عن upsert المطلق القديم.
create or replace function increment_gamify_points(p_delta integer)
returns integer
language plpgsql security definer set search_path = public
as $$
declare
  new_points integer;
  p_owner text := auth.uid()::text;
begin
  if p_owner is null then
    raise exception 'NOT_AUTHENTICATED' using errcode = 'P0001';
  end if;
  insert into gamify (owner, points)
  values (p_owner, greatest(p_delta, 0))
  on conflict (owner) do update
    set points = greatest(gamify.points + p_delta, 0),
        updated_at = now()
  returning points into new_points;
  return new_points;
end;
$$;
grant execute on function increment_gamify_points(integer) to authenticated;

alter table mandatory_log enable row level security;
drop policy if exists mandatory_log_anon_solo on mandatory_log;
drop policy if exists mandatory_log_user_own on mandatory_log;
create policy mandatory_log_user_own on mandatory_log for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table azkar_log enable row level security;
drop policy if exists azkar_log_anon_solo on azkar_log;
drop policy if exists azkar_log_user_own on azkar_log;
create policy azkar_log_user_own on azkar_log for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table quran_progress enable row level security;
drop policy if exists quran_progress_anon_solo on quran_progress;
drop policy if exists quran_progress_user_own on quran_progress;
create policy quran_progress_user_own on quran_progress for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table points_log enable row level security;
drop policy if exists points_log_anon_solo on points_log;
drop policy if exists points_log_user_own on points_log;
create policy points_log_user_own on points_log for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table istighfar enable row level security;
drop policy if exists istighfar_anon_solo on istighfar;
drop policy if exists istighfar_user_own on istighfar;
create policy istighfar_user_own on istighfar for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table health_log enable row level security;
drop policy if exists health_log_anon_solo on health_log;
drop policy if exists health_log_user_own on health_log;
create policy health_log_user_own on health_log for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

-- المرحلة الثانية: "مساعد" ميزة مدفوعة (نفس مبرر achieve أعلاه).
alter table chat_messages enable row level security;
drop policy if exists chat_messages_anon_solo on chat_messages;
drop policy if exists chat_messages_user_own on chat_messages;
create policy chat_messages_user_own on chat_messages for all to authenticated
  using (owner = auth.uid()::text and is_active_subscriber())
  with check (owner = auth.uid()::text and is_active_subscriber());

alter table adhkar_progress enable row level security;
drop policy if exists adhkar_progress_anon_solo on adhkar_progress;
drop policy if exists adhkar_progress_user_own on adhkar_progress;
create policy adhkar_progress_user_own on adhkar_progress for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

alter table tips_log enable row level security;
drop policy if exists tips_log_anon_solo on tips_log;
drop policy if exists tips_log_user_own on tips_log;
create policy tips_log_user_own on tips_log for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

-- المرحلة الثانية: "أهداف" ميزة مدفوعة (نفس مبرر achieve أعلاه).
alter table goals enable row level security;
drop policy if exists goals_anon_solo on goals;
drop policy if exists goals_user_own on goals;
create policy goals_user_own on goals for all to authenticated
  using (owner = auth.uid()::text and is_active_subscriber())
  with check (owner = auth.uid()::text and is_active_subscriber());

-- المرحلة الثانية: "خزنة" ميزة مدفوعة (نفس مبرر achieve أعلاه).
alter table vault enable row level security;
drop policy if exists vault_anon_solo on vault;
drop policy if exists vault_user_own on vault;
create policy vault_user_own on vault for all to authenticated
  using (owner = auth.uid()::text and is_active_subscriber())
  with check (owner = auth.uid()::text and is_active_subscriber());

alter table vault_transactions enable row level security;
drop policy if exists vault_transactions_anon_solo on vault_transactions;
drop policy if exists vault_transactions_user_own on vault_transactions;
create policy vault_transactions_user_own on vault_transactions for all to authenticated
  using (owner = auth.uid()::text and is_active_subscriber())
  with check (owner = auth.uid()::text and is_active_subscriber());

-- بيانات مالية حسّاسة جداً - عزل صارم بلا أي استثناء (لا anon، لا قراءة
-- مشتركة كـcustom_foods) + نفس بوابة is_active_subscriber() المطبَّقة على
-- vault/vault_transactions أعلاه، حتى لا يقدر مستخدم غير مشترك الوصول
-- لهذه الجداول الجديدة مباشرة عبر تلاعب بالطلبات رغم أن الواجهة تحجبها.
alter table vault_accounts enable row level security;
drop policy if exists vault_accounts_user_own on vault_accounts;
create policy vault_accounts_user_own on vault_accounts for all to authenticated
  using (owner = auth.uid()::text and is_active_subscriber())
  with check (owner = auth.uid()::text and is_active_subscriber());

alter table budget_categories enable row level security;
drop policy if exists budget_categories_user_own on budget_categories;
create policy budget_categories_user_own on budget_categories for all to authenticated
  using (owner = auth.uid()::text and is_active_subscriber())
  with check (owner = auth.uid()::text and is_active_subscriber());

alter table budgets enable row level security;
drop policy if exists budgets_user_own on budgets;
create policy budgets_user_own on budgets for all to authenticated
  using (owner = auth.uid()::text and is_active_subscriber())
  with check (owner = auth.uid()::text and is_active_subscriber());

alter table savings_goals enable row level security;
drop policy if exists savings_goals_user_own on savings_goals;
create policy savings_goals_user_own on savings_goals for all to authenticated
  using (owner = auth.uid()::text and is_active_subscriber())
  with check (owner = auth.uid()::text and is_active_subscriber());

alter table hidden_budget_categories enable row level security;
drop policy if exists hidden_budget_categories_user_own on hidden_budget_categories;
create policy hidden_budget_categories_user_own on hidden_budget_categories for all to authenticated
  using (owner = auth.uid()::text and is_active_subscriber())
  with check (owner = auth.uid()::text and is_active_subscriber());

-- "الفواتير الشهرية": بيانات مالية حسّاسة جداً - نفس بوابة عزل الخزنة
-- (owner=auth.uid() + is_active_subscriber()) بلا أي استثناء.
alter table bills enable row level security;
drop policy if exists bills_user_own on bills;
create policy bills_user_own on bills for all to authenticated
  using (owner = auth.uid()::text and is_active_subscriber())
  with check (owner = auth.uid()::text and is_active_subscriber());

alter table bill_payments enable row level security;
drop policy if exists bill_payments_user_own on bill_payments;
create policy bill_payments_user_own on bill_payments for all to authenticated
  using (owner = auth.uid()::text and is_active_subscriber())
  with check (owner = auth.uid()::text and is_active_subscriber());

-- المرحلة الثانية: تتبّع النوم (ضمن "التقارير") ميزة مدفوعة (نفس مبرر
-- achieve أعلاه). ملاحظة: entries/focus_sessions/categories التي
-- تعرضها بقية "التقارير" تبقى بلا قفل RLS لأنها مشتركة مع ميزات مجانية
-- (اليوم، تركيز)، فالقفل هناك يكون في الواجهة فقط، لا هنا.
alter table sleep_log enable row level security;
drop policy if exists sleep_log_anon_solo on sleep_log;
drop policy if exists sleep_log_user_own on sleep_log;
create policy sleep_log_user_own on sleep_log for all to authenticated
  using (owner = auth.uid()::text and is_active_subscriber())
  with check (owner = auth.uid()::text and is_active_subscriber());

-- عمداً: سياسة قراءة فقط، بلا أي "with check" أو سياسة insert/update/
-- delete — المستخدم يرى حالة اشتراكه ولا يقدر يعدّلها بأي شكل من
-- الواجهة أو الشبكة مهما فعل، لا الآن ولا لاحقاً ما دامت هذه السياسة
-- الوحيدة قائمة.
alter table subscriptions enable row level security;
drop policy if exists subscriptions_anon_solo on subscriptions;
drop policy if exists subscriptions_select_own on subscriptions;
create policy subscriptions_select_own on subscriptions for select to authenticated using (owner = auth.uid()::text);

-- =====================================================================
-- "جروبات الدراسة" (تحديات اجتماعية) — أول ميزة تشارك بيانات بين مستخدمين
-- في مسار. مبدأ التصميم الأمني: RLS وحدها لا تكفي لتقييد "أعمدة" معيّنة
-- (RLS تقيّد صفوفاً فقط) — لذا بدل منح أعضاء الجروب صلاحية قراءة مباشرة
-- على focus_sessions/fitness_log/profile (وهذا كان سيكشف كل عمود فيها:
-- ملاحظات، فئات، عن نفسي، هوايات...)، نُنشئ جدولين "مرآة" ضيّقين جداً
-- (group_daily_stats و group_shared_profile) لا يحتويان فعلياً على أي
-- عمود سوى الاسم/دقائق الدراسة/إنجاز الرياضة، ونُبقيهما متزامنين تلقائياً
-- عبر Triggers من الجداول الحقيقية. هكذا حتى لو نفّذ أحد استعلاماً مباشراً
-- (select *) على هذه الجداول، لا يوجد فيها أصلاً أي بيانات حساسة ليراها.
-- =====================================================================

create table if not exists study_groups (
  id           uuid primary key default gen_random_uuid(),
  name         text not null,
  owner        text not null,
  invite_code  text unique not null default substr(md5(random()::text || clock_timestamp()::text), 1, 8),
  created_at   timestamptz default now()
);
-- حماية كود الدعوة (الدفعة الرابعة): حد اختياري لعدد مرات الاستخدام
-- وصلاحية زمنية اختيارية - كلاهما NULL افتراضياً (بلا حد/بلا انتهاء)، حتى
-- لا يتأثر أي جروب موجود مسبقاً بأي تقييد لم يفعّله صاحبه صراحة.
alter table study_groups add column if not exists invite_max_uses integer;
alter table study_groups add column if not exists invite_uses_count integer not null default 0;
alter table study_groups add column if not exists invite_expires_at timestamptz;

create table if not exists group_members (
  group_id     uuid not null references study_groups(id) on delete cascade,
  member_owner text not null,
  joined_at    timestamptz default now(),
  primary key (group_id, member_owner)
);

-- جدولا "مرآة" ضيّقان: كل عمود فيهما مُصرَّح بمشاركته صراحة في الطلب. لا
-- سياسة insert/update/delete لهما أدناه عمداً — الكتابة الوحيدة المسموحة
-- فيهما تأتي من Triggers أمنية (security definer) تتجاوز RLS داخلياً، لذا
-- لا يقدر أي مستخدم (ولا حتى صاحب الصف نفسه) الكتابة المباشرة فيهما.
create table if not exists group_shared_profile (
  owner       text primary key,
  name        text default '',
  updated_at  timestamptz default now()
);

create table if not exists group_daily_stats (
  owner          text not null,
  date           text not null,
  study_minutes  integer not null default 0,
  workout_done   boolean not null default false,
  updated_at     timestamptz default now(),
  primary key (owner, date)
);

-- عند إنشاء جروب، يُضاف صاحبه كعضو أول تلقائياً.
create or replace function add_group_owner_as_member()
returns trigger
language plpgsql security definer set search_path = public
as $$
begin
  insert into group_members (group_id, member_owner) values (new.id, new.owner);
  return new;
end;
$$;
drop trigger if exists study_groups_add_owner on study_groups;
create trigger study_groups_add_owner
  after insert on study_groups
  for each row execute function add_group_owner_as_member();

-- الحد الأقصى 10 أعضاء لكل جروب. security definer ضروري هنا: بدونه، عدّ
-- الأعضاء الحاليين قد يفشل بصمت بسبب RLS على group_members نفسه (المستخدم
-- المنضم حديثاً لا يملك بعد صلاحية رؤية أعضاء الجروب).
create or replace function enforce_group_member_limit()
returns trigger
language plpgsql security definer set search_path = public
as $$
declare
  current_count integer;
begin
  select count(*) into current_count from group_members where group_id = new.group_id;
  if current_count >= 10 then
    raise exception 'GROUP_MEMBER_LIMIT_REACHED' using errcode = 'P0001';
  end if;
  return new;
end;
$$;
drop trigger if exists group_members_limit on group_members;
create trigger group_members_limit
  before insert on group_members
  for each row execute function enforce_group_member_limit();

-- مزامنة الاسم من profile.name إلى المرآة العامة عند أي تغيير له فقط.
create or replace function sync_group_shared_profile()
returns trigger
language plpgsql security definer set search_path = public
as $$
begin
  insert into group_shared_profile (owner, name, updated_at)
  values (new.owner, new.name, now())
  on conflict (owner) do update set name = excluded.name, updated_at = now();
  return new;
end;
$$;
drop trigger if exists profile_sync_group_shared on profile;
create trigger profile_sync_group_shared
  after insert or update of name on profile
  for each row execute function sync_group_shared_profile();

-- مزامنة مجموع دقائق التركيز/الدراسة لليوم المتأثر من focus_sessions
-- (إضافة/تعديل/حذف جلسة تُعيد حساب المجموع الصحيح لذلك اليوم فقط).
create or replace function sync_group_daily_stats_focus()
returns trigger
language plpgsql security definer set search_path = public
as $$
declare
  target_owner text := coalesce(new.owner, old.owner);
  target_date  text := coalesce(new.date, old.date);
  total_minutes integer;
begin
  select coalesce(sum(minutes), 0) into total_minutes
  from focus_sessions where owner = target_owner and date = target_date;

  insert into group_daily_stats (owner, date, study_minutes, updated_at)
  values (target_owner, target_date, total_minutes, now())
  on conflict (owner, date) do update set study_minutes = excluded.study_minutes, updated_at = now();
  return coalesce(new, old);
end;
$$;
drop trigger if exists focus_sessions_sync_group_stats on focus_sessions;
create trigger focus_sessions_sync_group_stats
  after insert or update or delete on focus_sessions
  for each row execute function sync_group_daily_stats_focus();

-- مزامنة حالة إنجاز تمرين اليوم من fitness_log لنفس اليوم المتأثر فقط.
create or replace function sync_group_daily_stats_fitness()
returns trigger
language plpgsql security definer set search_path = public
as $$
declare
  target_owner text := coalesce(new.owner, old.owner);
  target_date  text := coalesce(new.date, old.date);
  is_done boolean;
begin
  select coalesce(day_completed, false) into is_done
  from fitness_log where owner = target_owner and date = target_date;

  insert into group_daily_stats (owner, date, workout_done, updated_at)
  values (target_owner, target_date, coalesce(is_done, false), now())
  on conflict (owner, date) do update set workout_done = excluded.workout_done, updated_at = now();
  return coalesce(new, old);
end;
$$;
drop trigger if exists fitness_log_sync_group_stats on fitness_log;
create trigger fitness_log_sync_group_stats
  after insert or update or delete on fitness_log
  for each row execute function sync_group_daily_stats_fitness();

-- تعبئة أولية (Backfill) لمرة واحدة: الـTriggers أعلاه تُزامن فقط عند أي
-- كتابة جديدة على profile/focus_sessions/fitness_log بعد هذه اللحظة. بدون
-- هذا الـBackfill، مستخدم حالي لديه اسم محفوظ مسبقاً أو نشاط اليوم مسجَّل
-- مسبقاً لن يظهر اسمه/رقمه في أي جروب حتى يُعدِّل ملفه أو يسجّل نشاطاً
-- جديداً اليوم. آمن لإعادة التنفيذ (on conflict do update).
insert into group_shared_profile (owner, name, updated_at)
select owner, name, now() from profile where name is not null and name <> ''
on conflict (owner) do update set name = excluded.name, updated_at = now();

insert into group_daily_stats (owner, date, study_minutes, updated_at)
select owner, date, coalesce(sum(minutes), 0), now()
from focus_sessions group by owner, date
on conflict (owner, date) do update set study_minutes = excluded.study_minutes, updated_at = now();

insert into group_daily_stats (owner, date, workout_done, updated_at)
select owner, date, coalesce(day_completed, false), now()
from fitness_log
on conflict (owner, date) do update set workout_done = excluded.workout_done, updated_at = now();

-- عرض معلومات جروب (الاسم فقط) بحسب رمز الدعوة قبل الانضمام إليه فعلياً.
-- لازم كدالة security definer ضيّقة بدل تخفيف RLS على study_groups نفسه:
-- تجاوز RLS هنا آمن لأنها لا تُعيد سوى id/name، ولا تكشف أي جروب لا يملك
-- الطالب رمز دعوته الصحيح (البحث بالتساوي التام على invite_code فقط).
-- الدفعة الرابعة: أضيف expired/exhausted لإرجاع سبب واضح فوراً عند
-- الاستعلام (بدل رسالة "غير صحيح" عامة) - التوقيع تغيّر (أعمدة إضافية في
-- returns table) لذا يجب حذف الدالة القديمة أولاً (CREATE OR REPLACE لا
-- يقبل تغيير شكل الإرجاع).
drop function if exists get_group_by_invite_code(text);
create or replace function get_group_by_invite_code(code text)
returns table(id uuid, name text, expired boolean, exhausted boolean)
language sql security definer set search_path = public stable
as $$
  select sg.id, sg.name,
    (sg.invite_expires_at is not null and sg.invite_expires_at < now()) as expired,
    (sg.invite_max_uses is not null and sg.invite_uses_count >= sg.invite_max_uses) as exhausted
  from study_groups sg where sg.invite_code = code;
$$;

-- إنشاء كود دعوة جديد (يُبطل القديم فوراً لأن invite_code فريد، ويصفّر
-- عدّاد الاستخدام) - متاحة لصاحب الجروب فقط، بفحص صريح داخل الدالة نفسها
-- (وليس بالاعتماد على RLS خارجي) لأنها security definer تتجاوز RLS أصلاً.
create or replace function regenerate_invite_code(p_group_id uuid)
returns text
language plpgsql security definer set search_path = public
as $$
declare
  new_code text;
begin
  if not exists (select 1 from study_groups where id = p_group_id and owner = auth.uid()::text) then
    raise exception 'NOT_GROUP_OWNER' using errcode = 'P0001';
  end if;
  new_code := substr(md5(random()::text || clock_timestamp()::text), 1, 8);
  update study_groups set invite_code = new_code, invite_uses_count = 0 where id = p_group_id;
  return new_code;
end;
$$;

-- تُفرض قيود كود الدعوة هنا أيضاً (لا فقط عند get_group_by_invite_code)
-- حتى تبقى نافذة مهما كان مسار الإدراج - "بغض النظر عن صحته الظاهرية".
-- تُستثنى عضوية المالك التلقائية (عند إنشاء الجروب) لأنها ليست انضماماً
-- عبر كود دعوة أصلاً.
create or replace function enforce_invite_code_validity()
returns trigger
language plpgsql security definer set search_path = public
as $$
declare
  grp record;
begin
  select owner, invite_max_uses, invite_uses_count, invite_expires_at
  into grp from study_groups where id = new.group_id;

  if new.member_owner = grp.owner then
    return new;
  end if;

  if grp.invite_expires_at is not null and grp.invite_expires_at < now() then
    raise exception 'INVITE_EXPIRED' using errcode = 'P0001';
  end if;
  if grp.invite_max_uses is not null and grp.invite_uses_count >= grp.invite_max_uses then
    raise exception 'INVITE_EXHAUSTED' using errcode = 'P0001';
  end if;

  update study_groups set invite_uses_count = invite_uses_count + 1 where id = new.group_id;
  return new;
end;
$$;
drop trigger if exists group_members_invite_validity on group_members;
create trigger group_members_invite_validity
  before insert on group_members
  for each row execute function enforce_invite_code_validity();

-- دالتا مساعدة (security definer) لفحص العضوية داخل سياسات RLS نفسها.
-- السبب: أي سياسة RLS على group_members تستعلم على group_members نفسه
-- (لمعرفة "هل أنا عضو في هذا الجروب؟") تسبب "infinite recursion detected
-- in policy" فعلياً عند التنفيذ — تحقّقنا من هذا محلياً، وليس افتراضاً
-- نظرياً: لأن أي سياسة permissive إضافية تُقيَّم دائماً (لا يوجد "قصر
-- تقييم" عند أول سياسة تنطبق)، فتقييم سياسة "أرى زملائي" يستدعي استعلاماً
-- جديداً على نفس الجدول، الذي يُعاد تقييم سياساته بما فيها نفس السياسة،
-- إلخ إلى ما لا نهاية. الحل: تفويض فحص العضوية لدالة security definer
-- (تُنفَّذ بصلاحية مالكها الذي يتجاوز RLS تلقائياً بلا حاجة لتفعيل أي شيء
-- إضافي، تماماً كبقية الدوال أعلاه)، بحيث لا تتكرر RLS داخل تنفيذها.
-- إصلاح أمني (نفس فئة خلل is_active_subscriber أعلاه): كانت p_owner معاملاً
-- خارجياً حراً، وكل استدعاء فعلي لها في هذا الملف يمرر auth.uid()::text
-- فقط. أي مستخدم مصادَق كان يقدر يستدعيها مباشرة كـRPC بمعرّف مستخدم آخر
-- ومعرّف جروب يعرفه (أو يخمّنه) ليعرف هل ذلك المستخدم عضو في ذلك الجروب -
-- تجاوز لسياسة group_members الحقيقية التي تقتصر على "أرى جروباتي أنا".
-- الإصلاح: حذف p_owner واستخدام auth.uid()::text داخلياً فقط - لا تغيير
-- وظيفي (نفس القيمة كانت تُمرَّر دائماً)، لكن لا يمكن الآن السؤال عن عضوية
-- أي شخص غير المتصل بالجلسة الحالية.
drop function if exists is_group_member(uuid, text);

create or replace function is_group_member(p_group_id uuid)
returns boolean
language sql security definer set search_path = public stable
as $$
  select exists (select 1 from group_members where group_id = p_group_id and member_owner = auth.uid()::text);
$$;
revoke all on function is_group_member(uuid) from public;
grant execute on function is_group_member(uuid) to authenticated;

create or replace function shares_group_with(p_owner text)
returns boolean
language sql security definer set search_path = public stable
as $$
  select exists (
    select 1 from group_members gm1 join group_members gm2 on gm1.group_id = gm2.group_id
    where gm1.member_owner = auth.uid()::text and gm2.member_owner = p_owner
  );
$$;

alter table study_groups enable row level security;
drop policy if exists study_groups_select on study_groups;
create policy study_groups_select on study_groups for select to authenticated
  using (owner = auth.uid()::text or is_group_member(study_groups.id));
drop policy if exists study_groups_insert on study_groups;
create policy study_groups_insert on study_groups for insert to authenticated
  with check (owner = auth.uid()::text and is_active_subscriber());
drop policy if exists study_groups_update on study_groups;
create policy study_groups_update on study_groups for update to authenticated
  using (owner = auth.uid()::text) with check (owner = auth.uid()::text);
drop policy if exists study_groups_delete on study_groups;
create policy study_groups_delete on study_groups for delete to authenticated
  using (owner = auth.uid()::text);

-- سياسة رؤية واحدة فقط (عبر الدالة أعلاه) بدل EXISTS ذاتي على نفس الجدول،
-- تفادياً لخطأ "infinite recursion detected in policy" الموضّح أعلاه.
alter table group_members enable row level security;
drop policy if exists group_members_select_self on group_members;
drop policy if exists group_members_select_peers on group_members;
drop policy if exists group_members_select on group_members;
create policy group_members_select on group_members for select to authenticated
  using (is_group_member(group_id));
drop policy if exists group_members_insert on group_members;
create policy group_members_insert on group_members for insert to authenticated
  with check (member_owner = auth.uid()::text and is_active_subscriber());
drop policy if exists group_members_delete_self on group_members;
create policy group_members_delete_self on group_members for delete to authenticated
  using (member_owner = auth.uid()::text);
drop policy if exists group_members_delete_owner on group_members;
create policy group_members_delete_owner on group_members for delete to authenticated
  using (exists (select 1 from study_groups sg where sg.id = group_members.group_id and sg.owner = auth.uid()::text));

-- كلا الجدولين أدناه: "يرى صفّه" أو "يرى صفّ أي شخص يشاركه جروباً واحداً
-- على الأقل" (عبر shares_group_with، لنفس سبب تفادي التكرار أعلاه) — لا
-- سياسة insert/update/delete لـ authenticated إطلاقاً (الكتابة عبر
-- Triggers الأمنية أعلاه فقط).
alter table group_shared_profile enable row level security;
drop policy if exists group_shared_profile_select on group_shared_profile;
create policy group_shared_profile_select on group_shared_profile for select to authenticated
  using (owner = auth.uid()::text or shares_group_with(owner));

alter table group_daily_stats enable row level security;
drop policy if exists group_daily_stats_select on group_daily_stats;
create policy group_daily_stats_select on group_daily_stats for select to authenticated
  using (owner = auth.uid()::text or shares_group_with(owner));

-- =====================================================================
-- الدفعة الرابعة: "تفاعل تحديات الأصدقاء" - إشعار نشاط لحظي (بدء/انتهاء
-- جلسة تركيز) وتفاعلات رمزية بسيطة (👍🔥👏) على نشاط اليوم لعضو آخر.
-- كلاهما يستخدم نفس نمط الأمان المُثبت أصلاً في هذا الملف (is_group_member
-- عبر RLS)، لا آلية جديدة غير مُتحقَّق من أمانها.
-- =====================================================================

-- إشعارات النشاط اللحظي: لا تُخزَّن كسجل دائم فعلياً - Trigger تنظيف ذاتي
-- يحذف أي صف أقدم من 10 دقائق فور أي إدراج جديد، والتطبيق نفسه لا يعرض
-- إلا الأحداث اللحظية الواردة عبر الاشتراك (لا صفحة "سجل نشاط" تعرض
-- التاريخ القديم من هذا الجدول إطلاقاً). لا عمود owner_name عمداً - الاسم
-- يُستنتَج من group_shared_profile/بيانات الأعضاء المحمَّلة أصلاً لدى
-- المستقبِل، فلا تكرار للبيانات.
create table if not exists group_activity_pings (
  id         uuid primary key default gen_random_uuid(),
  group_id   uuid not null references study_groups(id) on delete cascade,
  owner      text not null,
  kind       text not null check (kind in ('started', 'finished')),
  minutes    integer,
  created_at timestamptz not null default now()
);

create or replace function cleanup_old_group_activity_pings()
returns trigger
language plpgsql security definer set search_path = public
as $$
begin
  delete from group_activity_pings where created_at < now() - interval '10 minutes';
  return new;
end;
$$;
drop trigger if exists group_activity_pings_cleanup on group_activity_pings;
create trigger group_activity_pings_cleanup
  after insert on group_activity_pings
  for each row execute function cleanup_old_group_activity_pings();

alter table group_activity_pings enable row level security;
drop policy if exists group_activity_pings_select on group_activity_pings;
create policy group_activity_pings_select on group_activity_pings for select to authenticated
  using (is_group_member(group_id));
drop policy if exists group_activity_pings_insert on group_activity_pings;
create policy group_activity_pings_insert on group_activity_pings for insert to authenticated
  with check (owner = auth.uid()::text and is_group_member(group_id));

-- تفاعلات رمزية محدودة (👍🔥👏) على نشاط عضو ليوم بعينه. WITH CHECK يتحقق
-- من أمرين معاً: أن المُرسِل عضو في الجروب (is_group_member)، وأن المُستقبِل
-- أيضاً عضو في نفس الجروب تحديداً (exists على group_members) - لا يكفي أن
-- يكون المُرسِل عضواً فقط، فقد يحاول إرسال تفاعل لشخص خارج الجروب لو خمّن
-- معرّفه. قيد unique يمنع تكرار نفس الشخص لنفس التفاعل لنفس اليوم أكثر
-- من مرة (لا حاجة لسياسة update/delete خارج حذف المرء لتفاعله هو نفسه).
create table if not exists group_reactions (
  id         uuid primary key default gen_random_uuid(),
  group_id   uuid not null references study_groups(id) on delete cascade,
  from_owner text not null,
  to_owner   text not null,
  date       text not null,
  emoji      text not null check (emoji in ('👍', '🔥', '👏')),
  created_at timestamptz not null default now(),
  unique (group_id, from_owner, to_owner, date, emoji)
);

alter table group_reactions enable row level security;
drop policy if exists group_reactions_select on group_reactions;
create policy group_reactions_select on group_reactions for select to authenticated
  using (is_group_member(group_id));
drop policy if exists group_reactions_insert on group_reactions;
create policy group_reactions_insert on group_reactions for insert to authenticated
  with check (
    from_owner = auth.uid()::text
    and is_group_member(group_id)
    and exists (select 1 from group_members gm where gm.group_id = group_reactions.group_id and gm.member_owner = group_reactions.to_owner)
  );
drop policy if exists group_reactions_delete_own on group_reactions;
create policy group_reactions_delete_own on group_reactions for delete to authenticated
  using (from_owner = auth.uid()::text);

-- تفعيل التحديث اللحظي (Realtime) على جدول الإحصائيات وجدول إشعارات
-- النشاط (التفاعلات لا تحتاج بثاً لحظياً - تُحمَّل مع تفاصيل الجروب).
-- لا حاجة له على الأسماء (نادراً ما تتغيّر) ولا على جداول الجروب/العضوية
-- نفسها. ملفوفة بفحص وجود مسبق لأن ALTER PUBLICATION لا يدعم IF NOT
-- EXISTS، حتى يبقى هذا الملف قابلاً لإعادة التنفيذ بأمان كبقية الملف.
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'group_daily_stats'
  ) then
    alter publication supabase_realtime add table group_daily_stats;
  end if;
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'group_activity_pings'
  ) then
    alter publication supabase_realtime add table group_activity_pings;
  end if;
end $$;

-- منح صريح لصلاحية تنفيذ الدوال القابلة للاستدعاء من العميل مباشرة (RPC)
-- لدوري anon/authenticated. عادة Postgres يمنح EXECUTE لـPUBLIC تلقائياً
-- عند إنشاء أي دالة، وanon/authenticated يرثان ذلك ضمناً - لكن هذا منح
-- صريح احترازي لا يعتمد على هذا السلوك الافتراضي، تحسّباً لأي مشروع طُبِّق
-- عليه تشديد أمني يزيل صلاحيات PUBLIC الافتراضية عن الدوال الجديدة.
grant execute on function get_group_by_invite_code(text) to anon, authenticated;
grant execute on function shares_group_with(text) to authenticated;
grant execute on function regenerate_invite_code(uuid) to authenticated;

-- تخزين صور المنتجات (معالج "منتج جديد" في التغذية، الخطوة 3). قرار
-- هندسي: تم اختيار الرفع الفعلي إلى Supabase Storage بدل الاكتفاء بحقل
-- رابط URL نصي، لأن الطلب صراحة كان "تصوير أو اختيار من المعرض" - أي
-- التقاط صورة فعلية من جهاز المستخدم لا لصق رابط جاهز؛ حقل URL وحده لا
-- يخدم هذا السيناريو أصلاً (لن يكون لدى المستخدم رابطاً لصورة التقطها للتو).
-- الحاوية (bucket) عامة القراءة (public=true) لأن custom_foods.image_url
-- نفسها بيانات مشتركة بين كل المستخدمين أصلاً (نفس مبدأ القراءة العامة
-- المطبَّق على custom_foods بالكامل)، بينما الكتابة (insert) مقيَّدة بمجلد
-- المستخدم نفسه فقط (اسم الملف يجب أن يبدأ بـ auth.uid() الخاص به) عبر
-- storage.foldername() - يمنع أي مستخدم من الكتابة داخل مجلد مستخدم آخر
-- حتى لو كانت الحاوية عامة القراءة، بنفس مبدأ "لا إضعاف لأي RLS قائم".
insert into storage.buckets (id, name, public)
values ('product-photos', 'product-photos', true)
on conflict (id) do nothing;

drop policy if exists product_photos_insert_own on storage.objects;
create policy product_photos_insert_own on storage.objects for insert to authenticated
  with check (bucket_id = 'product-photos' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists product_photos_read_public on storage.objects;
create policy product_photos_read_public on storage.objects for select to public
  using (bucket_id = 'product-photos');

-- كاش نتائج بحث USDA FoodData Central (netlify/functions/usda.js) - يحمي
-- حصة الحساب المجاني المشتركة بين كل مستخدمي التطبيق (1000 طلب/ساعة) لأن
-- أغلب عمليات البحث تتكرر على نفس الأطعمة الأساسية الشائعة (بيض، دجاج،
-- أرز...)؛ الدالة تتحقق من هذا الجدول أولاً قبل أي اتصال فعلي بـUSDA.
-- search_term هو المصطلح الإنجليزي الفعلي المُرسَل لـUSDA (بعد ترجمته من
-- العربية عبر food_synonyms إن لزم) بأحرف صغيرة - هذا ما يجعله مفتاحاً
-- أساسياً طبيعياً (نفس المصطلح الإنجليزي يُعاد استخدامه لعدة مرادفات
-- عربية مختلفة تشير لنفس الطعام، فيُفيد الكاش أكثر من فهرسته بالعربي).
-- results: مصفوفة JSON بنفس شكل المنتجات المُطبَّعة (كل عنصر: fdcId، name،
-- caloriesPer100g...) - جاهزة للإرسال مباشرة للواجهة دون أي معالجة إضافية
-- عند إصابة الكاش (cache hit).
create table if not exists usda_cache (
  search_term   text primary key,
  results       jsonb not null default '[]'::jsonb,
  cached_at     timestamptz not null default now()
);
create index if not exists usda_cache_cached_at on usda_cache (cached_at);

-- قرار هندسي مهم: الدالة (Netlify Function) تتصل بـSupabase عبر مفتاح
-- anon من متغيرات البيئة نفسها - وهو مفتاح عام أصلاً (مطبوع في حزمة
-- الواجهة أيضاً)، لا سرّاً خاصاً بالدالة وحدها. لذا "الكتابة عبر الدالة
-- فقط" هنا تعني عملياً "لا حاجة لأي مفتاح service_role إضافي أكثر حساسية
-- بكثير لمجرد كاش عام لا يحوي أي بيانات شخصية إطلاقاً" (فقط أسماء أطعمة
-- وقيم غذائية عامة، تماماً كـcustom_foods/food_synonyms أعلاه). القراءة
-- والكتابة مفتوحتان لـanon أيضاً (لا authenticated فقط) عمداً: الدالة
-- تخدم بحث التغذية حتى للضيوف غير المسجَّلين، وتحقيق الكاش يحدث من طرف
-- الدالة نفسها بمفتاح anon بغض النظر عن كون طالب البحث الفعلي مسجَّلاً أم
-- لا - فلو اقتصرت السياسة على authenticated فقط لتعطّل الكاش كلياً لكل
-- بحث ضيف، وهذا يضرب صراحة الهدف من هذا الجدول (حماية حصة USDA المشتركة).
alter table usda_cache enable row level security;
drop policy if exists usda_cache_public_read on usda_cache;
drop policy if exists usda_cache_public_insert on usda_cache;
drop policy if exists usda_cache_public_update on usda_cache;
create policy usda_cache_public_read on usda_cache for select to anon, authenticated using (true);
create policy usda_cache_public_insert on usda_cache for insert to anon, authenticated with check (true);
create policy usda_cache_public_update on usda_cache for update to anon, authenticated using (true) with check (true);

-- ============================================================
-- اشتراكات إشعارات Push الحقيقية (Web Push) - push_subscriptions
-- كل صف = اشتراك واحد لجهاز/متصفح واحد فعلي لمستخدم مسجَّل - المستخدم
-- الواحد يملك عادة عدة صفوف بلا تعارض (آيفون + أندرويد + ديسكتوب كلها
-- منفصلة ومتوازية)، القيد الوحيد (owner, endpoint) يمنع فقط تكرار نفس
-- الجهاز بعينه إن اشترك مرة أخرى (upsert من الواجهة، لا صف جديد).
-- الضيوف غير المسجَّلين (owner='solo' محلياً) لا يُحفظ لهم شيء هنا
-- إطلاقاً بتصميم التطبيق نفسه (useCloud() في store.js يمنع أي كتابة
-- Supabase لهم أصلاً) - وهذا صحيح فنياً: اشتراك بلا هوية خادم حقيقية عديم
-- الفائدة إذ لا طريقة لإرسال Push له لاحقاً لمستخدم بعينه بأمان.
-- last_success_at/last_error_at: تُحدَّث لاحقاً من دالة الإرسال الخلفية
-- (Netlify Function) لا من الواجهة - تتيح لاحقاً معرفة الاشتراكات
-- الميتة/الفاشلة بلا حذف أعمى فوري عند أول خطأ عابر.
create table if not exists push_subscriptions (
  id               uuid primary key default gen_random_uuid(),
  owner            text not null,
  endpoint         text not null,
  p256dh           text not null,
  auth             text not null,
  user_agent       text,
  platform         text,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now(),
  last_success_at  timestamptz,
  last_error_at    timestamptz,
  unique (owner, endpoint)
);
create index if not exists push_subscriptions_owner on push_subscriptions (owner);

alter table push_subscriptions enable row level security;
drop policy if exists push_subscriptions_user_own on push_subscriptions;
create policy push_subscriptions_user_own on push_subscriptions for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

-- ============================================================
-- نظام الإشعارات الذكي والمجدول (Smart, Polite & Human Push
-- Notification System) - Phase 1: الجداول فقط (تفضيلات + سجل منع
-- التكرار)، بلا أي إرسال فعلي بعد - الإرسال الحقيقي (دوال Netlify
-- مجدولة تستخدم notification-engine.js) يُبنى في مراحل لاحقة منفصلة.
-- ============================================================

-- تفضيلات كل مستخدم لنظام الإشعارات: نطاق الهدوء (Quiet Hours)، الحد
-- الأقصى اليومي، وتفعيل/تعطيل كل فئة تذكير على حدة. صف واحد لكل مستخدم،
-- يُنشأ بقيم افتراضية معقولة عند الحاجة إليه أول مرة (upsert من الكود
-- لاحقاً، لا حاجة لإدخال يدوي هنا). quiet_hours_start/end نص "HH:MM" بسيط
-- (بتوقيت الكويت الثابت المستخدم في كل حسابات الوقت بالتطبيق أصلاً، لا
-- منطقة زمنية لكل مستخدم - مطابق لما يفعله src/lib/prayer.js اليوم).
-- category_prayer إلخ: مفاتيح تفعيل مستقلة لكل فئة، افتراضياً مفعّلة كلها
-- (نموذج opt-out) - المُتحكّم الفعلي الأعلى يبقى profile.notifications_enabled
-- الموجود أصلاً؛ لو كان مُطفأً هناك، لا شيء من هذه الفئات يُرسِل شيئاً على
-- الإطلاق بصرف النظر عن قيمتها هنا.
create table if not exists notification_preferences (
  owner              text primary key,
  quiet_hours_start  text not null default '22:00',
  quiet_hours_end    text not null default '06:00',
  daily_cap          integer not null default 8,
  category_prayer    boolean not null default true,
  category_water     boolean not null default true,
  category_meals     boolean not null default true,
  category_sleep     boolean not null default true,
  category_quran     boolean not null default true,
  category_tasks     boolean not null default true,
  category_steps     boolean not null default true,
  updated_at         timestamptz not null default now()
);
-- إضافة لاحقة (Batch 2 - Item 2: هدف الخطوات) لقاعدة موجودة فعلاً - عمود
-- تفعيل مستقل لفئة "steps" بنفس نمط بقية الفئات أعلاه.
alter table notification_preferences add column if not exists category_steps boolean not null default true;
alter table notification_preferences enable row level security;
drop policy if exists notification_preferences_user_own on notification_preferences;
create policy notification_preferences_user_own on notification_preferences for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

-- سجل كل إشعار ذكي أُرسل فعلياً - الغرض الأساسي: منع تكرار نفس الإشعار
-- (قيد unique (owner, category, occurrence_key) أدناه هو الحارس الحقيقي،
-- لا منطق الكود وحده - يحمي حتى لو تشغّلت دالة الجدولة مرتين بالخطأ لنفس
-- النافذة الزمنية). الغرض الثانوي: تحليل الاستخدام لاحقاً (الأكثر إزعاجاً،
-- معدل التفعيل/الإيقاف بعد فئة معيّنة...) بلا حاجة لإعادة هيكلة الجدول.
-- occurrence_key مثال: "2026-08-11:dhuhr" لصلاة الظهر ليوم بعينه، أو
-- "2026-08-11:water" لتذكير ماء يوم بعينه - التفاصيل الدقيقة لبنائه في
-- notification-engine.js (buildOccurrenceKey)، لا هنا.
-- الكتابة هنا تكون حصراً من الخادم (Netlify Function بصلاحية service_role)
-- في مراحل لاحقة، لا من الواجهة مباشرة أبداً - لذا لا سياسة insert/update/
-- delete لدور authenticated أدناه عمداً (تُرفض تلقائياً بمجرد تفعيل RLS،
-- بنفس نمط جدول subscriptions الحالي)؛ فقط قراءة صفوفه الخاصة مسموحة
-- للمستخدم، تحضيراً لواجهة "آخر الإشعارات" مستقبلية إن أُريدت.
create table if not exists notification_log (
  id              uuid primary key default gen_random_uuid(),
  owner           text not null,
  category        text not null check (category in ('prayer', 'water', 'meals', 'sleep', 'quran', 'tasks', 'steps', 'athan')),
  occurrence_key  text not null,
  lang            text not null default 'ar',
  sent_at         timestamptz not null default now(),
  status          text not null default 'sent' check (status in ('sent', 'failed')),
  unique (owner, category, occurrence_key)
);
-- إضافة "steps" ثم "athan" لاحقاً لقاعدة موجودة فعلاً - القيد أعلاه في create
-- table لا يُعاد تطبيقه على جدول موجود، فيُحدَّث صراحةً هنا في كل مرة.
alter table notification_log drop constraint if exists notification_log_category_check;
alter table notification_log add constraint notification_log_category_check check (category in ('prayer', 'water', 'meals', 'sleep', 'quran', 'tasks', 'steps', 'athan'));
create index if not exists notification_log_owner on notification_log (owner);
create index if not exists notification_log_owner_sent_at on notification_log (owner, sent_at);
alter table notification_log enable row level security;
drop policy if exists notification_log_user_read_own on notification_log;
create policy notification_log_user_read_own on notification_log for select to authenticated using (owner = auth.uid()::text);

-- قسم الخطوات (Steps): سجل يومي بسيط بنفس اتفاقية fitness_log/mental_health_log
-- بالضبط (owner+date كمفتاح أساسي مركّب - قيمة واحدة لكل يوم تُحدَّث خلال
-- اليوم نفسه، لا سجل متعدد الإدخالات). source بنفس نمط activity_source
-- الموجود مسبقاً في user_nutrition_plan أعلاه (بنية جاهزة لمصدر خطوات
-- تلقائي مستقبلاً من Apple Health/Google Fit عبر تطبيق Native، بلا أي ربط
-- فعلي حالياً - القيمة الوحيدة المُستخدَمة اليوم هي 'manual').
create table if not exists steps_log (
  owner       text not null default 'solo',
  date        text not null,
  steps       integer not null default 0 check (steps >= 0),
  source      text not null default 'manual' check (source in ('manual', 'apple_health', 'google_fit')),
  updated_at  timestamptz default now(),
  primary key (owner, date)
);

alter table steps_log enable row level security;
drop policy if exists steps_log_anon_solo on steps_log;
drop policy if exists steps_log_user_own on steps_log;
create policy steps_log_user_own on steps_log for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

-- سجل الوزن التاريخي (Weight Log): بنفس اتفاقية steps_log/fitness_log بالضبط
-- (owner+date كمفتاح أساسي مركّب - قياس واحد لكل يوم، لا سجل متعدد
-- الإدخالات لنفس اليوم). كان الوزن سابقاً قيمة واحدة فقط في health_profile
-- تُستبدَل عند كل تعديل بلا أي تاريخ محفوظ - هذا الجدول يحفظ كل قياس بتاريخه
-- الفعلي، فيُتيح لاحقاً حساب "الوزن اليوم" و"التغيّر عن آخر قياس" ضمن
-- التقرير اليومي التفصيلي، ورسم منحنى الوزن عبر الزمن مستقبلاً إن أُريد.
create table if not exists weight_log (
  owner       text not null default 'solo',
  date        text not null,
  weight_kg   numeric not null check (weight_kg > 0),
  updated_at  timestamptz default now(),
  primary key (owner, date)
);

alter table weight_log enable row level security;
drop policy if exists weight_log_anon_solo on weight_log;
drop policy if exists weight_log_user_own on weight_log;
create policy weight_log_user_own on weight_log for all to authenticated using (owner = auth.uid()::text) with check (owner = auth.uid()::text);

-- تذكيرات النوم (Priority 3): تمييز صريح بين الوقت "المخطَّط" (يُدخله
-- المستخدم مساءً قبل النوم، عبر تذكير Push) والوقت "الفعلي" (sleep_time/
-- wake_time/hours الموجودة أصلاً - تُدخَل يدوياً، إما استرجاعياً كما كانت،
-- أو عبر تأكيد الاستيقاظ الجديد). عمودان فقط، بلا أي حذف أو تغيير لمعنى
-- الأعمدة الحالية - نفس نمط النصوص "HH:MM" المستخدَم أصلاً في sleep_time/
-- wake_time بالضبط، فارغان (null) يعني ببساطة "لم يُخطَّط له بعد".
alter table sleep_log add column if not exists planned_bedtime text;
alter table sleep_log add column if not exists planned_wake_time text;
-- hours كانت not null لأن كل صف سابقاً يُنشَأ فقط بعد إدخال فعلي كامل
-- (ساعات أو وقتين) - الآن قد يُنشَأ صف بخطة مساء فقط بلا أي بيانات فعلية
-- بعد (لا ساعات نوم حقيقية معروفة حتى يستيقظ المستخدم ويُدخلها/يؤكدها)،
-- فالقيمة الصادقة الوحيدة لذلك اليوم مؤقتاً هي "غير معروفة" (null)، لا صفر
-- (صفر يعني ادّعاء أن المستخدم لم ينم إطلاقاً، وهذا غير معروف فعلياً).
alter table sleep_log alter column hours drop not null;

-- تركيز/دراسة (Priority 4): تمييز Planned مقابل Actual لجلسات المؤقّت، بنفس
-- مبدأ النوم أعلاه بالضبط. target_minutes = المدة التي اختارها المستخدم في
-- المؤقّت قبل الضغط على "بدء" (قد يُنهي الجلسة مبكراً فتختلف عن minutes
-- الفعلية المكتملة) - عمود واحد فقط، فارغ (null) لأي جلسة يدوية (logManual)
-- لا تملك مفهوم "خطة" أصلاً (المستخدم يكتب رقماً استرجاعياً مباشرة بلا مؤقّت).
alter table focus_sessions add column if not exists target_minutes integer;

-- حد استخدام بسيط لكل مستخدم/جهاز على دالة Gemini (تصوير الأكل بالذكاء
-- الاصطناعي) - يحمي حصة Gemini المشتركة بمفتاح واحد لكل التطبيق من استنزاف
-- عدد قليل من المستخدمين المكثّفين جداً (أو استخدام مسيء) قبل أن يصل أثر
-- ذلك لبقية المستخدمين (راجع GEMINI_RATE_LIMIT_PER_MINUTE في
-- netlify/functions/gemini.js). صف واحد لكل استدعاء ناجح (لا عمود عدّاد
-- يُحدَّث - نفس نمط notification_log/usda_cache: بساطة أكثر من عمود
-- عدّاد يحتاج زيادة ذرية عبر RPC، والحد هنا وقائي/تخفيفي لا أمني صارم،
-- فتفاوت بسيط تحت تزامن حقيقي غير ضائر). identity هي "user:<uuid>" لمستخدم
-- مسجَّل دخول (مفضَّلة دائماً حين تتوفر)، أو "ip:<العنوان>" للضيوف - الدالة
-- نفسها (لا هذا الجدول) تقرر أيّهما تستخدم. القراءة/الكتابة بمفتاح anon
-- (الدالة لا تملك مفتاح service_role) بنفس مبرر usda_cache تماماً: لا بيانات
-- شخصية هنا سوى معرّف/IP مجرَّد لغرض العدّ المؤقت فقط.
create table if not exists gemini_usage_log (
  id          uuid primary key default gen_random_uuid(),
  identity    text not null,
  created_at  timestamptz not null default now()
);
create index if not exists gemini_usage_log_identity_created on gemini_usage_log (identity, created_at);
alter table gemini_usage_log enable row level security;
drop policy if exists gemini_usage_log_public_read on gemini_usage_log;
drop policy if exists gemini_usage_log_public_insert on gemini_usage_log;
create policy gemini_usage_log_public_read on gemini_usage_log for select to anon, authenticated using (true);
create policy gemini_usage_log_public_insert on gemini_usage_log for insert to anon, authenticated with check (true);
-- تنظيف دوري بسيط: يمنع تراكم صفوف قديمة للأبد (كل صف عديم الفائدة بعد
-- دقيقة واحدة من نافذة الحد نفسها) - يُنفَّذ عرَضياً من الدالة نفسها بلا
-- الحاجة لأي cron منفصل (راجع checkAndRecordGeminiUsage في gemini.js).

-- تجميع دفعة "الخلفية" (13 جدولاً صغيراً يُحمَّل كل واحد منها اليوم باستعلام
-- REST منفصل عند كل فتح تطبيق - راجع loadAll في MasarApp.jsx) في نداء واحد
-- بدل 13 رحلة شبكية منفصلة لكل مستخدم عند كل فتح - أثر مباشر على زمن
-- الإقلاع خاصة تحت ازدحام حقيقي (مئات المستخدمين يفتحون التطبيق معاً، مثال
-- واقعي: إشعار أذان يصل للجميع بنفس الدقيقة). auth.uid() داخلياً فقط (بنفس
-- نمط increment_gamify_points تماماً) - لا p_owner كمعامل من العميل، حتى لا
-- يقدر أي طلب مُعدَّل يدوياً قراءة بيانات حساب آخر. القيم المُعادة خام
-- بالضبط كما يُعيدها select("*") الحالي لكل جدول (نفس الأعمدة بأسمائها
-- الأصلية) - التحويل لشكل JS (camelCase وغيره) يبقى في store.js كما كان،
-- هذه الدالة لا تُغيّر شكل البيانات، فقط تجمع نفس الاستعلامات الحالية معاً.
create or replace function get_background_bundle()
returns json
language plpgsql security definer set search_path = public
as $$
declare
  p_owner text := auth.uid()::text;
  result json;
begin
  if p_owner is null then
    raise exception 'NOT_AUTHENTICATED' using errcode = 'P0001';
  end if;
  select json_build_object(
    'achieve', (select coalesce(json_agg(row_to_json(x)), '[]'::json)
                from (select * from achieve where owner = p_owner order by created_at desc) x),
    'commitments', (select coalesce(json_agg(row_to_json(x)), '[]'::json)
                from (select * from commitments where owner = p_owner order by created_at asc) x),
    'prayer_log', (select coalesce(json_agg(row_to_json(x)), '[]'::json)
                from (select * from prayer_log where owner = p_owner order by done_at desc) x),
    'religious_tasks', (select coalesce(json_agg(row_to_json(x)), '[]'::json)
                from (select * from religious_tasks where owner = p_owner order by created_at desc) x),
    'points_log', (select coalesce(json_agg(row_to_json(x)), '[]'::json)
                from (select * from points_log where owner = p_owner order by date desc limit 200) x),
    'tips_log', (select coalesce(json_agg(row_to_json(x)), '[]'::json)
                from (select * from tips_log where owner = p_owner order by date asc) x),
    'goals', (select coalesce(json_agg(row_to_json(x)), '[]'::json)
                from (select * from goals where owner = p_owner order by created_at desc) x),
    'sleep_log', (select coalesce(json_agg(row_to_json(x)), '[]'::json)
                from (select * from sleep_log where owner = p_owner and date >= (current_date - 90)::text order by date desc) x),
    'steps_log', (select coalesce(json_agg(row_to_json(x)), '[]'::json)
                from (select * from steps_log where owner = p_owner) x),
    'azkar_log', (select coalesce(json_agg(row_to_json(x)), '[]'::json)
                from (select * from azkar_log where owner = p_owner order by date asc) x),
    'quran_progress', (select coalesce(json_agg(row_to_json(x)), '[]'::json)
                from (select * from quran_progress where owner = p_owner) x),
    'istighfar', (select row_to_json(x) from (select * from istighfar where owner = p_owner limit 1) x),
    'health_profile', (select row_to_json(x) from (select * from health_profile where owner = p_owner limit 1) x)
  ) into result;
  return result;
end;
$$;
grant execute on function get_background_bundle() to authenticated;

-- ============================================================
-- حظر حسابات (استثناء مقصود من free_for_all - حظر مستخدمين، لا قفل ميزة):
-- البنية التحتية القابلة لإعادة الاستخدام فقط هنا (جدول + دوال عامة)، بلا
-- أي بريد/رقم جامعي فعلي لأي طالب بعينه (تلك أوامر تشغيلية لمرة واحدة،
-- تُنفَّذ مباشرة من SQL Editor بلا حفظها هنا أو بأي ملف بالريبو - لا يليق
-- حفظ بيانات تعريف طلاب محظورين ضمن كود مصدري مشترك).
-- ============================================================

-- email بأحرف صغيرة دائماً (lower()) حتى تبقى المطابقة غير حسّاسة لحالة
-- الأحرف في كل مكان يُستخدَم فيه هذا الجدول (الحظر نفسه ومنع إعادة التسجيل
-- معاً) - المُستدعي مسؤول عن تمرير lower(email) عند الإدخال، والدوال أدناه
-- تقارن بـlower() أيضاً كخط دفاع مزدوج لا يفترض التزام المُستدعي بذلك.
create table if not exists blocked_users (
  email         text primary key,
  university_id text,
  reason        text,
  blocked_at    timestamptz not null default now()
);
create index if not exists blocked_users_university_id on blocked_users (university_id);
-- RLS مفعّل بلا أي policy لأي دور عادي (anon/authenticated) عمداً - هذا
-- الجدول يُقرأ فقط من: (1) SQL Editor مباشرة (دور postgres/خدمة)، (2) دوال
-- SECURITY DEFINER أدناه (تتجاوز RLS بامتلاك المالك postgres لها افتراضياً،
-- لا بأي صلاحية ممنوحة صراحة لأي دور مستخدم). لا قراءة ولا كتابة من تطبيق
-- العميل مطلقاً بأي شكل.
alter table blocked_users enable row level security;

-- يمنع حفظ رقم جامعي محظور في profile.university_id (محاولة تحايل على
-- الحظر بإنشاء حساب auth جديد ببريد مختلف، ثم كتابة نفس الرقم الجامعي
-- المحظور في الملف الشخصي) - SECURITY DEFINER ضروري هنا (خلافاً لتوصية
-- Supabase العامة بعدم استخدامه) لأن RLS على blocked_users يمنع الدور
-- العادي (authenticated) من رؤية أي صف فيه إطلاقاً بلا هذا التجاوز، فالفحص
-- سيفشل صامتاً (لا يرى أي تطابق أبداً) بدونه. يفحص فقط عند تغيّر العمود
-- university_id تحديداً (before ... of university_id) فلا يتأثر أي حفظ آخر
-- لبقية حقول الملف الشخصي إطلاقاً.
create or replace function public.prevent_blocked_university_id()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if new.university_id is not null and exists (
    select 1 from public.blocked_users bu where bu.university_id = new.university_id
  ) then
    raise exception 'ACCOUNT_BLOCKED'
      using errcode = 'P0001',
            detail = 'This university ID belongs to a blocked account.';
  end if;
  return new;
end;
$$;
drop trigger if exists trg_prevent_blocked_university_id on public.profile;
create trigger trg_prevent_blocked_university_id
  before insert or update of university_id on public.profile
  for each row
  execute function public.prevent_blocked_university_id();

-- "Before User Created" Auth Hook: يمنع إنشاء حساب auth جديد بأي بريد
-- موجود في blocked_users (غير حسّاس لحالة الأحرف) - يصدّ أبسط طريقة تحايل
-- على الحظر (إعادة التسجيل بنفس البريد المحظور). SECURITY DEFINER لنفس
-- سبب الدالة أعلاه بالضبط (تجاوز RLS على blocked_users لدور
-- supabase_auth_admin الذي يستدعيها). شكل الإدخال/الإخراج (event jsonb
-- بحقلي metadata/user، ورجوع {} للسماح أو {"error":{...}} للرفض) موثَّق في:
-- https://supabase.com/docs/guides/auth/auth-hooks/before-user-created-hook
--
-- ⚠️ تنفيذ هذا الـSQL وحده لا يُفعِّل الخطّاف - يلزم أيضاً تفعيله يدوياً من
-- لوحة Supabase: Authentication → Hooks → "Before User Created" → اختيار
-- نوع "Postgres Function" → تحديد public.block_banned_email_signup. لا
-- توجد طريقة لتفعيل هذا الربط عبر SQL وحده.
create or replace function public.block_banned_email_signup(event jsonb)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  new_email text;
begin
  new_email := lower(event->'user'->>'email');
  if new_email is not null and exists (
    select 1 from public.blocked_users bu where bu.email = new_email
  ) then
    return jsonb_build_object(
      'error', jsonb_build_object(
        'http_code', 403,
        'message', 'تم إيقاف هذا الحساب. للاستفسار تواصل مع الإدارة.'
      )
    );
  end if;
  return '{}'::jsonb;
end;
$$;
revoke execute on function public.block_banned_email_signup(jsonb) from public, anon, authenticated;
grant execute on function public.block_banned_email_signup(jsonb) to supabase_auth_admin;

-- ============================================================
-- لوحة الأدمن - إصلاح القائمة الناقصة (Phase 1) + جدول الطلاب/تواريخ
-- الدخول (Phase 2) + تقرير نافذة الأسبوعين (Phase 4).
--
-- السبب الجذري للخلل القديم (راجع التقرير النهائي للتفاصيل الكاملة): كل
-- استعلامات netlify/functions/admin-report.js السابقة كانت تطلب "صفوفاً"
-- مباشرة من PostgREST (profile/nutrition_log)، وأي استجابة "صفوف متعددة"
-- من PostgREST تخضع لحد Supabase الافتراضي للصفوف المُعادة لكل طلب (Max
-- Rows، 1000 افتراضياً من لوحة Settings > API) بصرف النظر عن أي limit=
-- أكبر يطلبه الكود صريحاً - وبلا ORDER BY ثابت على تلك الاستعلامات، أي صفوف
-- بالضبط تقع ضمن الـ1000 المُعادة غير مضمونة الثبات بين طلبين متطابقين (لا
-- ترتيب فعلي لصفوف الجدول بلا ORDER BY في SQL، خاصة مع جدول يستمر الكتابة
-- عليه). الحل هنا: كل دالة أدناه تُعيد صفاً واحداً فقط دائماً (json واحد
-- يحوي كل البيانات كمصفوفة JSON بداخله) - بنفس المبدأ المُثبَت أصلاً في
-- get_background_bundle() أعلاه - فحد الصفوف لا ينطبق إطلاقاً بصرف النظر
-- عن عدد الطلاب الحقيقي.
--
-- أمان حرج: الدوال الثلاث أدناه security definer (تتجاوز RLS لتقرأ بيانات
-- كل الطلاب معاً، لا بيانات المتصل بها هو فقط) ولا تحتوي أي فحص صلاحية
-- داخلي خاص بها - الفحص الوحيد (بريد الأدمن) يبقى حصراً في admin-report.js
-- على الخادم قبل استدعائها بمفتاح service_role. لذا يجب حصر صلاحية
-- EXECUTE على service_role فقط (revoke/grant أدناه لكل دالة) - بلا هذا
-- الحصر، أي مستخدم مسجَّل دخول عادي يقدر يستدعيها مباشرة من المتصفح
-- (supabase.rpc(...)) ويرى بيانات كل الطلاب الصحية/الغذائية، لا بيانات
-- حسابه هو فقط. هذا هو نفس نمط الحصر المطبَّق أصلاً على
-- block_banned_email_signup أعلاه بالضبط.
-- ============================================================

-- نظرة عامة ليوم واحد: كل الطلاب ذوي رقم جامعي (مع مجموع استهلاكهم لليوم)،
-- + قسم منفصل لمن سجّل أكلاً بنفس اليوم بلا رقم جامعي محفوظ في ملفه (سبب
-- حقيقي ثانٍ منفصل تماماً عن حد الصفوف: هؤلاء لا يظهرون أبداً في القائمة
-- الأولى بصرف النظر عن أي إصلاح لحد الصفوف، لأن الشرط university_id is not
-- null يستثنيهم بنيوياً - لا علّة عابرة).
--
-- إصلاح حقيقي (وُجد بالدليل - راجع التقرير): كانت ORDER BY تكتب
-- x.university_id بينما العمود الفعلي بالاستعلام الفرعي x مُسمّى
-- "universityId" (معرّف بحروف كبيرة/صغيرة مقتبَس عبر as "universityId")-
-- "x.university_id" غير موجود إطلاقاً فيرمي PostgreSQL خطأ عمود غير موجود
-- (42703) عند كل استدعاء عبر PostgREST، وهذا بالضبط ما كسر تبويب "نظرة
-- عامة" (SQL Editor نفسه لا يكشف هذا إلا بتشغيل الاستدعاء الفعلي، لا بمجرد
-- CREATE FUNCTION الذي ينجح نحوياً بصرف النظر عن صحة الإشارة للعمود داخل
-- جملة لا تُنفَّذ إلا عند الاستدعاء الحقيقي).
--
-- حظر: يُستبعد أي حساب رقمه الجامعي أو بريده (lower() على الطرفين معاً -
-- بلا افتراض أن blocked_users.email محفوظ بأحرف صغيرة دائماً، خط دفاع
-- مزدوج كما في بقية الحظر) موجود في blocked_users - من هذه القائمة ومن
-- قسم noUniversityId معاً، بلا حذف أي بيانات فعلية.
--
-- أعمدة جديدة لكل طالب: usageDaysNumerator/usageDaysDenominator ("أيام
-- الاستخدام": كم يوماً سجّل فيه أكلاً من كم يوماً مرّ عليه منذ دخوله، اليوم
-- الأول هو يوم الدخول نفسه، بحد أقصى 14) وgeneralActivityDays (أي نشاط
-- مسجَّل - أكل/ماء/وزن/خطوات/تمرين - ضمن نفس الحد، لعرضه كرقم ثانٍ صغير
-- بجانب الأساسي). والنافذة مُصحَّحة (راجع admin_students_overview أدناه
-- لتفصيل إصلاح الـ14 يوماً).
create or replace function public.admin_overview_for_date(p_date text)
returns json
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  result json;
begin
  select json_build_object(
    'students', coalesce((
      select json_agg(row_to_json(x) order by x."universityId")
      from (
        select
          p.owner,
          p.university_id as "universityId",
          p.name,
          hp.gender,
          (nl.owner is not null) as "ateToday",
          coalesce(nl.calories, 0) as calories,
          coalesce(nl.protein, 0) as protein,
          coalesce(nl.carbs, 0) as carbs,
          coalesce(nl.fat, 0) as fat,
          hp.tee,
          win.signup_local_date as "signupLocalDate",
          win.window_end_date as "windowEndDate",
          win.status,
          win.days_remaining as "daysRemaining",
          win.usage_numerator as "usageDaysNumerator",
          win.usage_denominator as "usageDaysDenominator",
          win.general_activity_days as "generalActivityDays",
          win.late_logged_days as "lateLoggedDays"
        from profile p
        join auth.users u on u.id::text = p.owner
        left join health_profile hp on hp.owner = p.owner
        left join (
          select owner, sum(calories) as calories, sum(protein) as protein, sum(carbs) as carbs, sum(fat) as fat
          from nutrition_log where date = p_date
          group by owner
        ) nl on nl.owner = p.owner
        cross join lateral (
          select
            (u.created_at at time zone 'Asia/Kuwait')::date as signup_local_date,
            ((u.created_at at time zone 'Asia/Kuwait')::date + 13) as window_end_date,
            case when (now() at time zone 'Asia/Kuwait')::date > ((u.created_at at time zone 'Asia/Kuwait')::date + 13)
              then 'completed' else 'ongoing' end as status,
            greatest(((u.created_at at time zone 'Asia/Kuwait')::date + 13) - (now() at time zone 'Asia/Kuwait')::date, 0) as days_remaining,
            least(
              greatest(((now() at time zone 'Asia/Kuwait')::date - (u.created_at at time zone 'Asia/Kuwait')::date) + 1, 1),
              14
            ) as usage_denominator,
            (
              select count(distinct nl2.date)
              from nutrition_log nl2
              where nl2.owner = p.owner
                and nl2.date >= ((u.created_at at time zone 'Asia/Kuwait')::date)::text
                and nl2.date <= least(
                  (now() at time zone 'Asia/Kuwait')::date,
                  ((u.created_at at time zone 'Asia/Kuwait')::date + 13)
                )::text
            ) as usage_numerator,
            (
              select count(distinct d) from (
                select date as d from nutrition_log where owner = p.owner
                union
                select date from water_log where owner = p.owner
                union
                select date from weight_log where owner = p.owner
                union
                select date from steps_log where owner = p.owner
                union
                select date from fitness_log where owner = p.owner
              ) all_days
              where d >= ((u.created_at at time zone 'Asia/Kuwait')::date)::text
                and d <= least(
                  (now() at time zone 'Asia/Kuwait')::date,
                  ((u.created_at at time zone 'Asia/Kuwait')::date + 13)
                )::text
            ) as general_activity_days,
            -- "سُجّل لاحقاً" (بأثر رجعي): عدد الأيام المميَّزة ضمن نافذة
            -- الاستخدام التي وُجد فيها سجل أكل واحد على الأقل كُتب (created_at
            -- بتوقيت الكويت) في يوم لاحق فعلياً ليوم السجل (date) نفسه - لا
            -- علاقة لها بالساعة، فقط اختلاف اليوم التقويمي بين الاثنين.
            (
              select count(distinct nl4.date)
              from nutrition_log nl4
              where nl4.owner = p.owner
                and nl4.date >= ((u.created_at at time zone 'Asia/Kuwait')::date)::text
                and nl4.date <= least(
                  (now() at time zone 'Asia/Kuwait')::date,
                  ((u.created_at at time zone 'Asia/Kuwait')::date + 13)
                )::text
                and (nl4.created_at at time zone 'Asia/Kuwait')::date > nl4.date::date
            ) as late_logged_days
        ) win
        where p.university_id is not null and p.university_id <> ''
          and not exists (
            select 1 from blocked_users bu
            where bu.university_id = p.university_id or lower(bu.email) = lower(u.email)
          )
      ) x
    ), '[]'::json),
    'noUniversityId', coalesce((
      select json_agg(row_to_json(y) order by y.owner)
      from (
        select distinct nl.owner, p.name
        from nutrition_log nl
        left join profile p on p.owner = nl.owner
        left join auth.users u on u.id::text = nl.owner
        where nl.date = p_date
          and (p.university_id is null or p.university_id = '')
          and not exists (
            select 1 from blocked_users bu where lower(bu.email) = lower(u.email)
          )
      ) y
    ), '[]'::json)
  ) into result;
  return result;
end;
$$;
revoke all on function public.admin_overview_for_date(text) from public, anon, authenticated;
grant execute on function public.admin_overview_for_date(text) to service_role;

-- قائمة كل الطلاب (ذوي رقم جامعي) مع تاريخ/وقت دخولهم الحقيقي (auth.users.
-- created_at، محوَّل لتوقيت الكويت) ونافذة الأسبوعين المحسوبة منه تحديداً
-- لكل طالب (لا تاريخ موحَّد). مُرتَّبة من الأقدم دخولاً للأحدث افتراضياً
-- (الواجهة تملك زر عكس الترتيب - لا يعتمد على ترتيب هذه الدالة تحديداً،
-- لكن هذا الترتيب الأساسي الأصح منطقياً).
--
-- إصلاح حساب النافذة (كانت تحسب 15 يوماً خطأً: الدخول إلى الدخول+14 شاملاً
-- الطرفين): اليوم الأول = يوم الدخول نفسه، آخر يوم بالنافذة (اليوم 14) =
-- الدخول+13 - فالنافذة الآن 14 يوماً بالضبط كما يجب. "اكتملت" تبقى تُحسب
-- بنفس المقارنة (> نهاية النافذة) لكن بعد تصحيح قيمة نهاية النافذة نفسها،
-- فتصبح الحالة "اكتملت" فقط بعد مرور اليوم 14 كاملاً (لا أثناءه) كما طُلب.
-- عدد الأيام المسجَّلة (daysLoggedInWindow) محصور بنفس النافذة المصحَّحة
-- فلا يتجاوز 14 بنيوياً (مدى التاريخ نفسه 14 يوماً فقط).
--
-- حظر: نفس استبعاد blocked_users (رقم جامعي أو بريد، غير حسّاس لحالة
-- الأحرف) المطبَّق في admin_overview_for_date أعلاه بالضبط.
create or replace function public.admin_students_overview()
returns json
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  result json;
begin
  select coalesce(json_agg(row_to_json(x) order by x."signupAt" asc), '[]'::json) into result
  from (
    select
      p.owner,
      p.university_id as "universityId",
      p.name,
      hp.gender,
      u.created_at as "signupAt",
      (u.created_at at time zone 'Asia/Kuwait')::date as "signupLocalDate",
      fl.first_log_date as "firstLogDate",
      ((u.created_at at time zone 'Asia/Kuwait')::date + 13) as "windowEndDate",
      case when (now() at time zone 'Asia/Kuwait')::date > ((u.created_at at time zone 'Asia/Kuwait')::date + 13)
        then 'completed' else 'ongoing' end as status,
      greatest(((u.created_at at time zone 'Asia/Kuwait')::date + 13) - (now() at time zone 'Asia/Kuwait')::date, 0) as "daysRemaining",
      coalesce(dl.days_logged, 0) as "daysLoggedInWindow"
    from profile p
    join auth.users u on u.id::text = p.owner
    left join health_profile hp on hp.owner = p.owner
    left join (
      select owner, min(date) as first_log_date from nutrition_log group by owner
    ) fl on fl.owner = p.owner
    left join (
      select nl.owner, count(distinct nl.date) as days_logged
      from nutrition_log nl
      join profile pp on pp.owner = nl.owner
      join auth.users uu on uu.id::text = pp.owner
      where nl.date >= ((uu.created_at at time zone 'Asia/Kuwait')::date)::text
        and nl.date <= (((uu.created_at at time zone 'Asia/Kuwait')::date + 13))::text
      group by nl.owner
    ) dl on dl.owner = p.owner
    where p.university_id is not null and p.university_id <> ''
      and not exists (
        select 1 from blocked_users bu
        where bu.university_id = p.university_id or lower(bu.email) = lower(u.email)
      )
  ) x;
  return result;
end;
$$;
revoke all on function public.admin_students_overview() from public, anon, authenticated;
grant execute on function public.admin_students_overview() to service_role;

-- تقرير نافذة الأسبوعين الكامل لطالب واحد (من دخوله إلى +13 يوم بتوقيت
-- الكويت - 14 يوماً بالضبط، نفس إصلاح admin_students_overview أعلاه) - كل
-- الأنشطة المسجَّلة ضمن النافذة في نداء واحد (نفس مبدأ تجميع json_agg
-- أعلاه، لا طلبات متعددة لكل جدول).
create or replace function public.admin_student_window_report(p_owner text)
returns json
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  result json;
  v_signup_date date;
  v_window_end date;
begin
  select (u.created_at at time zone 'Asia/Kuwait')::date into v_signup_date
  from auth.users u where u.id::text = p_owner;

  if v_signup_date is null then
    return json_build_object('found', false);
  end if;
  v_window_end := v_signup_date + 13;

  select json_build_object(
    'found', true,
    'owner', p_owner,
    'signupDate', v_signup_date,
    'windowEndDate', v_window_end,
    'profile', (select row_to_json(x) from (select name, university_id as "universityId" from profile where owner = p_owner) x),
    'healthProfile', (select row_to_json(x) from (select gender, tee from health_profile where owner = p_owner) x),
    'nutritionLog', coalesce((select json_agg(row_to_json(x) order by x.date, x.created_at) from (
      select date, meal_type, food_name, quantity, unit, calories, protein, carbs, fat, fiber, sugar, sodium, cholesterol, source, created_at
      from nutrition_log where owner = p_owner and date >= v_signup_date::text and date <= v_window_end::text
    ) x), '[]'::json),
    'waterLog', coalesce((select json_agg(row_to_json(x) order by x.date) from (
      select date, cups_count from water_log where owner = p_owner and date >= v_signup_date::text and date <= v_window_end::text
    ) x), '[]'::json),
    'weightLog', coalesce((select json_agg(row_to_json(x) order by x.date) from (
      select date, weight_kg from weight_log where owner = p_owner and date >= v_signup_date::text and date <= v_window_end::text
    ) x), '[]'::json),
    'stepsLog', coalesce((select json_agg(row_to_json(x) order by x.date) from (
      select date, steps from steps_log where owner = p_owner and date >= v_signup_date::text and date <= v_window_end::text
    ) x), '[]'::json),
    'fitnessLog', coalesce((select json_agg(row_to_json(x) order by x.date) from (
      select date, day_completed from fitness_log where owner = p_owner and date >= v_signup_date::text and date <= v_window_end::text
    ) x), '[]'::json)
  ) into result;

  return result;
end;
$$;
revoke all on function public.admin_student_window_report(text) from public, anon, authenticated;
grant execute on function public.admin_student_window_report(text) to service_role;

-- ============================================================
-- رسالة لمجموعة محددة مع إجبار "موافق" (Phase 3).
-- admin_messages: نص الرسالة - يُنشأ فقط من الخادم (service_role بعد تحقق
-- بريد الأدمن) - RLS مفعّل بلا أي policy لـinsert/update/delete لأي دور
-- عادي، وselect محصور لمن له صف استلام فعلي (أدناه) فلا تظهر لغير المستلمين.
-- admin_message_receipts: صف واحد لكل (رسالة، مستلم) - المستلم يقرأ صفّه هو
-- فقط، ولا يعدّله مباشرة إطلاقاً (لا policy لـupdate هنا) - التأكيد الوحيد
-- الممكن هو عبر acknowledge_admin_message أدناه (تضبط acknowledged_at
-- لصفّه هو فقط، بفحص داخلي لا يعتمد على أي policy خارجية).
-- ============================================================
create table if not exists admin_messages (
  id                 uuid primary key default gen_random_uuid(),
  body               text not null,
  created_at         timestamptz not null default now(),
  target_description text
);
alter table admin_messages enable row level security;

create table if not exists admin_message_receipts (
  message_id        uuid not null references admin_messages(id) on delete cascade,
  owner             text not null,
  sent_at           timestamptz not null default now(),
  acknowledged_at   timestamptz,
  primary key (message_id, owner)
);
create index if not exists admin_message_receipts_owner on admin_message_receipts (owner);
alter table admin_message_receipts enable row level security;

drop policy if exists admin_message_receipts_select_own on admin_message_receipts;
create policy admin_message_receipts_select_own on admin_message_receipts for select to authenticated
  using (owner = auth.uid()::text);

drop policy if exists admin_messages_select_recipient on admin_messages;
create policy admin_messages_select_recipient on admin_messages for select to authenticated
  using (exists (select 1 from admin_message_receipts r where r.message_id = admin_messages.id and r.owner = auth.uid()::text));

-- تأكيد "موافق" - يضبط acknowledged_at لصف المستخدم المتصل هو نفسه فقط (لا
-- معامل يحدّد مستخدماً آخر)، ولمرة واحدة فقط فعلياً (and acknowledged_at is
-- null، فلا تُستبدَل أول قيمة فعلية بوقت ضغط ثانٍ وهمي لو استُدعيت مرتين).
create or replace function public.acknowledge_admin_message(p_message_id uuid)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  update admin_message_receipts
  set acknowledged_at = now()
  where message_id = p_message_id and owner = auth.uid()::text and acknowledged_at is null;
end;
$$;
revoke all on function public.acknowledge_admin_message(uuid) from public;
grant execute on function public.acknowledge_admin_message(uuid) to authenticated;

-- ============================================================
-- تقرير استخدام تطبيق "مسارك" لمشاركي دراسة خارجية (FSN 499) - يقيس فقط
-- عدد الأيام التي استخدم فيها كل مشارك التطبيق، عدد الوجبات، وهل سجّل 3
-- وجبات رئيسية يومياً - بلا أي قياس لوقت الاستخدام (دقائق/ساعات) ولا توزيع
-- ساعات، وبلا أي بيانات غذائية (سعرات/بروتين/كارب/دهون) إطلاقاً، لأن تحليل
-- الدراسة لا يستخدمها. لا تُخزَّن بيانات المشاركين (p_participants) في أي
-- جدول - تُعالَج بالذاكرة فقط داخل هذا النداء وتُعاد كنتيجة JSON مباشرة،
-- بلا أي insert. قراءة فقط بالكامل.
--
-- p_participants: مصفوفة JSON [{universityId, recall1Date, recall2Date}, ...]
-- (recall1Date/recall2Date اختياريان، YYYY-MM-DD). رقم المشارك "no" في
-- المخرجات = ترتيب الصف بالمصفوفة (1..N، بلا رموز) - لا studyCode بعد
-- الآن. الرقم الجامعي يُطابَق بعد تطبيعه (regexp_replace لحذف أي شيء غير
-- رقم، من الجهتين: القيمة المرفوعة وprofile.university_id معاً) - يتجاوز
-- المسافات/الرموز المخفية حول الرقم، لكن لا "يصلح" رقماً مختلفاً فعلياً عن
-- رقم التطبيق الحقيقي (تلك مسؤولية جودة بيانات الرفع، لا هذه الدالة).
--
-- لا يُستبعَد أي مشارك: كل صف بـp_participants يُعيد صفاً واحداً بالضبط في
-- النتيجة (نفس العدد بالضبط) - رقم جامعي غير موجود بجدول profile يظهر
-- بـstatus="Not registered in app" وقيم صفر، لا حذفاً.
--
-- نافذتان مستقلتان لكل مشارك:
-- * نافذة التطبيق (A) - ثابتة 14 يوماً من تاريخ تسجيل الحساب: نفس منطق
--   admin_student_window_report/admin_students_overview بالضبط (يوم 1 =
--   تاريخ auth.users.created_at بتوقيت Asia/Kuwait، يوم 14 = يوم1+13) -
--   اختُبرت مطابقتها الفعلية بـPostgres حقيقي (راجع التقرير المُسلَّم).
-- * نافذة الريكول (B) - من recall1Date إلى recall2Date شاملة الطرفين
--   بتوقيت الكويت؛ إن غابت التواريخ أو كانت recall2 قبل recall1، كل أعمدة
--   B تُعاد null (بلا أي خطأ أو تحذير طول نافذة - أُزيلت تلك التحذيرات).
--
-- تعريفات مثبّتة (meal_type الفعلية مُكتشَفة من nutrition.js/قيد قاعدة
-- البيانات: breakfast/lunch/dinner/snack فقط، وقد تكون null):
-- * "يوم مستخدَم" = تاريخ في nutrition_log ضمن النافذة فيه إدخال واحد على
--   الأقل (أي meal_type، حتى null).
-- * "وجبة رئيسية" = تركيبة (تاريخ، meal_type) من breakfast/lunch/dinner
--   فيها إدخال واحد على الأقل - لا عدد الإدخالات الخام. meal_type الفارغ
--   يُحسَب بـ"يوم مستخدَم" فقط، لا بأي عمود وجبة.
-- * "السناك" = عدد الإدخالات الخام التي نوعها snack (منفصل تماماً، لا يدخل
--   بعدّاد الوجبات الرئيسية - لا تصنيف 3/4/5 بعد الآن، أُزيل بالكامل).
-- * "سُجّل لاحقاً" = تاريخ created_at بتوقيت الكويت أكبر من nutrition_log.date.
-- * Usage % = الأيام المستخدَمة ÷ أيام النافذة × 100 (14 لنافذة A الثابتة،
--   أو طول نافذة B الفعلي).
--
-- "daily" بكل عنصر = 14 صفاً (يوم 1..14 بنافذة A فقط، ليس B) لكل مشارك
-- مسجَّل بالتطبيق (مصفوفة فارغة لغير المسجَّل - تعرضها الواجهة كصف واحد
-- "Not registered in app").
--
-- إصلاح حقيقي (وُجد بالدليل - مشاركة ظهرت "بلا استخدام" هنا بينما تقريرها
-- الفردي admin_student_window_report يُظهر 13 يوم استخدام حقيقي): عند وجود
-- أكثر من صف profile بنفس الرقم الجامعي بعد التطبيع (حسابان لنفس الشخص -
-- غالباً من أوائل مستخدمي التطبيق قبل ضبط التسجيل)، كان الاختيار بـ"order
-- by p.owner limit 1" أي الحساب الأول بترتيب معرّفه (UUID) أبجدياً - ترتيب
-- عشوائي كلياً بلا علاقة بأي الحسابين هو الحقيقي، فيختار بالخطأ أحياناً
-- الحساب المكرَّر الفارغ تماماً بينما الحساب الآخر (بنفس الرقم) فيه كل
-- النشاط الفعلي. الإصلاح: من بين كل الحسابات (owners) المطابقة لنفس الرقم
-- الجامعي بعد التطبيع، يُحتسَب لكل واحد منها أيام استخدامه الفعلية ضمن
-- نافذته الخاصة (14 يوماً من تسجيله هو - نفس حساب admin_students_overview/
-- admin_student_window_report بالضبط)، ويُختار الحساب الأكثر استخداماً
-- (أيام أكثر)؛ التعادل (نادر) يُحسَم بأقدم تسجيل ثم بمعرّف الحساب، بشكل
-- حتمي قابل لإعادة الإنتاج. هذا يضمن تطابق Days used (A) هنا مع ما يُظهره
-- admin_student_window_report لنفس الحساب تماماً دائماً - إلا في الحالة
-- الموضَّحة بالفقرة التالية عمداً (ليست خللاً، بل تصحيح لاحق مطلوب صريحاً).
--
-- إصلاح حقيقي ثانٍ (وُجد بالدليل - مشاركة أخرى مسجَّلة بالتطبيق قبل بدء
-- الدراسة بثلاثة أشهر، استخدامها الفعلي كله خلال فترة الدراسة نفسها لاحقاً،
-- فنافذة الـ14 يوماً المرتكزة على تاريخ تسجيلها فقط كانت تقع كاملة قبل بدء
-- الدراسة بأشهر، فتظهر "بلا استخدام" رغم استخدامها الحقيقي الكامل خلال
-- الدراسة): بداية نافذة A أصبحت الأكبر (greatest) بين تاريخ تسجيل الحساب
-- (بتوقيت الكويت) وrecall1Date المرفوع (إن كان تاريخاً صالحاً) - لا تاريخ
-- التسجيل فقط كما كانت - ونهايتها = تلك البداية + 13 (لا تزال 14 يوماً
-- بالضبط). إن غاب recall1Date أو كان غير صالح، تبقى البداية تاريخ التسجيل
-- كما كانت دائماً (بلا أي تغيير لتلك الحالة). الاختيار بين الحسابات المتعددة
-- (best_candidate أعلاه) يستخدم هذه النافذة الجديدة نفسها لكل حساب مرشَّح،
-- لا نافذة التسجيل القديمة - فالاختيار والحساب النهائي متّسقان دائماً معاً.
-- كل مكان يعتمد على بداية/نهاية النافذة (أيام الاستخدام، الوجبات، صفوف
-- "daily" الأربعة عشر وتواريخها، وWindow status) يستخدم هذه البداية
-- الموحَّدة فقط. نتيجة لهذا: تطابق Days used (A) مع admin_student_window_report
-- يبقى تاماً فقط عندما يكون recall1Date غائباً أو أقدم من/يساوي تاريخ
-- التسجيل (فتبقى البداية = تاريخ التسجيل، كالسابق بالضبط)؛ أما إذا كان
-- recall1Date بعد تاريخ التسجيل (حالة الجازي)، فالنتيجتان تختلفان عمداً -
-- admin_student_window_report يبقى يعرض نافذة التسجيل الثابتة دائماً (لم
-- يُطلَب تغييرها)، بينما هذه الدالة تعرض نافذة الدراسة الفعلية الصحيحة -
-- هذا الفارق مقصود تماماً، لا خلل (اختُبر الاثنان معاً على Postgres حقيقي
-- لتأكيد هذا الفارق بالضبط - راجع التقرير المُسلَّم).
create or replace function public.admin_study_usage_report(p_participants jsonb)
returns json
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  result json;
begin
  with parsed as (
    select
      ord::int as no,
      trim(coalesce(p->>'universityId', '')) as university_id_raw,
      regexp_replace(trim(coalesce(p->>'universityId', '')), '[^0-9]', '', 'g') as uid_norm,
      nullif(trim(coalesce(p->>'recall1Date', '')), '') as recall1_text,
      nullif(trim(coalesce(p->>'recall2Date', '')), '') as recall2_text,
      (case when nullif(trim(coalesce(p->>'recall1Date', '')), '') ~ '^\d{4}-\d{2}-\d{2}$'
            then nullif(trim(coalesce(p->>'recall1Date', '')), '')::date else null end) as recall1_date,
      (case when nullif(trim(coalesce(p->>'recall2Date', '')), '') ~ '^\d{4}-\d{2}-\d{2}$'
            then nullif(trim(coalesce(p->>'recall2Date', '')), '')::date else null end) as recall2_date
    from jsonb_array_elements(p_participants) with ordinality as t(p, ord)
  ),
  candidates as (
    select
      parsed.no,
      p.owner,
      p.name,
      (u.created_at at time zone 'Asia/Kuwait')::date as signup_local_date,
      (case when parsed.recall1_date is not null
            then greatest((u.created_at at time zone 'Asia/Kuwait')::date, parsed.recall1_date)
            else (u.created_at at time zone 'Asia/Kuwait')::date end) as window_start_a,
      (
        select count(distinct nl.date)
        from nutrition_log nl
        where nl.owner = p.owner
          and nl.date >= (case when parsed.recall1_date is not null
                                then greatest((u.created_at at time zone 'Asia/Kuwait')::date, parsed.recall1_date)
                                else (u.created_at at time zone 'Asia/Kuwait')::date end)::text
          and nl.date <= ((case when parsed.recall1_date is not null
                                 then greatest((u.created_at at time zone 'Asia/Kuwait')::date, parsed.recall1_date)
                                 else (u.created_at at time zone 'Asia/Kuwait')::date end) + 13)::text
      ) as window_days_used
    from parsed
    join profile p
      on parsed.uid_norm <> ''
      and regexp_replace(coalesce(p.university_id, ''), '[^0-9]', '', 'g') = parsed.uid_norm
    join auth.users u on u.id::text = p.owner
  ),
  best_candidate as (
    select distinct on (no) no, owner, name, signup_local_date, window_start_a
    from candidates
    order by no, window_days_used desc, signup_local_date asc, owner asc
  ),
  resolved as (
    select
      parsed.*,
      bc.owner,
      bc.name
    from parsed
    left join best_candidate bc on bc.no = parsed.no
  ),
  meta as (
    select
      r.*,
      (r.owner is not null) as linked,
      hp.gender,
      (u.created_at at time zone 'Asia/Kuwait')::date as signup_local_date,
      (case when r.recall1_date is not null
            then greatest((u.created_at at time zone 'Asia/Kuwait')::date, r.recall1_date)
            else (u.created_at at time zone 'Asia/Kuwait')::date end) as window_start_a,
      (r.recall1_date is not null and r.recall2_date is not null and r.recall2_date >= r.recall1_date) as valid_b,
      (case when r.recall1_date is not null and r.recall2_date is not null and r.recall2_date >= r.recall1_date
            then (r.recall2_date - r.recall1_date + 1) else null end) as window_days_b
    from resolved r
    left join health_profile hp on hp.owner = r.owner
    left join auth.users u on u.id::text = r.owner
  ),
  meta2 as (
    select
      m.*,
      (m.window_start_a + 13) as window_end_a,
      (case when m.window_start_a is not null
            then (((now() at time zone 'Asia/Kuwait')::date - m.window_start_a) + 1)
            else null end) as current_window_day
    from meta m
  ),
  logs_a as (
    select m.no, m.owner, nl.date, nl.meal_type, nl.created_at
    from meta2 m
    join nutrition_log nl on nl.owner = m.owner
    where m.linked
      and nl.date >= m.window_start_a::text
      and nl.date <= m.window_end_a::text
  ),
  logs_a_late as (
    select la.*,
      ((la.created_at at time zone 'Asia/Kuwait')::date > la.date::date) as is_late
    from logs_a la
  ),
  day_agg_a as (
    select
      no, owner, date,
      count(distinct meal_type) filter (where meal_type in ('breakfast','lunch','dinner')) as main_present,
      count(*) filter (where meal_type = 'snack') as snack_count,
      bool_or(meal_type = 'breakfast') as has_bf,
      bool_or(meal_type = 'lunch') as has_lu,
      bool_or(meal_type = 'dinner') as has_di,
      bool_or(meal_type = 'snack') as has_sn,
      count(*) as raw_count,
      bool_or(is_late) as day_late
    from logs_a_late
    group by no, owner, date
  ),
  agg_a as (
    select
      no, owner,
      count(*) as days_used_a,
      sum(main_present) as total_main_a,
      sum(snack_count) as total_snack_a,
      sum(case when main_present = 3 then 1 else 0 end) as days_3main_a,
      sum(case when has_bf then 1 else 0 end) as days_bf_a,
      sum(case when has_lu then 1 else 0 end) as days_lu_a,
      sum(case when has_di then 1 else 0 end) as days_di_a,
      sum(case when has_sn then 1 else 0 end) as days_sn_a,
      sum(raw_count) as raw_entries_a,
      sum(case when day_late then 1 else 0 end) as days_late_a,
      bool_and(main_present = 3) as all3_a
    from day_agg_a
    group by no, owner
  ),
  daily_rows as (
    select
      m.no,
      (
        select json_agg(json_build_object(
          'dayNum', gs.off + 1,
          'date', (m.window_start_a + gs.off)::text,
          'breakfast', coalesce(da.has_bf, false),
          'lunch', coalesce(da.has_lu, false),
          'dinner', coalesce(da.has_di, false),
          'snackEntries', coalesce(da.snack_count, 0),
          'mainMeals', coalesce(da.main_present, 0),
          'entries', coalesce(da.raw_count, 0),
          'loggedLater', coalesce(da.day_late, false)
        ) order by gs.off)
        from generate_series(0, 13) as gs(off)
        left join day_agg_a da on da.no = m.no and da.date = (m.window_start_a + gs.off)::text
      ) as daily
    from meta2 m
    where m.linked
  ),
  logs_b as (
    select m.no, m.owner, nl.date, nl.meal_type
    from meta2 m
    join nutrition_log nl on nl.owner = m.owner
    where m.valid_b
      and nl.date >= m.recall1_date::text and nl.date <= m.recall2_date::text
  ),
  day_agg_b as (
    select
      no, owner, date,
      count(distinct meal_type) filter (where meal_type in ('breakfast','lunch','dinner')) as main_present
    from logs_b
    group by no, owner, date
  ),
  agg_b as (
    select
      no, owner,
      count(*) as days_used_b,
      sum(main_present) as total_main_b,
      sum(case when main_present = 3 then 1 else 0 end) as days_3main_b,
      bool_and(main_present = 3) as all3_b
    from day_agg_b
    group by no, owner
  )
  select json_agg(row_to_json(x) order by x."no") into result
  from (
    select
      m.no as "no",
      m.university_id_raw as "universityId",
      m.name,
      (case m.gender when 'male' then 'Male' when 'female' then 'Female' else 'Not set' end) as "sex",
      (case
         when not m.linked then 'Not registered in app'
         when coalesce(aa.days_used_a, 0) = 0 then 'Registered - no logs'
         else 'Used'
       end) as "status",
      (case
         when not m.linked then null
         when m.current_window_day > 14 then 'Complete'
         else 'Day ' || m.current_window_day || ' of 14'
       end) as "windowStatus",
      m.signup_local_date as "joinDate",
      m.window_end_a as "appWindowEnd",
      coalesce(aa.days_used_a, 0) as "daysUsedA",
      round(coalesce(aa.days_used_a, 0)::numeric / 14 * 100, 1) as "usagePctA",
      coalesce(aa.total_main_a, 0) as "totalMainMealsA",
      coalesce(aa.total_snack_a, 0) as "snackEntriesA",
      coalesce(aa.days_3main_a, 0) as "days3MainA",
      (case when coalesce(aa.days_used_a, 0) = 0 then false else coalesce(aa.all3_a, false) end) as "logged3MainEveryDayA",
      coalesce(aa.days_bf_a, 0) as "daysWithBreakfast",
      coalesce(aa.days_lu_a, 0) as "daysWithLunch",
      coalesce(aa.days_di_a, 0) as "daysWithDinner",
      coalesce(aa.days_sn_a, 0) as "daysWithSnack",
      coalesce(aa.days_late_a, 0) as "daysLoggedLater",
      coalesce(aa.raw_entries_a, 0) as "rawEntries",
      m.recall1_text as "recall1",
      m.recall2_text as "recall2",
      m.window_days_b as "windowDaysB",
      (case when m.valid_b then coalesce(ab.days_used_b, 0) else null end) as "daysUsedB",
      (case when m.valid_b and m.window_days_b > 0 then round(coalesce(ab.days_used_b, 0)::numeric / m.window_days_b * 100, 1) else null end) as "usagePctB",
      (case when m.valid_b then coalesce(ab.total_main_b, 0) else null end) as "totalMainMealsB",
      (case when m.valid_b then coalesce(ab.days_3main_b, 0) else null end) as "days3MainB",
      (case when not m.valid_b then null
            when coalesce(ab.days_used_b, 0) = 0 then false
            else coalesce(ab.all3_b, false) end) as "logged3MainEveryDayB",
      coalesce(dr.daily, '[]'::json) as "daily"
    from meta2 m
    left join agg_a aa on aa.no = m.no
    left join agg_b ab on ab.no = m.no
    left join daily_rows dr on dr.no = m.no
  ) x;
  return result;
end;
$$;
revoke all on function public.admin_study_usage_report(jsonb) from public, anon, authenticated;
grant execute on function public.admin_study_usage_report(jsonb) to service_role;

-- ============================================================
-- مفتاح أدمن مؤقت: السماح بتسجيل الأكل لأي تاريخ ماضٍ (تجاوز حد الـ14 يوماً
-- الاعتيادي للخلف) - لحالات عطل حقيقي يفوّت فيها المستخدمون تسجيل أكلهم في
-- أيامهم الفعلية. مغلق افتراضياً (نفس حد 14 يوماً كما كان دائماً، بلا أي
-- تغيير بالسلوك الاعتيادي). يُفتح الأدمن يدوياً بمدة محدَّدة (6/24/72
-- ساعة)، ويُغلق تلقائياً بعد انتهاء تلك المدة (بالفحص عند كل إدخال فعلي -
-- لا وظيفة مجدولة منفصلة) أو يدوياً بزر واحد بأي وقت. لا علاقة له بتاريخ
-- مستقبلي إطلاقاً (ذلك مرفوض دائماً بلا استثناء، بصرف النظر عن هذا المفتاح).
-- ============================================================

-- جدول إعدادات عام صغير بمفتاح/قيمة (jsonb) - بُني عاماً كـkey/value
-- لإعادة استخدامه لإعدادات مستقبلية مشابهة بلا تغيير بنيوي، لكن يُستخدَم
-- هنا لمفتاح واحد فقط (allow_old_dates) بالقيمة {enabled, closes_at}.
create table if not exists app_settings (
  key        text primary key,
  value      jsonb not null,
  updated_at timestamptz not null default now()
);
alter table app_settings enable row level security;

-- القراءة مسموحة لأي مستخدم مسجَّل دخول، لكن فقط لمفتاح allow_old_dates
-- تحديداً - التطبيق يحتاج قراءة هذا المفتاح تحديداً بلا أي نداء خادم
-- (NutritionView: هل النافذة مفتوحة الآن فعلياً؟ وتبويب "المشرفين" لعرض
-- الحالة). أي مفتاح إعدادات آخر قد يُضاف لاحقاً لهذا الجدول نفسه يحتاج
-- policy خاصة به صريحة - لا هذه تلقائياً.
drop policy if exists app_settings_select_allow_old_dates on app_settings;
create policy app_settings_select_allow_old_dates on app_settings for select to authenticated
  using (key = 'allow_old_dates');

-- لا أي policy لـinsert/update/delete لأي دور عادي - الكتابة حصراً من
-- netlify/functions/admin-report.js (mode=setAllowOldDates) بمفتاح
-- service_role بعد فحص بريد الأدمن بالخادم (يتجاوز RLS كلياً بامتياز
-- bypassrls الخاص بالدور نفسه، لا بأي policy هنا) - تماماً كبقية الكتابات
-- الإدارية بهذا الملف (admin_messages مثلاً).
insert into app_settings (key, value)
values ('allow_old_dates', jsonb_build_object('enabled', false, 'closes_at', null))
on conflict (key) do nothing;

-- سجل تدقيق فتح/إغلاق كل إعداد إداري (مفتاح واحد لكل صف هنا: allow_old_dates
-- فقط حالياً) - من فعل الإجراء ومتى وما القيمة الجديدة، للمراجعة اليدوية
-- لاحقاً (SQL Editor مباشرة) - لا قراءة ولا كتابة من تطبيق العميل بأي دور
-- عادي إطلاقاً (RLS مفعّل بلا أي policy، نفس نمط حصر blocked_users تماماً
-- أعلى هذا الملف). لا بيانات مستخدمين هنا بأي شكل.
create table if not exists admin_setting_log (
  id        bigint generated always as identity primary key,
  key       text not null,
  action    text not null check (action in ('opened', 'closed')),
  value     jsonb not null,
  actor     text,
  acted_at  timestamptz not null default now()
);
alter table admin_setting_log enable row level security;

-- حارس حقيقي لحد الـ14 يوماً للخلف على nutrition_log (لا تعطيل زر بالواجهة
-- فقط - أي طلب مباشر لـinsert/update عبر supabase-js أو REST يتجاوز
-- الواجهة يُرفض أيضاً). SECURITY DEFINER ضروري هنا (نفس سبب
-- prevent_blocked_university_id أعلاه بالضبط بالمبدأ): تحوّط لقراءة
-- app_settings يعمل بصرف النظر عن أي تفصيل بسياسة RLS - لا اعتماد وحيد
-- عليها.
--
-- يُفحص فقط عند INSERT، أو عند UPDATE غيَّر عمود date فعلياً (is not
-- distinct from - لا الاعتماد وحيداً على "before update of date" الذي
-- يُطلِق التريغر لمجرّد ذِكر العمود بجملة SET حتى لو لم تتغيّر قيمته فعلياً)
-- - تعديل إدخال قديم موجود (تصحيح سعرات/بروتين...، كما تفعل
-- updateNutritionEntry في store.js التي لا تُرسِل عمود date أصلاً) لا
-- يستدعي هذا الفحص إطلاقاً، فيستمر العمل عليه بلا أي أثر لهذه الميزة - ولا
-- تأثير على أي حذف (لا تريغر عليه إطلاقاً).
--
-- تاريخ مستقبلي: مرفوض دائماً بلا أي استثناء - المفتاح يسمح بتجاوز الحد
-- الخلفي فقط، لا علاقة له بالمستقبل إطلاقاً.
create or replace function public.enforce_nutrition_log_date_window()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_today_kw date;
  v_floor_kw date;
  v_override jsonb;
  v_override_open boolean;
begin
  if tg_op = 'UPDATE' and new.date is not distinct from old.date then
    return new;
  end if;

  v_today_kw := (now() at time zone 'Asia/Kuwait')::date;

  if new.date::date > v_today_kw then
    raise exception 'FUTURE_DATE_NOT_ALLOWED'
      using errcode = 'P0001',
            detail = 'Nutrition log entries cannot be dated in the future.';
  end if;

  v_floor_kw := v_today_kw - 13;
  if new.date::date >= v_floor_kw then
    return new;
  end if;

  select value into v_override from app_settings where key = 'allow_old_dates';
  v_override_open := coalesce((v_override->>'enabled')::boolean, false)
    and v_override->>'closes_at' is not null
    and (v_override->>'closes_at')::timestamptz > now();

  if not v_override_open then
    raise exception 'DATE_TOO_OLD'
      using errcode = 'P0001',
            detail = 'Entries older than 14 days require the admin override to be open.';
  end if;

  return new;
end;
$$;
drop trigger if exists trg_enforce_nutrition_log_date_window on public.nutrition_log;
create trigger trg_enforce_nutrition_log_date_window
  before insert or update of date on public.nutrition_log
  for each row
  execute function public.enforce_nutrition_log_date_window();

-- إجبار طبقة PostgREST (التي تُعرِّض RPC عبر supabase.rpc(...)) على إعادة
-- تحميل ذاكرتها المؤقتة للمخطط فوراً، بدل انتظار إعادة التحميل التلقائية
-- (تحدث عادة خلال ثوانٍ، لكن قد تتأخر) - يضمن أن get_group_by_invite_code
-- الجديدة معروفة لدى واجهة الـAPI فور تنفيذ هذا الملف مباشرة.
notify pgrst, 'reload schema';

-- إزالة سياسة masar_all القديمة المفتوحة (using true لدور anon) من كل جدول
-- ما زالت عليه: السياسات تُجمَع بـ"أو"، فوجودها كان يُلغي أثر سياسات
-- user_own أعلاه ويسمح لأي شخص بقراءة/تعديل/حذف بيانات كل المستخدمين.
do $$
declare t record;
begin
  for t in select tablename from pg_policies where schemaname = 'public' and policyname = 'masar_all' loop
    execute format('drop policy masar_all on public.%I', t.tablename);
  end loop;
end $$;
