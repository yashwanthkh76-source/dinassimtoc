create table if not exists public.products (
  id bigint primary key,
  name text not null,
  cat text not null,
  emoji text not null default '🛒',
  price numeric(10, 2) not null check (price >= 0)
);

alter table public.products enable row level security;

grant usage on schema public to anon, authenticated;
grant select on public.products to anon, authenticated;
grant insert, update, delete on public.products to authenticated;

drop policy if exists "Anyone can read products" on public.products;
create policy "Anyone can read products"
  on public.products for select
  to anon, authenticated
  using (true);

drop policy if exists "Configured admin can insert products" on public.products;
create policy "Configured admin can insert products"
  on public.products for insert
  to authenticated
  with check (
    lower((select auth.jwt() ->> 'email')) = lower('REPLACE_WITH_ADMIN_EMAIL')
  );

drop policy if exists "Configured admin can update products" on public.products;
create policy "Configured admin can update products"
  on public.products for update
  to authenticated
  using (
    lower((select auth.jwt() ->> 'email')) = lower('REPLACE_WITH_ADMIN_EMAIL')
  )
  with check (
    lower((select auth.jwt() ->> 'email')) = lower('REPLACE_WITH_ADMIN_EMAIL')
  );

drop policy if exists "Configured admin can delete products" on public.products;
create policy "Configured admin can delete products"
  on public.products for delete
  to authenticated
  using (
    lower((select auth.jwt() ->> 'email')) = lower('REPLACE_WITH_ADMIN_EMAIL')
  );
