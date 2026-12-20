# إنشاء حساب المدير (Admin)

التطبيق يستخدم **حساباً واحداً لتسجيل الدخول** ويحدد الواجهة تلقائياً حسب عمود
`role` في جدول `profiles`. أي حساب جديد يُسجّله التطبيق يُنشأ بدور `customer`،
ولذلك يجب ترقية حساب المدير يدوياً من لوحة تحكم Supabase (خطوة لمرة واحدة).

---

## الطريقة الأولى (الأسرع) — من واجهة Authentication

1. افتح مشروعك على [supabase.com](https://supabase.com) → **Authentication** → **Users**
2. اضغط **Add user** → **Create new user**
3. أدخل بريد المدير وكلمة المرور (مثال: `admin@arslansmart.com` / `Admin@12345`)
4. فعّل خيار **Auto Confirm User** حتى يتمكن من الدخول فوراً
5. انسخ الـ **User UID** الخاص بالحساب

ثم نفّذ في **SQL Editor**:

```sql
update public.profiles
set role = 'admin',
    full_name = 'مدير المتجر'
where id = 'الصق-هنا-الـ-UID';
```

> إن لم يُنشأ صف في `profiles` تلقائياً (نادراً)، أنشئه يدوياً:
>
> ```sql
> insert into public.profiles (id, full_name, role)
> values ('الصق-هنا-الـ-UID', 'مدير المتجر', 'admin')
> on conflict (id) do update set role = 'admin';
> ```

---

## الطريقة الثانية — من SQL مباشرة

استبدل البريد وكلمة المرور ثم نفّذ:

```sql
-- 1) إنشاء المستخدم (يتطلب تفعيل pgcrypto الموجود افتراضياً في Supabase)
select auth.admin_create_user(
  'admin@arslansmart.com',
  'Admin@12345',
  true
);
```

أو الأسهل: أنشئ المستخدم من واجهة **Authentication → Users** كما في الطريقة الأولى،
ثم رقّي دوره بالأمر أعلاه.

---

## التحقق من نجاح الترقية

```sql
select id, full_name, role from public.profiles where role = 'admin';
```

يجب أن يظهر صف واحد على الأقل بدور `admin`.

بعد ذلك سجّل الدخول من التطبيق بنفس البريد وكلمة المرور، وستفتح **لوحة تحكم المدير**
بدل واجهة العميل.

---

## ملاحظات أمنية مهمة

- لا تضع مفتاح `service_role` داخل التطبيق أبداً — فقط `anon key`.
- سياسات RLS في `schema.sql` تمنع أي عميل من التعديل أو الحذف حتى لو عدّل التطبيق،
  لأن التحقق يتم على مستوى قاعدة البيانات عبر الدالة `public.is_admin()`.
- trigger `prevent_role_escalation` يمنع أي مستخدم من ترقية نفسه إلى مدير
  عبر تعديل الملف الشخصي.
- يمكنك إضافة أكثر من مدير بنفس الطريقة عند الحاجة.
