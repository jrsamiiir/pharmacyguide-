-- PharmaGuide Egypt: initial schema scaffold.
-- Apply in a fresh Supabase project. No medicine records are seeded.
create extension if not exists pgcrypto;
create extension if not exists pg_trgm;

create type public.review_status as enum ('draft','in_review','approved','rejected','archived');
create type public.alternative_type as enum ('generic_equivalent','pharmaceutical_alternative','therapeutic_alternative');
create type public.interaction_severity as enum ('contraindicated','major','moderate','minor','unknown');

create table public.countries (
  id uuid primary key default gen_random_uuid(),
  iso2 char(2) not null unique,
  name_en text not null,
  name_ar text,
  created_at timestamptz not null default now()
);

create table public.user_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  professional_role text not null default 'student'
    check (professional_role in ('pharmacist','physician','student','other')),
  country_id uuid references public.countries(id),
  preferred_language text not null default 'ar'
    check (preferred_language in ('ar','en')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.manufacturers (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  country_id uuid references public.countries(id),
  website text,
  created_at timestamptz not null default now(),
  unique(name, country_id)
);

create table public.active_ingredients (
  id uuid primary key default gen_random_uuid(),
  inn_name text not null unique,
  name_ar text,
  description text,
  created_at timestamptz not null default now()
);

create table public.medicines (
  id uuid primary key default gen_random_uuid(),
  brand_name text not null,
  brand_name_ar text,
  manufacturer_id uuid references public.manufacturers(id),
  country_id uuid not null references public.countries(id),
  dosage_form text,
  strength_text text,
  route text,
  registration_number text,
  registration_status text not null default 'unknown'
    check (registration_status in ('registered','not_registered','suspended','withdrawn','unknown')),
  is_published boolean not null default false,
  review_status public.review_status not null default 'draft',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.medicine_ingredients (
  medicine_id uuid not null references public.medicines(id) on delete cascade,
  ingredient_id uuid not null references public.active_ingredients(id),
  quantity text,
  is_primary boolean not null default false,
  primary key (medicine_id, ingredient_id)
);

create table public.drug_references (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  publisher text,
  source_url text,
  source_type text not null default 'other',
  country_id uuid references public.countries(id),
  publication_date date,
  accessed_at timestamptz not null default now(),
  license_notes text,
  created_at timestamptz not null default now()
);

create table public.medicine_sources (
  id uuid primary key default gen_random_uuid(),
  medicine_id uuid not null references public.medicines(id) on delete cascade,
  reference_id uuid not null references public.drug_references(id),
  claim_description text not null,
  last_verified_at timestamptz,
  reviewer_id uuid references auth.users(id),
  review_status public.review_status not null default 'draft'
);

create table public.medicine_information (
  id uuid primary key default gen_random_uuid(),
  medicine_id uuid not null references public.medicines(id) on delete cascade,
  section_key text not null,
  content jsonb not null,
  language text not null default 'en' check (language in ('ar','en')),
  review_status public.review_status not null default 'draft',
  reference_id uuid references public.drug_references(id),
  last_reviewed_at timestamptz,
  reviewer_id uuid references auth.users(id),
  created_at timestamptz not null default now(),
  unique(medicine_id, section_key, language)
);

create table public.medicine_alternatives (
  id uuid primary key default gen_random_uuid(),
  source_medicine_id uuid not null references public.medicines(id) on delete cascade,
  target_medicine_id uuid not null references public.medicines(id) on delete cascade,
  alternative_kind public.alternative_type not null,
  rationale text,
  warnings text,
  reference_id uuid references public.drug_references(id),
  review_status public.review_status not null default 'draft',
  reviewer_id uuid references auth.users(id),
  created_at timestamptz not null default now(),
  check (source_medicine_id <> target_medicine_id),
  unique(source_medicine_id, target_medicine_id, alternative_kind)
);

create table public.drug_interactions (
  id uuid primary key default gen_random_uuid(),
  ingredient_a_id uuid not null references public.active_ingredients(id),
  ingredient_b_id uuid not null references public.active_ingredients(id),
  severity public.interaction_severity not null default 'unknown',
  mechanism text,
  clinical_effect text,
  management text,
  reference_id uuid references public.drug_references(id),
  review_status public.review_status not null default 'draft',
  reviewer_id uuid references auth.users(id),
  last_reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  check (ingredient_a_id <> ingredient_b_id)
);

create table public.safety_alerts (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  summary text not null,
  body text,
  authority text,
  source_url text,
  country_id uuid references public.countries(id),
  published_at timestamptz,
  review_status public.review_status not null default 'draft',
  created_at timestamptz not null default now()
);

create table public.audit_logs (
  id bigint generated always as identity primary key,
  actor_id uuid references auth.users(id),
  action text not null,
  table_name text,
  record_id uuid,
  details jsonb,
  created_at timestamptz not null default now()
);

create index medicines_brand_name_trgm_idx
  on public.medicines using gin (brand_name gin_trgm_ops);
create index medicines_brand_name_ar_trgm_idx
  on public.medicines using gin (brand_name_ar gin_trgm_ops);
create index ingredients_inn_trgm_idx
  on public.active_ingredients using gin (inn_name gin_trgm_ops);
create index medicines_country_status_idx
  on public.medicines(country_id, registration_status, is_published);
create index medicine_information_lookup_idx
  on public.medicine_information(medicine_id, section_key, language);

-- RLS: enable on every exposed table. Public users can read only approved/published
-- reference content. Write permissions are intentionally not granted to client roles.
alter table public.countries enable row level security;
alter table public.user_profiles enable row level security;
alter table public.manufacturers enable row level security;
alter table public.active_ingredients enable row level security;
alter table public.medicines enable row level security;
alter table public.medicine_ingredients enable row level security;
alter table public.drug_references enable row level security;
alter table public.medicine_sources enable row level security;
alter table public.medicine_information enable row level security;
alter table public.medicine_alternatives enable row level security;
alter table public.drug_interactions enable row level security;
alter table public.safety_alerts enable row level security;
alter table public.audit_logs enable row level security;

create policy "published countries readable" on public.countries
for select to anon, authenticated using (true);

create policy "own profile readable" on public.user_profiles
for select to authenticated using (auth.uid() = id);
create policy "own profile insertable" on public.user_profiles
for insert to authenticated with check (auth.uid() = id);
create policy "own profile updatable" on public.user_profiles
for update to authenticated using (auth.uid() = id) with check (auth.uid() = id);

create policy "published manufacturers readable" on public.manufacturers
for select to anon, authenticated using (
  exists (select 1 from public.medicines m
          where m.manufacturer_id = manufacturers.id
            and m.is_published = true
            and m.review_status = 'approved')
);

create policy "ingredients used by published medicines readable" on public.active_ingredients
for select to anon, authenticated using (
  exists (select 1 from public.medicine_ingredients mi
          join public.medicines m on m.id = mi.medicine_id
          where mi.ingredient_id = active_ingredients.id
            and m.is_published = true and m.review_status = 'approved')
);

create policy "published medicines readable" on public.medicines
for select to anon, authenticated
using (is_published = true and review_status = 'approved');

create policy "published medicine ingredients readable" on public.medicine_ingredients
for select to anon, authenticated using (
  exists (select 1 from public.medicines m
          where m.id = medicine_ingredients.medicine_id
            and m.is_published = true and m.review_status = 'approved')
);

create policy "references for published content readable" on public.drug_references
for select to anon, authenticated using (
  exists (select 1 from public.medicine_sources ms
          join public.medicines m on m.id = ms.medicine_id
          where ms.reference_id = references.id
            and ms.review_status = 'approved'
            and m.is_published = true and m.review_status = 'approved')
);

create policy "published medicine sources readable" on public.medicine_sources
for select to anon, authenticated using (
  review_status = 'approved' and exists (
    select 1 from public.medicines m
    where m.id = medicine_sources.medicine_id
      and m.is_published = true and m.review_status = 'approved'
  )
);

create policy "approved medicine information readable" on public.medicine_information
for select to anon, authenticated using (
  review_status = 'approved' and exists (
    select 1 from public.medicines m
    where m.id = medicine_information.medicine_id
      and m.is_published = true and m.review_status = 'approved'
  )
);

create policy "approved alternatives readable" on public.medicine_alternatives
for select to anon, authenticated using (review_status = 'approved');

create policy "approved interactions readable" on public.drug_interactions
for select to anon, authenticated using (review_status = 'approved');

create policy "published safety alerts readable" on public.safety_alerts
for select to anon, authenticated using (review_status = 'approved');

-- Audit logs are server-side only. No client policies are created.
-- Production deployment must also configure grants, reviewer/admin authorization,
-- trusted server-side write paths, backups, and security tests.
