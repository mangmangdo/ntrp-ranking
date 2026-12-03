-- NTRP 랭킹전: Supabase 저장소 설정
-- Supabase 대시보드 > SQL Editor > New query 에 이 파일 전체를 붙여넣고 Run 을 누르세요.
-- 여러 번 실행해도 안전해요.

-- 1) 운영자 목록
create table if not exists public.admins (user_id uuid primary key references auth.users(id) on delete cascade);
alter table public.admins enable row level security;
drop policy if exists "admins read self" on public.admins;
create policy "admins read self" on public.admins for select to authenticated using (user_id = auth.uid());

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists(select 1 from public.admins where user_id = auth.uid())
$$;
grant execute on function public.is_admin() to anon, authenticated;

-- 2) 데이터 테이블 (앱은 각 행의 data 칸에 JSON으로 저장해요)
create table if not exists public.players (id text primary key, data jsonb not null default '{}', updated_at timestamptz not null default now());
create table if not exists public.matches (id text primary key, data jsonb not null default '{}', updated_at timestamptz not null default now());
create table if not exists public.clubs   (id text primary key, data jsonb not null default '{}', updated_at timestamptz not null default now());
create table if not exists public.events  (id text primary key, data jsonb not null default '{}', updated_at timestamptz not null default now());

alter table public.players enable row level security;
alter table public.matches enable row level security;
alter table public.clubs   enable row level security;
alter table public.events  enable row level security;

-- 3) 읽기: 누구나 (로그인 안 해도 랭킹을 볼 수 있어요)
drop policy if exists "read all" on public.players;  create policy "read all" on public.players for select using (true);
drop policy if exists "read all" on public.matches;  create policy "read all" on public.matches for select using (true);
drop policy if exists "read all" on public.clubs;    create policy "read all" on public.clubs   for select using (true);
drop policy if exists "read all" on public.events;   create policy "read all" on public.events  for select using (true);

-- 4) 선수: 본인 프로필만 만들고 고칠 수 있어요. 운영자는 계정 없는 선수를 등록하고 누구든 고칠 수 있어요.
drop policy if exists "players insert" on public.players;
create policy "players insert" on public.players for insert to authenticated
  with check (id = auth.uid()::text or public.is_admin());
drop policy if exists "players update" on public.players;
create policy "players update" on public.players for update to authenticated
  using (id = auth.uid()::text or public.is_admin());
drop policy if exists "players delete" on public.players;
create policy "players delete" on public.players for delete to authenticated using (public.is_admin());

-- 5) 경기: 본인이 뛴 경기만 '확인 대기'로 올릴 수 있어요.
--    교류전 주최자는 그 교류전 경기를 바로 확정으로 올릴 수 있고, 운영자는 무엇이든 가능해요.
drop policy if exists "matches insert" on public.matches;
create policy "matches insert" on public.matches for insert to authenticated with check (
  public.is_admin()
  or (data->>'by' = auth.uid()::text and data->>'status' = 'pending'
      and (data->'a' ? auth.uid()::text or data->'b' ? auth.uid()::text))
  or (data->>'by' = auth.uid()::text and exists (
        select 1 from public.events e where e.id = matches.data->>'eventId' and e.data->>'createdBy' = auth.uid()::text))
);
-- 확인·이의 제기: 그 경기에 나온 선수만 (또는 운영자)
drop policy if exists "matches update" on public.matches;
create policy "matches update" on public.matches for update to authenticated using (
  public.is_admin() or data->'a' ? auth.uid()::text or data->'b' ? auth.uid()::text
);
drop policy if exists "matches delete" on public.matches;
create policy "matches delete" on public.matches for delete to authenticated using (public.is_admin());

-- 6) 클럽·교류전: 로그인한 사람은 만들 수 있고, 만든 사람과 운영자만 고치거나 지울 수 있어요.
drop policy if exists "clubs insert" on public.clubs;
create policy "clubs insert" on public.clubs for insert to authenticated with check (data->>'createdBy' = auth.uid()::text);
drop policy if exists "clubs update" on public.clubs;
create policy "clubs update" on public.clubs for update to authenticated using (data->>'createdBy' = auth.uid()::text or public.is_admin());
drop policy if exists "clubs delete" on public.clubs;
create policy "clubs delete" on public.clubs for delete to authenticated using (data->>'createdBy' = auth.uid()::text or public.is_admin());

drop policy if exists "events insert" on public.events;
create policy "events insert" on public.events for insert to authenticated with check (data->>'createdBy' = auth.uid()::text);
drop policy if exists "events update" on public.events;
create policy "events update" on public.events for update to authenticated using (data->>'createdBy' = auth.uid()::text or public.is_admin());
drop policy if exists "events delete" on public.events;
create policy "events delete" on public.events for delete to authenticated using (data->>'createdBy' = auth.uid()::text or public.is_admin());

-- 7) 운영자 지정: 앱에서 한 번 로그인한 뒤, 아래 줄의 이메일을 내 이메일로 바꾸고 이 줄만 다시 실행하세요.
-- insert into public.admins (user_id) select id from auth.users where email = '내이메일@example.com' on conflict do nothing;
