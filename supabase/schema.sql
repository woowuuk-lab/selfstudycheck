-- 2026 자습일지 (1~3학년) — Supabase 데이터베이스 설정
-- Supabase 대시보드 → SQL Editor에 전체를 붙여넣고 Run 하세요. 여러 번 실행해도 됩니다.
-- 로그인은 Clerk가 맡고, Supabase는 Clerk 세션 토큰의 sub(사용자 id)로 사람을 구분합니다.

-- ---------- 표 ----------
create table if not exists public.members (
  user_id     text primary key,
  name        text not null default '',
  email       text not null default '',
  role        text not null check (role in ('teacher', 'admin')),
  approved_at timestamptz not null default now(),
  approved_by text
);

create table if not exists public.requests (
  user_id      text primary key default (auth.jwt() ->> 'sub'),
  name         text not null default '',
  email        text not null default '',
  requested_at timestamptz not null default now()
);

create table if not exists public.students (
  id         uuid primary key default gen_random_uuid(),
  cls        int  not null check (cls between 1 and 9),
  no         int  not null check (no > 0),
  name       text not null,
  academy    jsonb,                       -- {"slots": {"요일(0=일~6=토)": ["p1","p2"]}} 요일마다 학원 가는 교시
  created_at timestamptz not null default now()
);

create table if not exists public.leaves (
  id         uuid primary key default gen_random_uuid(),
  sid        uuid not null references public.students(id) on delete cascade,
  from_date  date not null,
  to_date    date not null,
  memo       text not null default '',
  created_by text default (auth.jwt() ->> 'sub'),
  check (to_date >= from_date)
);

create table if not exists public.records (
  date       date not null,
  cls        int  not null check (cls between 1 and 9),
  marks      jsonb not null default '{}'::jsonb, -- {"학생id": {"p1": "출석", "p2": "결석"}}
  updated_at timestamptz not null default now(),
  updated_by text default (auth.jwt() ->> 'sub'),
  primary key (date, cls)
);

-- 선진실 학생 표시 (이미 만든 표에도 열을 더한다)
alter table public.students add column if not exists sunjin boolean not null default false;
-- 선진실 자리 (배치도에서 끌어 옮긴 자리, 예: 'B3'. 'none'이면 자리 없음. 비어 있으면 엑셀 배치도의 반·번호 자리)
alter table public.students add column if not exists seat text;
-- 통학 학생 표시 (켜면 모든 칸이 자동으로 통학. 선진실과 함께 켜지 않는다)
alter table public.students add column if not exists tonghak boolean not null default false;

-- 반 범위를 1~9반으로 (이미 만든 표도 고친다)
alter table public.students drop constraint if exists students_cls_check;
alter table public.students add  constraint students_cls_check check (cls between 1 and 9);
alter table public.records  drop constraint if exists records_cls_check;
alter table public.records  add  constraint records_cls_check  check (cls between 1 and 9);

-- ---------- 학년 (1~3학년이 같은 앱을 쓴다. 학년을 넣기 전의 자료는 모두 2학년) ----------
alter table public.students add column if not exists grade int not null default 2;
alter table public.students drop constraint if exists students_grade_check;
alter table public.students add  constraint students_grade_check check (grade between 1 and 3);
alter table public.records  add column if not exists grade int not null default 2;
alter table public.records  drop constraint if exists records_grade_check;
alter table public.records  add  constraint records_grade_check  check (grade between 1 and 3);
-- 출결 줄은 (날짜, 학년, 반)마다 하나. 예전 기본 키 (날짜, 반)이면 한 번만 바꾼다.
do $$
begin
  if not exists (
    select 1 from pg_constraint c join pg_attribute a on a.attrelid = c.conrelid and a.attnum = any (c.conkey)
    where c.conrelid = 'public.records'::regclass and c.contype = 'p' and a.attname = 'grade'
  ) then
    alter table public.records drop constraint if exists records_pkey;
    alter table public.records add constraint records_pkey primary key (date, grade, cls);
  end if;
end $$;

-- ---------- 권한 확인 함수 ----------
create or replace function public.is_member() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from members where user_id = auth.jwt() ->> 'sub');
$$;

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from members where user_id = auth.jwt() ->> 'sub' and role = 'admin');
$$;

create or replace function public.has_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from members where role = 'admin');
$$;

-- 관리자가 한 명도 없을 때만, 부른 사람을 첫 관리자로 등록
create or replace function public.claim_first_admin(p_name text, p_email text) returns boolean
language plpgsql security definer set search_path = public as $$
declare me text := auth.jwt() ->> 'sub';
begin
  if me is null then return false; end if;
  lock table members in exclusive mode;
  if exists (select 1 from members where role = 'admin') then return false; end if;
  insert into members (user_id, name, email, role, approved_by)
  values (me, coalesce(p_name, ''), coalesce(p_email, ''), 'admin', me)
  on conflict (user_id) do update set role = 'admin';
  delete from requests where user_id = me;
  return true;
end $$;

-- 선생님이 맡은 반 (결석자 확인을 열면 이 반이 먼저 나온다). 비어 있으면 전체.
alter table public.members add column if not exists cls int;
alter table public.members drop constraint if exists members_cls_check;
alter table public.members add  constraint members_cls_check check (cls between 1 and 9);

-- 맡은 반의 학년 (반과 함께 정한다. 반이 비면 학년도 비운다). 학년을 넣기 전에 정한 반은 모두 2학년 반이다.
alter table public.members add column if not exists grade int;
alter table public.members drop constraint if exists members_grade_check;
alter table public.members add  constraint members_grade_check check (grade between 1 and 3);
update public.members set grade = 2 where cls is not null and grade is null;

-- 선생님이 자기 반을 스스로 정한다 (members는 관리자만 쓸 수 있으므로 이 함수로만 자기 줄의 학년·반을 바꾼다)
create or replace function public.set_my_class(p_grade int, p_cls int) returns boolean
language plpgsql security definer set search_path = public as $$
begin
  if p_cls is null or p_grade is null then
    update members set grade = null, cls = null where user_id = auth.jwt() ->> 'sub';
    return found;
  end if;
  if p_grade not between 1 and 3 or p_cls not between 1 and 9 then return false; end if;
  update members set grade = p_grade, cls = p_cls where user_id = auth.jwt() ->> 'sub';
  return found;
end $$;
revoke all on function public.set_my_class(int, int) from public, anon;
grant execute on function public.set_my_class(int, int) to authenticated;

-- 학년을 모르는 예전 화면용: 반만 받으면 2학년 반으로 정한다
create or replace function public.set_my_class(p_cls int) returns boolean
language sql security definer set search_path = public as $$
  select public.set_my_class(case when p_cls is null then null else 2 end, p_cls);
$$;
revoke all on function public.set_my_class(int) from public, anon;
grant execute on function public.set_my_class(int) to authenticated;

revoke all on function public.claim_first_admin(text, text) from public, anon;
grant execute on function public.claim_first_admin(text, text) to authenticated;
grant execute on function public.has_admin() to authenticated;

-- ---------- 관리자는 한 명만 ----------
-- 관리자 줄은 두 개 이상 생길 수 없다.
create unique index if not exists members_one_admin on public.members (role) where role = 'admin';

-- 관리자를 선생님으로 내리거나 지울 수 없다. (관리자가 없어지면 아무나 첫 관리자가 될 수 있기 때문)
-- 관리자를 바꿔야 하면 Supabase Table Editor에서 직접 고친다(그곳은 이 트리거를 거치지 않는 postgres 권한).
create or replace function public.keep_admin() returns trigger
language plpgsql as $$
begin
  if current_user in ('authenticated', 'anon') and old.role = 'admin'
     and (tg_op = 'DELETE' or new.role <> 'admin' or new.user_id <> old.user_id) then
    raise exception '관리자는 바꾸거나 지울 수 없습니다';
  end if;
  return case when tg_op = 'DELETE' then old else new end;
end $$;

drop trigger if exists members_keep_admin on public.members;
create trigger members_keep_admin before update or delete on public.members
  for each row execute function public.keep_admin();

-- ---------- 행 단위 보안(RLS) ----------
alter table public.members  enable row level security;
alter table public.requests enable row level security;
alter table public.students enable row level security;
alter table public.leaves   enable row level security;
alter table public.records  enable row level security;

grant select, insert, update, delete on public.members, public.requests, public.students, public.leaves, public.records to authenticated;
revoke all on public.members, public.requests, public.students, public.leaves, public.records from anon;

drop policy if exists members_read  on public.members;
drop policy if exists members_write on public.members;
create policy members_read  on public.members for select to authenticated using (user_id = auth.jwt() ->> 'sub' or public.is_member());
create policy members_write on public.members for all    to authenticated using (public.is_admin()) with check (public.is_admin());

drop policy if exists requests_read   on public.requests;
drop policy if exists requests_insert on public.requests;
drop policy if exists requests_delete on public.requests;
create policy requests_read   on public.requests for select to authenticated using (user_id = auth.jwt() ->> 'sub' or public.is_admin());
create policy requests_insert on public.requests for insert to authenticated with check (user_id = auth.jwt() ->> 'sub' and not public.is_member());
create policy requests_delete on public.requests for delete to authenticated using (user_id = auth.jwt() ->> 'sub' or public.is_admin());

drop policy if exists students_all on public.students;
drop policy if exists leaves_all   on public.leaves;
drop policy if exists records_all  on public.records;
create policy students_all on public.students for all to authenticated using (public.is_member()) with check (public.is_member());
create policy leaves_all   on public.leaves   for all to authenticated using (public.is_member()) with check (public.is_member());
create policy records_all  on public.records  for all to authenticated using (public.is_member()) with check (public.is_member());

-- ---------- 공지사항 (한 줄만 둔다: id = 1) ----------
create table if not exists public.notice (
  id         int primary key default 1 check (id = 1),
  body       text not null default '',
  updated_at timestamptz not null default now(),
  updated_by text
);
alter table public.notice enable row level security;
grant select, insert, update, delete on public.notice to authenticated;
revoke all on public.notice from anon;
drop policy if exists notice_read  on public.notice;
drop policy if exists notice_write on public.notice;
create policy notice_read  on public.notice for select to authenticated using (public.is_member());
create policy notice_write on public.notice for all    to authenticated using (public.is_admin()) with check (public.is_admin());

-- ---------- 날짜별 메모 (자습현황 체크에서 쓰고 결석자 확인에서 본다) ----------
create table if not exists public.memos (
  id         uuid primary key default gen_random_uuid(),
  date       date not null,
  cls        int  check (cls between 1 and 9), -- 쓸 때 보던 반. 선진실 화면이면 비워 둔다
  body       text not null check (length(btrim(body)) > 0),
  created_by text,
  created_at timestamptz not null default now()
);
create index if not exists memos_date on public.memos (date);
alter table public.memos add column if not exists grade int not null default 2; -- 쓸 때 보던 학년
alter table public.memos drop constraint if exists memos_grade_check;
alter table public.memos add  constraint memos_grade_check check (grade between 1 and 3);
alter table public.memos enable row level security;
grant select, insert, update, delete on public.memos to authenticated;
revoke all on public.memos from anon;
drop policy if exists memos_all on public.memos;
create policy memos_all on public.memos for all to authenticated using (public.is_member()) with check (public.is_member());

-- ---------- 결석자 확인의 "확인" 표시 (결석·일정 외 학원 학생을 선생님이 확인했는지) ----------
create table if not exists public.checks (
  date       date not null,
  sid        uuid not null references public.students(id) on delete cascade,
  kind       text not null check (kind in ('결석', '학원추가')), -- 학원추가 = 일정 외 학원
  checked_by text,
  checked_at timestamptz not null default now(),
  primary key (date, sid, kind)
);
alter table public.checks enable row level security;
grant select, insert, update, delete on public.checks to authenticated;
revoke all on public.checks from anon;
drop policy if exists checks_all on public.checks;
create policy checks_all on public.checks for all to authenticated using (public.is_member()) with check (public.is_member());

-- ---------- 실시간 반영 ----------
do $$
declare t text;
begin
  foreach t in array array['members', 'requests', 'students', 'leaves', 'records', 'notice', 'memos', 'checks'] loop
    if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = t) then
      execute format('alter publication supabase_realtime add table public.%I', t);
    end if;
  end loop;
end $$;
