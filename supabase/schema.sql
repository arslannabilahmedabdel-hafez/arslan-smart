-- ============================================================================
--  ARSLAN SMART — مخطط قاعدة البيانات الكامل (PostgreSQL / Supabase)
--  نفّذ هذا الملف من: Supabase Dashboard → SQL Editor → New query → Run
-- ============================================================================

-- ────────────────────────────────────────────────────────────────────────────
--  0) الإضافات
-- ────────────────────────────────────────────────────────────────────────────
create extension if not exists "uuid-ossp";

-- ────────────────────────────────────────────────────────────────────────────
--  1) الجداول
-- ────────────────────────────────────────────────────────────────────────────

-- 1.1 ملفات المستخدمين (يمتد جدول auth.users)
create table if not exists public.profiles (
  id          uuid primary key references auth.users (id) on delete cascade,
  full_name   text        not null default '',
  phone       text,
  address     text,
  role        text        not null default 'customer'
              check (role in ('admin', 'customer')),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

comment on table public.profiles is 'بيانات المستخدمين مع تحديد الدور (مدير/عميل)';

-- 1.2 التصنيفات
create table if not exists public.categories (
  id          uuid primary key default uuid_generate_v4(),
  name        text        not null,
  description text,
  sort_order  integer     not null default 0,
  created_at  timestamptz not null default now()
);

-- 1.3 المنتجات
create table if not exists public.products (
  id          uuid primary key default uuid_generate_v4(),
  name        text        not null,
  description text,
  price       numeric(12, 2) not null default 0 check (price >= 0),
  category_id uuid        references public.categories (id) on delete set null,
  stock       integer     not null default 0 check (stock >= 0),
  image_url   text,
  is_active   boolean     not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

-- 1.4 الطلبات
create table if not exists public.orders (
  id            uuid primary key default uuid_generate_v4(),
  order_number  text        not null unique,
  customer_id   uuid        not null references public.profiles (id) on delete cascade,
  status        text        not null default 'pending'
                check (status in ('pending', 'completed', 'cancelled')),
  total         numeric(12, 2) not null default 0,
  notes         text,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

-- 1.5 عناصر الطلب
create table if not exists public.order_items (
  id           uuid primary key default uuid_generate_v4(),
  order_id     uuid        not null references public.orders (id) on delete cascade,
  product_id   uuid        references public.products (id) on delete set null,
  product_name text        not null,
  unit_price   numeric(12, 2) not null default 0,
  quantity     integer     not null default 1 check (quantity > 0),
  subtotal     numeric(12, 2) generated always as (unit_price * quantity) stored
);

-- 1.6 إعدادات التطبيق (صف واحد فقط id = 1)
create table if not exists public.app_settings (
  id            integer primary key default 1 check (id = 1),
  app_name      text not null default 'ARSLAN SMART',
  logo_url      text,
  phone         text,
  email         text,
  address       text,
  whatsapp      text,
  about         text,
  currency      text not null default 'ر.س',
  primary_color text not null default '#2E7BFF',
  updated_at    timestamptz not null default now()
);

-- ────────────────────────────────────────────────────────────────────────────
--  2) الفهارس
-- ────────────────────────────────────────────────────────────────────────────
create index if not exists idx_products_category  on public.products (category_id);
create index if not exists idx_products_active    on public.products (is_active);
create index if not exists idx_orders_customer    on public.orders (customer_id);
create index if not exists idx_orders_status      on public.orders (status);
create index if not exists idx_order_items_order  on public.order_items (order_id);
create index if not exists idx_profiles_role      on public.profiles (role);

-- ────────────────────────────────────────────────────────────────────────────
--  3) الدوال والـ Triggers
-- ────────────────────────────────────────────────────────────────────────────

-- 3.1 هل المستخدم الحالي مدير؟
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin'
  );
$$;

-- 3.2 تحديث updated_at تلقائياً
create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists trg_products_updated on public.products;
create trigger trg_products_updated
  before update on public.products
  for each row execute function public.touch_updated_at();

drop trigger if exists trg_orders_updated on public.orders;
create trigger trg_orders_updated
  before update on public.orders
  for each row execute function public.touch_updated_at();

drop trigger if exists trg_profiles_updated on public.profiles;
create trigger trg_profiles_updated
  before update on public.profiles
  for each row execute function public.touch_updated_at();

-- 3.3 إنشاء ملف شخصي تلقائياً عند التسجيل (دور العميل دائماً)
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, phone, address, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    nullif(new.raw_user_meta_data ->> 'phone', ''),
    nullif(new.raw_user_meta_data ->> 'address', ''),
    'customer'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- 3.4 منع ترقية الصلاحية (role) من جهة العميل
create or replace function public.prevent_role_escalation()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.role is distinct from old.role and not public.is_admin() then
    new.role := old.role;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_prevent_role_escalation on public.profiles;
create trigger trg_prevent_role_escalation
  before update on public.profiles
  for each row execute function public.prevent_role_escalation();

-- ────────────────────────────────────────────────────────────────────────────
--  4) دالة إنشاء الطلب (ذرّية: تحقق من المخزون + حساب الإجمالي + خصم الكمية)
-- ────────────────────────────────────────────────────────────────────────────
create or replace function public.create_order(
  p_items jsonb,
  p_notes text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid          uuid := auth.uid();
  v_order_id     uuid;
  v_order_number text;
  v_total        numeric(12, 2) := 0;
  v_item         jsonb;
  v_product      public.products%rowtype;
  v_qty          integer;
begin
  if v_uid is null then
    raise exception 'AUTH_REQUIRED';
  end if;

  if p_items is null or jsonb_typeof(p_items) <> 'array'
     or jsonb_array_length(p_items) = 0 then
    raise exception 'EMPTY_CART';
  end if;

  v_order_number := 'ARS-' || to_char(now(), 'YYMMDD') || '-' ||
                    lpad((floor(random() * 99999))::int::text, 5, '0');

  insert into public.orders (customer_id, order_number, status, total, notes)
  values (v_uid, v_order_number, 'pending', 0, nullif(btrim(p_notes), ''))
  returning id into v_order_id;

  for v_item in select * from jsonb_array_elements(p_items)
  loop
    v_qty := greatest(coalesce((v_item ->> 'quantity')::int, 1), 1);

    select * into v_product
    from public.products
    where id = (v_item ->> 'product_id')::uuid
      and is_active = true;

    if not found then
      raise exception 'PRODUCT_NOT_FOUND';
    end if;

    if v_product.stock < v_qty then
      raise exception 'INSUFFICIENT_STOCK:%', v_product.name;
    end if;

    insert into public.order_items (order_id, product_id, product_name, unit_price, quantity)
    values (v_order_id, v_product.id, v_product.name, v_product.price, v_qty);

    v_total := v_total + (v_product.price * v_qty);

    update public.products
    set stock = stock - v_qty
    where id = v_product.id;
  end loop;

  update public.orders set total = v_total where id = v_order_id;

  return jsonb_build_object(
    'id', v_order_id,
    'order_number', v_order_number,
    'total', v_total
  );
end;
$$;

-- ────────────────────────────────────────────────────────────────────────────
--  5) تفعيل RLS وسياسات الصلاحيات
-- ────────────────────────────────────────────────────────────────────────────
alter table public.profiles     enable row level security;
alter table public.categories   enable row level security;
alter table public.products     enable row level security;
alter table public.orders       enable row level security;
alter table public.order_items  enable row level security;
alter table public.app_settings enable row level security;

-- 5.1 profiles ───────────────────────────────────────────────────────────────
drop policy if exists "profiles_select_own_or_admin" on public.profiles;
create policy "profiles_select_own_or_admin"
  on public.profiles for select
  to authenticated
  using (id = auth.uid() or public.is_admin());

drop policy if exists "profiles_insert_self" on public.profiles;
create policy "profiles_insert_self"
  on public.profiles for insert
  to authenticated
  with check (id = auth.uid());

drop policy if exists "profiles_update_own_or_admin" on public.profiles;
create policy "profiles_update_own_or_admin"
  on public.profiles for update
  to authenticated
  using (id = auth.uid() or public.is_admin())
  with check (id = auth.uid() or public.is_admin());

drop policy if exists "profiles_delete_admin" on public.profiles;
create policy "profiles_delete_admin"
  on public.profiles for delete
  to authenticated
  using (public.is_admin());

-- 5.2 categories ─────────────────────────────────────────────────────────────
drop policy if exists "categories_read_all" on public.categories;
create policy "categories_read_all"
  on public.categories for select
  to anon, authenticated
  using (true);

drop policy if exists "categories_write_admin" on public.categories;
create policy "categories_write_admin"
  on public.categories for insert
  to authenticated
  with check (public.is_admin());

drop policy if exists "categories_update_admin" on public.categories;
create policy "categories_update_admin"
  on public.categories for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "categories_delete_admin" on public.categories;
create policy "categories_delete_admin"
  on public.categories for delete
  to authenticated
  using (public.is_admin());

-- 5.3 products ───────────────────────────────────────────────────────────────
drop policy if exists "products_read_active" on public.products;
create policy "products_read_active"
  on public.products for select
  to anon, authenticated
  using (is_active = true or public.is_admin());

drop policy if exists "products_insert_admin" on public.products;
create policy "products_insert_admin"
  on public.products for insert
  to authenticated
  with check (public.is_admin());

drop policy if exists "products_update_admin" on public.products;
create policy "products_update_admin"
  on public.products for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "products_delete_admin" on public.products;
create policy "products_delete_admin"
  on public.products for delete
  to authenticated
  using (public.is_admin());

-- 5.4 orders ─────────────────────────────────────────────────────────────────
drop policy if exists "orders_select_own_or_admin" on public.orders;
create policy "orders_select_own_or_admin"
  on public.orders for select
  to authenticated
  using (customer_id = auth.uid() or public.is_admin());

drop policy if exists "orders_insert_own" on public.orders;
create policy "orders_insert_own"
  on public.orders for insert
  to authenticated
  with check (customer_id = auth.uid());

drop policy if exists "orders_update_admin" on public.orders;
create policy "orders_update_admin"
  on public.orders for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "orders_delete_admin" on public.orders;
create policy "orders_delete_admin"
  on public.orders for delete
  to authenticated
  using (public.is_admin());

-- 5.5 order_items ────────────────────────────────────────────────────────────
drop policy if exists "order_items_select_own_or_admin" on public.order_items;
create policy "order_items_select_own_or_admin"
  on public.order_items for select
  to authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.orders o
      where o.id = order_items.order_id and o.customer_id = auth.uid()
    )
  );

drop policy if exists "order_items_insert_own" on public.order_items;
create policy "order_items_insert_own"
  on public.order_items for insert
  to authenticated
  with check (
    exists (
      select 1 from public.orders o
      where o.id = order_items.order_id and o.customer_id = auth.uid()
    )
  );

drop policy if exists "order_items_delete_admin" on public.order_items;
create policy "order_items_delete_admin"
  on public.order_items for delete
  to authenticated
  using (public.is_admin());

-- 5.6 app_settings ───────────────────────────────────────────────────────────
drop policy if exists "settings_read_all" on public.app_settings;
create policy "settings_read_all"
  on public.app_settings for select
  to anon, authenticated
  using (true);

drop policy if exists "settings_insert_admin" on public.app_settings;
create policy "settings_insert_admin"
  on public.app_settings for insert
  to authenticated
  with check (public.is_admin());

drop policy if exists "settings_update_admin" on public.app_settings;
create policy "settings_update_admin"
  on public.app_settings for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- ────────────────────────────────────────────────────────────────────────────
--  6) حاوية الصور (Storage)
-- ────────────────────────────────────────────────────────────────────────────
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'product-images',
  'product-images',
  true,
  5242880,
  array['image/png', 'image/jpeg', 'image/webp', 'image/gif']
)
on conflict (id) do update
  set public = true,
      file_size_limit = 5242880,
      allowed_mime_types = array['image/png', 'image/jpeg', 'image/webp', 'image/gif'];

drop policy if exists "product_images_public_read" on storage.objects;
create policy "product_images_public_read"
  on storage.objects for select
  to anon, authenticated
  using (bucket_id = 'product-images');

drop policy if exists "product_images_admin_insert" on storage.objects;
create policy "product_images_admin_insert"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'product-images' and public.is_admin());

drop policy if exists "product_images_admin_update" on storage.objects;
create policy "product_images_admin_update"
  on storage.objects for update
  to authenticated
  using (bucket_id = 'product-images' and public.is_admin());

drop policy if exists "product_images_admin_delete" on storage.objects;
create policy "product_images_admin_delete"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'product-images' and public.is_admin());

-- ────────────────────────────────────────────────────────────────────────────
--  7) الصف الافتراضي للإعدادات
-- ────────────────────────────────────────────────────────────────────────────
insert into public.app_settings (id, app_name, phone, email, whatsapp, address, about, currency, primary_color)
values (
  1,
  'ARSLAN SMART',
  '+966500000000',
  'info@arslansmart.com',
  '+966500000000',
  'الرياض — المملكة العربية السعودية',
  'ARSLAN SMART متجرك الذكي للإلكترونيات والإكسسوارات الفاخرة.',
  'ر.س',
  '#2E7BFF'
)
on conflict (id) do nothing;

-- ============================================================================
--  ✅ انتهى المخطط. الخطوة التالية: إنشاء حساب المدير (انظر supabase/README-admin.md)
-- ============================================================================
