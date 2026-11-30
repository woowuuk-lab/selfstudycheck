-- 스프레드시트 자료 가져오기 (2026 자습일지 시트)
-- schema.sql을 먼저 실행한 뒤 Supabase SQL Editor에 전부 붙여넣고 Run 한다.
-- ※ 처음 설정할 때 한 번만 실행한다. 앱을 쓰기 시작한 뒤 다시 실행하면 앱에서 고친 선진실 표시와 학원 일정이 시트 내용으로 되돌아간다.
-- 네 부분이 순서대로 실행된다: 1) 선진실 명단  2) 선진실 학생 학원 일정(통째로 바꿈)  3) 토요일 오전·일요일 오후 학원 일정(더하기만 함)
--   4) 통학생과 스카 일정 (반별 탭, 더하기만 함)
-- SQL Editor는 마지막 결과 표(4번, 앱 명단과 맞지 않은 통학·스카 학생)만 보여 준다.


-- ==================== 1) 선진실 명단 ====================

-- 선진실 명단 (2026 스프레드시트 "선진실" 탭, 송설 92기 46명)
-- 반·번호로 학생을 찾아 선진실로 표시하고, 명단에 없는 학생은 선진실 표시를 끈다.
-- 결과 표에는 확인이 필요한 줄만 나온다(앱에 없는 학생, 이름이 다른 학생). 아무것도 안 나오면 모두 맞은 것이다.

with sj(cls, no, name) as (values
  (1, 7, '김민준B'),
  (1, 13, '손범규'),
  (1, 16, '오성민'),
  (1, 21, '이상헌'),
  (1, 27, '조예준'),
  (1, 29, '하정헌'),
  (2, 1, '강덕호'),
  (2, 2, '권홍모'),
  (2, 7, '김지승'),
  (2, 17, '이민형'),
  (2, 21, '이준우B'),
  (3, 3, '구주환'),
  (3, 5, '김건희'),
  (3, 6, '김성범'),
  (3, 20, '우승재'),
  (3, 26, '조성원'),
  (4, 4, '김민준'),
  (4, 5, '김민헌'),
  (4, 14, '이규호'),
  (4, 20, '이태민'),
  (4, 23, '장준후'),
  (4, 27, '황태윤'),
  (5, 5, '권준표'),
  (5, 10, '김민형'),
  (5, 13, '김정민'),
  (5, 15, '김준서'),
  (5, 23, '신정헌'),
  (5, 24, '안희훈'),
  (5, 25, '윤빛나오'),
  (5, 26, '임규현'),
  (6, 5, '노경민'),
  (6, 6, '박성빈'),
  (6, 8, '배지환'),
  (6, 13, '유예준'),
  (6, 18, '이선우'),
  (6, 26, '하승우'),
  (7, 5, '김동우'),
  (7, 10, '김태영'),
  (7, 25, '장하람'),
  (7, 26, '정준우'),
  (8, 9, '김예성'),
  (8, 10, '김재윤'),
  (8, 15, '박경문'),
  (8, 16, '박시현'),
  (8, 26, '정운찬'),
  (8, 30, '최찬희')
),
upd as ( -- 아래 select가 읽지 않아도 PostgreSQL은 이 update를 실행한다
  update public.students st
     set sunjin = exists (select 1 from sj where sj.cls = st.cls and sj.no = st.no)
  returning st.id
)
select sj.cls as 반, sj.no as 번호, sj.name as 시트_이름, st.name as 앱_이름,
       case when st.id is null then '앱 명단에 없음' else '이름이 다름' end as 확인
  from sj left join public.students st on st.cls = sj.cls and st.no = sj.no
 where st.id is null or replace(st.name, ' ', '') <> sj.name
 order by sj.cls, sj.no;

-- ==================== 2) 선진실 학생 학원 일정 ====================

-- 선진실 학생 학원 일정 (2026 스프레드시트 "선진실" 탭, 46명)
-- 시트의 월~금 야간1·2교시, 토·일 야간1·2교시에서 "학원"인 칸만 앱의 학원 일정으로 옮긴다.
--   교시마다 시트에 두 칸이 있는데, 둘 중 하나라도 "학원"이면 그 교시를 학원으로 본다.
--   송학연·과학과제연구·스카·외박 같은 다른 표시, 금 9교시, 토 오전, 일 오후는 옮기지 않는다.
-- 이 학생들의 앱 학원 일정은 시트 내용으로 통째로 바뀐다. 시트에 학원이 없는 학생은 학원 일정이 지워진다.
-- 결과 표에는 일정이 바뀐 학생만 나온다(이전 → 이후). 시트 학생 중 앱 명단(반·번호)에 없는 학생도 함께 나온다.

with aca(cls, no, name, academy) as (values
  (1, 7, '김민준', null::jsonb),
  (1, 13, '손범규', '{"slots":{"4":["p1","p2"]}}'::jsonb),
  (1, 16, '오성민', null::jsonb),
  (1, 21, '이상헌', null::jsonb),
  (1, 27, '조예준', null::jsonb),
  (1, 29, '하정헌', null::jsonb),
  (2, 1, '강덕호', null::jsonb),
  (2, 2, '권홍모', null::jsonb),
  (2, 7, '김지승', '{"slots":{"3":["p1","p2"]}}'::jsonb),
  (2, 17, '이민형', '{"slots":{"2":["p1","p2"]}}'::jsonb),
  (2, 21, '이준우B', '{"slots":{"1":["p1","p2"],"2":["p1","p2"],"3":["p1","p2"]}}'::jsonb),
  (3, 3, '구주환', '{"slots":{"3":["p1"],"4":["p1","p2"]}}'::jsonb),
  (3, 5, '김건희', '{"slots":{"3":["p1","p2"]}}'::jsonb),
  (3, 6, '김성범', '{"slots":{"1":["p1"],"2":["p1"],"5":["p1"]}}'::jsonb),
  (3, 20, '김현우', null::jsonb),
  (3, 26, '조성원', '{"slots":{"2":["p2"],"3":["p1"]}}'::jsonb),
  (4, 4, '김민준', '{"slots":{"2":["p2"],"3":["p1"]}}'::jsonb),
  (4, 5, '김민헌', null::jsonb),
  (4, 14, '이규호', null::jsonb),
  (4, 20, '이태민', '{"slots":{"2":["p1","p2"]}}'::jsonb),
  (4, 23, '장준후', null::jsonb),
  (4, 27, '황태윤', null::jsonb),
  (5, 5, '권준표', '{"slots":{"1":["p1","p2"],"2":["p1","p2"],"3":["p1","p2"],"4":["p1"]}}'::jsonb),
  (5, 10, '김민형', '{"slots":{"1":["p1","p2"],"2":["p1","p2"],"3":["p1","p2"]}}'::jsonb),
  (5, 13, '김정민', '{"slots":{"1":["p1","p2"],"2":["p1","p2"],"3":["p1","p2"],"4":["p1","p2"],"5":["p1","p2"]}}'::jsonb),
  (5, 15, '김준서', '{"slots":{"1":["p2"],"2":["p1"],"3":["p1","p2"],"4":["p1"]}}'::jsonb),
  (5, 23, '신정헌', '{"slots":{"1":["p2"],"2":["p1","p2"],"3":["p1","p2"],"4":["p1","p2"]}}'::jsonb),
  (5, 24, '안희훈', '{"slots":{"1":["p1","p2"],"2":["p1","p2"],"3":["p1","p2"]}}'::jsonb),
  (5, 25, '윤빛나오', '{"slots":{"1":["p1","p2"],"2":["p1","p2"],"4":["p1","p2"]}}'::jsonb),
  (5, 26, '임규현', null::jsonb),
  (6, 5, '노경민', '{"slots":{"3":["p1","p2"]}}'::jsonb),
  (6, 6, '박성빈', null::jsonb),
  (6, 8, '배지환', null::jsonb),
  (6, 13, '유예준', '{"slots":{"1":["p1","p2"],"2":["p2"],"3":["p1","p2"]}}'::jsonb),
  (6, 18, '이선우', null::jsonb),
  (6, 26, '하승우', '{"slots":{"2":["p1","p2"],"3":["p1","p2"]}}'::jsonb),
  (7, 5, '김동우', '{"slots":{"2":["p1","p2"]}}'::jsonb),
  (7, 10, '김태영', '{"slots":{"3":["p1"],"6":["p1","p2"],"0":["p1","p2"]}}'::jsonb),
  (7, 25, '장하람', null::jsonb),
  (7, 26, '정준우', '{"slots":{"1":["p1","p2"],"2":["p2"],"3":["p1"]}}'::jsonb),
  (8, 9, '김예성', null::jsonb),
  (8, 10, '김재윤', '{"slots":{"2":["p1"],"4":["p1"]}}'::jsonb),
  (8, 15, '박경문', null::jsonb),
  (8, 16, '박시현', null::jsonb),
  (8, 26, '정운찬', null::jsonb),
  (8, 30, '최찬희', null::jsonb)
),
upd as ( -- 아래 select가 읽지 않아도 PostgreSQL은 이 update를 실행한다
  update public.students st
     set academy = aca.academy
    from aca
   where st.cls = aca.cls and st.no = aca.no
  returning st.id
)
select aca.cls as 반, aca.no as 번호, aca.name as 시트_이름, st.name as 앱_이름,
       case when st.id is null then '앱 명단에 없음' else '바뀜' end as 확인,
       st.academy as 이전_일정, aca.academy as 이후_일정
  from aca left join public.students st on st.cls = aca.cls and st.no = aca.no
 where st.id is null or st.academy is distinct from aca.academy
 order by aca.cls, aca.no;

-- ==================== 3) 토요일 오전·일요일 오후 학원 일정 ====================

-- 토요일 오전·일요일 오후 학원 일정 (2026 스프레드시트 1~9반·선진실 탭, 43명)
-- 시트의 토요일 오전1·2교시, 일요일 오후1·2교시 칸에서 "학원"인 칸만 앱 학원 일정에 **더한다**.
--   교시마다 시트에 두 칸이 있는데, 둘 중 하나라도 "학원"이면 그 교시를 학원으로 본다. 통학·외박·송학연 등은 옮기지 않는다.
--   이미 있는 학원 일정(평일·야간)은 그대로 두고 주말 낮 교시만 더한다. 예전 형식 {days, periods}도 새 형식으로 바꿔 보존한다.
-- 교시 키: 토요일(요일 "6") a1=오전1, a2=오전2 / 일요일(요일 "0") n1=오후1, n2=오후2
-- 결과 표에는 더해진 학생과 일정이 나온다. 이름이 다르거나 앱 명단(반·번호)에 없는 학생은 확인 칸에 표시된다.

with src(cls, no, name, add_slots) as (values
  (1, 8, '김영환', '{"0":["n1","n2"]}'::jsonb),
  (1, 22, '이우진', '{"0":["n2"]}'::jsonb),
  (1, 23, '이정원', '{"0":["n2"]}'::jsonb),
  (2, 23, '장성호', '{"6":["a2"],"0":["n1","n2"]}'::jsonb),
  (2, 24, '장홍기', '{"6":["a1","a2"],"0":["n1","n2"]}'::jsonb),
  (3, 7, '김성준', '{"6":["a1"]}'::jsonb),
  (3, 16, '손승민', '{"6":["a1"]}'::jsonb),
  (3, 18, '안상혁', '{"6":["a1"]}'::jsonb),
  (3, 19, '안수찬', '{"6":["a1"]}'::jsonb),
  (3, 21, '이동욱', '{"6":["a1"]}'::jsonb),
  (3, 24, '이창현', '{"6":["a1"]}'::jsonb),
  (4, 6, '김정훈', '{"6":["a1"]}'::jsonb),
  (4, 7, '김준수', '{"6":["a1"],"0":["n1","n2"]}'::jsonb),
  (4, 12, '송재훈', '{"0":["n1","n2"]}'::jsonb),
  (4, 15, '이도현', '{"0":["n1","n2"]}'::jsonb),
  (4, 17, '이재용', '{"0":["n1","n2"]}'::jsonb),
  (5, 8, '김민결', '{"6":["a1"]}'::jsonb),
  (5, 13, '김정민', '{"6":["a1"]}'::jsonb),
  (5, 14, '김준', '{"6":["a1"]}'::jsonb),
  (5, 28, '정주형', '{"6":["a1"]}'::jsonb),
  (5, 32, '하도윤', '{"6":["a1"]}'::jsonb),
  (6, 15, '이건우', '{"6":["a1","a2"],"0":["n1"]}'::jsonb),
  (6, 16, '이도언', '{"6":["a1"]}'::jsonb),
  (6, 17, '이도영', '{"6":["a1","a2"],"0":["n1","n2"]}'::jsonb),
  (6, 19, '이승민', '{"6":["a1"]}'::jsonb),
  (6, 23, '이지훈', '{"6":["a1"]}'::jsonb),
  (6, 25, '최세현', '{"6":["a1"]}'::jsonb),
  (7, 3, '김규민', '{"6":["a2"],"0":["n1","n2"]}'::jsonb),
  (7, 4, '김대현', '{"6":["a1"]}'::jsonb),
  (7, 6, '김동휘', '{"6":["a1"]}'::jsonb),
  (7, 7, '김민호', '{"6":["a1"],"0":["n1"]}'::jsonb),
  (7, 8, '김수영', '{"6":["a1"]}'::jsonb),
  (7, 10, '김태영', '{"6":["a1","a2"],"0":["n1","n2"]}'::jsonb),
  (7, 13, '손교원', '{"0":["n1","n2"]}'::jsonb),
  (7, 14, '송지후', '{"6":["a1"]}'::jsonb),
  (7, 16, '윤정현', '{"6":["a1"]}'::jsonb),
  (7, 19, '이석형', '{"6":["a1"]}'::jsonb),
  (7, 23, '이주용', '{"6":["a1","a2"],"0":["n1","n2"]}'::jsonb),
  (7, 27, '주현우', '{"6":["a2"]}'::jsonb),
  (8, 2, '곽민재', '{"6":["a1"],"0":["n1"]}'::jsonb),
  (8, 12, '김지후', '{"6":["a1","a2"],"0":["n1","n2"]}'::jsonb),
  (8, 13, '김지훈', '{"6":["a1"]}'::jsonb),
  (8, 18, '윤준서', '{"6":["a1"]}'::jsonb)
),
base as (
  select s.id, s.cls, s.no, s.name, src.name as sheet_name, src.add_slots,
    case
      when s.academy ? 'slots' then coalesce(s.academy->'slots', '{}'::jsonb)
      when jsonb_typeof(s.academy->'days') = 'array' and jsonb_array_length(coalesce(s.academy->'periods', '[]'::jsonb)) > 0
        then (select coalesce(jsonb_object_agg(d, s.academy->'periods'), '{}'::jsonb) from jsonb_array_elements_text(s.academy->'days') d)
      else '{}'::jsonb
    end as slots
  from public.students s join src on s.cls = src.cls and s.no = src.no
),
merged as (
  select b.id, b.slots || (
    select jsonb_object_agg(e.d, (
      select jsonb_agg(k order by array_position(array['a1','a2','n1','n2','p1','p2'], k))
      from (select distinct jsonb_array_elements_text(coalesce(b.slots->e.d, '[]'::jsonb) || e.v) k) t))
    from jsonb_each(b.add_slots) e(d, v)) as slots
  from base b
),
upd as (
  update public.students s set academy = jsonb_build_object('slots', m.slots)
  from merged m where s.id = m.id
  returning s.id, s.academy
)
select src.cls as 반, src.no as 번호, src.name as 시트_이름, b.name as 앱_이름, src.add_slots as 더한_주말_일정, u.academy as 바뀐_학원_일정,
  case when b.id is null then '앱 명단에 없음' when b.name <> src.name then '이름 다름 - 확인' else '' end as 확인
from src
left join base b on b.cls = src.cls and b.no = src.no
left join upd u on u.id = b.id
order by (b.id is null or b.name <> src.name) desc, src.cls, src.no;

-- ==================== 4) 통학생·스카 일정 ====================
-- 2학년 자습일지 시트의 반별 탭. 시트에 있는 학생만 통학으로 켜고, 시트의 스카 칸만 학원 일정에 스카로 넣는다(다른 학생·칸은 그대로).
-- 2번(학원 일정 통째로 바꿈) 뒤에 실행되어야 스카가 지워지지 않는다. 학생은 반·번호·이름이 모두 맞을 때만 바뀐다.

-- ---------- 4-1) 통학생 ----------
-- 통학을 켜면 선진실은 끈다 (앱에서도 둘을 함께 켤 수 없다)
-- ※ 5반 정승민·홍민우는 시트에서 월요일 첫 칸에만 "통학"이 적혀 있다. 통학생이 아니면 앱 7번 화면에서 통학을 끄면 된다.
with t(cls, no, name) as (values
  (2, 5, '김민준A'),
  (5, 27, '정승민'),
  (5, 34, '홍민우'),
  (7, 15, '신현탁'),
  (7, 21, '이승원'),
  (8, 5, '권예준'),
  (8, 8, '김언규'),
  (8, 19, '이민제'),
  (8, 22, '이준영'),
  (8, 27, '조민현')
)
update public.students s set tonghak = true, sunjin = false
from t where s.cls = t.cls and s.no = t.no and s.name = t.name;

-- ---------- 4-2) 스카 일정 ----------
-- 학원 일정 academy = {slots:{요일:[교시]}, kinds:{요일:{교시:"스카"}}} 에 칸을 더하고 종류를 스카로 적는다. 요일 0=일 … 6=토
create temp table if not exists _ska(cls int, no int, name text, d text, p text);
truncate _ska;
insert into _ska values
  (3, 27, '조예찬', '1', 'p1'),  -- 월 야자1
  (3, 27, '조예찬', '1', 'p2'),  -- 월 야자2
  (3, 27, '조예찬', '3', 'p1'),  -- 수 야자1
  (3, 27, '조예찬', '3', 'p2'),  -- 수 야자2
  (7, 1, '고태영', '0', 'n1'),  -- 일 오후1
  (7, 1, '고태영', '0', 'n2'),  -- 일 오후2
  (7, 1, '고태영', '0', 'p1'),  -- 일 야자1
  (7, 1, '고태영', '0', 'p2'),  -- 일 야자2
  (7, 1, '고태영', '5', 'p1'),  -- 금 야자1
  (7, 1, '고태영', '5', 'p2'),  -- 금 야자2
  (7, 1, '고태영', '6', 'a1'),  -- 토 오전1
  (7, 1, '고태영', '6', 'a2'),  -- 토 오전2
  (7, 1, '고태영', '6', 'p1'),  -- 토 야자1
  (7, 1, '고태영', '6', 'p2'),  -- 토 야자2
  (7, 2, '김강우', '0', 'n1'),  -- 일 오후1
  (7, 2, '김강우', '0', 'n2'),  -- 일 오후2
  (7, 2, '김강우', '0', 'p1'),  -- 일 야자1
  (7, 2, '김강우', '0', 'p2'),  -- 일 야자2
  (7, 2, '김강우', '6', 'a2'),  -- 토 오전2
  (7, 2, '김강우', '6', 'p1'),  -- 토 야자1
  (7, 2, '김강우', '6', 'p2'),  -- 토 야자2
  (7, 5, '김동우', '3', 'p1'),  -- 수 야자1
  (7, 5, '김동우', '3', 'p2'),  -- 수 야자2
  (7, 5, '김동우', '6', 'p1'),  -- 토 야자1
  (7, 5, '김동우', '6', 'p2'),  -- 토 야자2
  (7, 16, '윤정현', '0', 'n1'),  -- 일 오후1
  (7, 16, '윤정현', '0', 'n2'),  -- 일 오후2
  (7, 16, '윤정현', '0', 'p1'),  -- 일 야자1
  (7, 16, '윤정현', '0', 'p2'),  -- 일 야자2
  (7, 16, '윤정현', '2', 'p1'),  -- 화 야자1
  (7, 16, '윤정현', '2', 'p2'),  -- 화 야자2
  (7, 16, '윤정현', '6', 'a1'),  -- 토 오전1
  (7, 16, '윤정현', '6', 'a2'),  -- 토 오전2
  (7, 16, '윤정현', '6', 'p1'),  -- 토 야자1
  (7, 16, '윤정현', '6', 'p2'),  -- 토 야자2
  (7, 24, '이태인', '1', 'p1'),  -- 월 야자1
  (7, 24, '이태인', '1', 'p2'),  -- 월 야자2
  (7, 24, '이태인', '3', 'p1'),  -- 수 야자1
  (7, 24, '이태인', '3', 'p2'),  -- 수 야자2
  (7, 27, '주현우', '5', 'p1'),  -- 금 야자1
  (7, 27, '주현우', '5', 'p2');  -- 금 야자2

do $$
declare r record; a jsonb; ps jsonb;
begin
  for r in select * from _ska loop
    select academy into a from public.students where cls = r.cls and no = r.no and name = r.name;
    if not found then continue; end if;
    a := coalesce(a, '{}'::jsonb);
    if a ? 'days' and not a ? 'slots' then a := '{}'::jsonb; end if; -- 아주 예전 형식은 쓰지 않는다
    if not a ? 'slots' then a := a || '{"slots":{}}'::jsonb; end if;
    if not a ? 'kinds' then a := a || '{"kinds":{}}'::jsonb; end if;
    ps := coalesce(a->'slots'->r.d, '[]'::jsonb);
    if not ps ? r.p then ps := ps || to_jsonb(r.p); end if;
    a := jsonb_set(a, array['slots', r.d], ps, true);
    a := jsonb_set(a, array['kinds', r.d], coalesce(a->'kinds'->r.d, '{}'::jsonb), true);
    a := jsonb_set(a, array['kinds', r.d, r.p], '"스카"'::jsonb, true);
    update public.students set academy = a where cls = r.cls and no = r.no and name = r.name;
  end loop;
end $$;

-- ---------- 4번 확인: 앱 명단과 맞지 않은 줄 (아무것도 안 나오면 모두 들어간 것) ----------
with want(kind, cls, no, name) as (values
  ('통학', 2, 5, '김민준A'),
  ('통학', 5, 27, '정승민'),
  ('통학', 5, 34, '홍민우'),
  ('통학', 7, 15, '신현탁'),
  ('통학', 7, 21, '이승원'),
  ('통학', 8, 5, '권예준'),
  ('통학', 8, 8, '김언규'),
  ('통학', 8, 19, '이민제'),
  ('통학', 8, 22, '이준영'),
  ('통학', 8, 27, '조민현'),
  ('스카', 3, 27, '조예찬'),
  ('스카', 7, 1, '고태영'),
  ('스카', 7, 2, '김강우'),
  ('스카', 7, 5, '김동우'),
  ('스카', 7, 16, '윤정현'),
  ('스카', 7, 24, '이태인'),
  ('스카', 7, 27, '주현우')
)
select w.kind as 구분, w.cls as 반, w.no as 번호, w.name as 시트_이름, s.name as 앱_이름,
  case when s.id is null then '앱에 이 반·번호 학생이 없음' else '이름이 다름 (넣지 않음)' end as 확인
from want w left join public.students s on s.cls = w.cls and s.no = w.no
where s.id is null or s.name <> w.name
order by w.cls, w.no;
