begin;
create table public.trio_ledger_clients (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(btrim(name)) between 1 and 120),
  invoice_id text not null check (length(btrim(invoice_id)) between 1 and 60),
  total_paise bigint not null check (total_paise between 0 and 99999999999),
  domain_paise bigint not null default 0 check (domain_paise between 0 and total_paise),
  revision uuid not null default gen_random_uuid()
);
create unique index trio_client_invoice on public.trio_ledger_clients(lower(btrim(invoice_id)));
alter table public.trio_ledger_clients enable row level security;
revoke all on public.trio_ledger_clients from public, anon, authenticated;
grant select, insert, update on public.trio_ledger_clients to authenticated;
create policy trio_clients_workspace on public.trio_ledger_clients
  for all to authenticated
  using (exists (select 1 from public.trio_ledger_members where user_id=(select auth.uid())))
  with check (exists (select 1 from public.trio_ledger_members where user_id=(select auth.uid())));
alter table public.trio_ledger_entries
  add column client_id uuid references public.trio_ledger_clients(id),
  add column custom_category text check (length(btrim(custom_category)) between 1 and 48);
create index trio_client_transactions on public.trio_ledger_entries(client_id);
notify pgrst, 'reload schema';
commit;
