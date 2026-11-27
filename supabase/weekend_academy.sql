-- 토요일 오전·일요일 오후 학원 일정 (2026 스프레드시트 1~9반·선진실 탭, 43명)
-- Supabase SQL Editor에서 실행한다. 여러 번 실행해도 된다.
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
