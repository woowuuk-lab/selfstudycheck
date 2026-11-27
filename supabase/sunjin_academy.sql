-- 선진실 학생 학원 일정 (2026 스프레드시트 "선진실" 탭, 46명)
-- Supabase SQL Editor에서 실행한다. 여러 번 실행해도 된다.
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
