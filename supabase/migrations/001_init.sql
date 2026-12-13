-- 001_init.sql: Skema awal KosFinder dan aturan akses Row Level Security (RLS)

create extension if not exists pgcrypto;

create table if not exists public.kos_listings (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null check (char_length(trim(name)) > 0),
  area text not null check (char_length(trim(area)) > 0),
  kos_type text not null check (kos_type in ('Putra', 'Putri', 'Campur')),
  price integer not null check (price > 0),
  available_rooms integer not null default 1 check (available_rooms >= 0),
  facilities text[] not null default '{}',
  description text not null default '',
  contact_phone text not null check (char_length(trim(contact_phone)) > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_kos_listings_owner_id on public.kos_listings (owner_id);
create index if not exists idx_kos_listings_price on public.kos_listings (price);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_kos_listings_updated_at on public.kos_listings;
create trigger trg_kos_listings_updated_at
before update on public.kos_listings
for each row
execute function public.set_updated_at();

alter table public.kos_listings enable row level security;

-- 1. Semua pengguna (termasuk pencari tanpa login) boleh melihat daftar & detail kos
drop policy if exists "Semua orang bisa melihat kos" on public.kos_listings;
create policy "Semua orang bisa melihat kos"
on public.kos_listings
for select
to anon, authenticated
using (true);

-- 2. Hanya pemilik yang login boleh menambah kos dengan owner_id miliknya sendiri
drop policy if exists "Pemilik terautentikasi bisa menambah kos sendiri" on public.kos_listings;
create policy "Pemilik terautentikasi bisa menambah kos sendiri"
on public.kos_listings
for insert
to authenticated
with check (auth.uid() = owner_id);

-- 3. Hanya pemilik yang bersangkutan boleh mengubah kos miliknya sendiri
drop policy if exists "Pemilik hanya bisa mengubah kos miliknya" on public.kos_listings;
create policy "Pemilik hanya bisa mengubah kos miliknya"
on public.kos_listings
for update
to authenticated
using (auth.uid() = owner_id)
with check (auth.uid() = owner_id);

-- 4. Hanya pemilik yang bersangkutan boleh menghapus kos miliknya sendiri
drop policy if exists "Pemilik hanya bisa menghapus kos miliknya" on public.kos_listings;
create policy "Pemilik hanya bisa menghapus kos miliknya"
on public.kos_listings
for delete
to authenticated
using (auth.uid() = owner_id);

-- 5. Hak akses level tabel untuk role anon dan authenticated (RLS tetap membatasi baris)
grant usage on schema public to anon, authenticated;
grant select on table public.kos_listings to anon, authenticated;
grant insert, update, delete on table public.kos_listings to authenticated;
