create table if not exists public.log_belajar (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  materi text not null,
  sumber_belajar text not null,
  durasi_menit integer not null check (durasi_menit > 0),
  tanggal date not null default current_date,
  created_at timestamptz not null default now()
);

create index if not exists idx_log_belajar_user_id on public.log_belajar(user_id);

alter table public.log_belajar enable row level security;

revoke all on table public.log_belajar from anon, authenticated;

grant select (id, user_id, materi, sumber_belajar, durasi_menit, tanggal, created_at)
  on table public.log_belajar to authenticated;

grant insert (materi, sumber_belajar, durasi_menit, tanggal)
  on table public.log_belajar to authenticated;

grant update (materi, sumber_belajar, durasi_menit, tanggal)
  on table public.log_belajar to authenticated;

grant delete
  on table public.log_belajar to authenticated;

create policy "Users can view their own log_belajar"
  on public.log_belajar
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "Users can insert their own log_belajar"
  on public.log_belajar
  for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "Users can update their own log_belajar"
  on public.log_belajar
  for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "Users can delete their own log_belajar"
  on public.log_belajar
  for delete
  to authenticated
  using ((select auth.uid()) = user_id);