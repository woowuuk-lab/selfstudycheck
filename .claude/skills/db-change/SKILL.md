---
name: db-change
description: Supabase 표·열·정책·함수를 추가하거나 바꿀 때 따르는 절차. supabase/schema.sql을 고치거나, 새 데이터를 저장해야 하는 기능을 만들 때 쓴다.
---

# DB 구조 바꾸기

DB 구조는 `supabase/schema.sql` 한 파일에 모두 있다. 사용자가 Supabase SQL Editor에서 이 파일을 통째로 다시 실행해 반영한다. 그래서 **몇 번을 다시 실행해도 같은 결과**가 나와야 한다.

## 1. schema.sql 고치기

여러 번 실행해도 되게 쓴다.

- 표: `create table if not exists public.이름 (...)`
- 열 추가: `alter table public.이름 add column if not exists 열 타입 ...`
- 함수: `create or replace function ...`
- 정책: 만들기 전에 항상 `drop policy if exists 이름 on public.표;`
- 색인·트리거: `if not exists` 또는 `drop ... if exists` 다음에 만들기
- 기존 데이터를 지우는 `drop table`·`drop column`·`truncate`는 쓰지 않는다. 꼭 필요하면 먼저 사용자에게 묻는다.

## 2. 새 표라면 보안 설정을 빠뜨리지 않기

기존 `memos`·`checks` 표와 같은 순서로 쓴다.

```sql
alter table public.새표 enable row level security;
revoke all on public.새표 from anon;
drop policy if exists 새표_all on public.새표;
create policy 새표_all on public.새표 for all to authenticated
  using (public.is_member()) with check (public.is_member());
```

- 회원만 읽고 쓰면 `is_member()`, 관리자만 쓰면 쓰기 정책을 `is_admin()`으로 나눈다(`notice` 참고).
- 사람 구분은 `auth.jwt() ->> 'sub'`(Clerk 사용자 id)로 한다. `auth.uid()`는 쓰지 않는다.
- 화면의 권한 표시는 안내일 뿐이고 **RLS가 실제로 막는다**. 정책 없이 화면에서만 숨기면 안 된다.

## 3. 실시간 반영

화면에서 다른 선생님의 변경이 바로 보여야 하는 표면, 파일 끝의 `실시간 반영` 블록의 `array[...]`에 표 이름을 더한다. `index.html`의 `startRealtime()`에서 그 표가 바뀌면 다시 읽도록 처리도 더한다.

## 4. 앱 코드와 문서 맞추기

- `index.html`: 읽기(`load...`), 쓰기(`API` 객체 또는 `saveMarks`), 모든 쓰기는 `guarded()`를 거친다.
- 화면 필드 이름과 DB 열 이름이 다르면(예: `from`/`from_date`) 변환하는 곳을 한곳에 둔다.
- `CLAUDE.md`의 **데이터 구조 (Supabase)** 표와 RLS 요약을 고친다.
- 스프레드시트 가져오기와 관련되면 `supabase/import_sheet.sql`도 확인한다. 이 파일은 처음 한 번만 실행하는 파일이라는 점을 지킨다.

## 5. 끝나면 사용자에게 안내

- `/syntax-check`로 index.html 문법을 검사한다.
- 마지막 답변에 다음을 꼭 적는다: "Supabase SQL Editor에서 `supabase/schema.sql`을 통째로 다시 실행해야 반영됩니다." DB에 직접 실행할 수단이 없으므로 실행했다고 말하지 않는다.
- 다시 실행해도 안전한지(지워지는 데이터가 없는지) 한 줄로 알려 준다.
