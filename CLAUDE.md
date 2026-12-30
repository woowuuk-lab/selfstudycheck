# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 프로젝트 개요

"2026 자습일지"는 1~3학년 1~9반의 야간자율학습(야자1·야자2) 출결을 기록하는 앱이다. 처음에는 2학년용이었고, 1·3학년도 같은 앱과 같은 DB를 쓴다. 요구사항은 `prd.md`, 서비스 설정 방법은 `SETUP.md`에 있다. 화면 문구는 모두 한국어다.

일반 웹사이트다. **Clerk**로 로그인하고, **Supabase**(Postgres)에 저장하고, **Vercel**에 정적 사이트로 올린다. 기본 브랜치는 `main`이다.

예전 claude.ai 아티팩트 버전(로그인과 저장 모두 claude.ai 기능을 씀)은 커밋 `80d4aa6`에 남아 있다. 배포 주소는 https://claude.ai/artifact/V5bD1mgEQBY1R2tzGtKcUK

## 파일

- `index.html` — 앱 전체 (CSS와 스크립트 포함, 빌드 없음)
- `config.js` — Clerk 공개 키, Supabase 주소·anon 키. 공개되어도 되는 값만 넣는다. service_role 키나 Clerk Secret 키는 절대 넣지 않는다.
- `api/parse-leaves.js` — Vercel 서버 함수. 외박 설정 화면이나 관리자 모드(`mode: 'marks'`, 학원·기타·스카 등도 찾음)에 붙여넣은 글을 Claude(`claude-opus-5-5`, 구조화 출력)로 읽어 외박 목록 JSON을 돌려준다. 저장은 하지 않는다. 호출한 사람의 Clerk 토큰으로 Supabase `is_member` RPC를 불러 승인된 선생님인지 확인한다. Vercel 환경 변수 `ANTHROPIC_API_KEY`, `SUPABASE_URL`, `SUPABASE_ANON_KEY`가 필요하다.
- `package.json` — 서버 함수가 쓰는 `@anthropic-ai/sdk`. 화면(index.html)은 여전히 빌드 없이 그대로 올라간다.
- `supabase/import_sheet.sql` — 스프레드시트 자료 가져오기: 선진실 명단, 선진실 학생 학원 일정(통째로 바꿈), 토요일 오전·일요일 오후 학원 일정(더하기만 함), 반별 탭의 통학생(`tonghak`)과 스카 칸(학원 일정 `kinds`, 더하기만 함). `schema.sql` 다음에 **처음 한 번만** 실행한다. 다시 실행하면 앱에서 고친 선진실 표시·학원 일정이 시트대로 되돌아간다.
- `supabase/schema.sql` — 표, 행 단위 보안(RLS) 정책, 권한 함수, 실시간 반영 설정. 여러 번 실행해도 되게 작성되어 있다.

## 명령어

- 내 컴퓨터에서 실행: `python -m http.server 8000` 후 http://localhost:8000
  - 이 방법으로는 `/api` 서버 함수가 돌지 않는다. 외박 붙여넣기 분석까지 보려면 `vercel dev`를 쓰거나 배포된 사이트에서 확인한다.
- 스크립트 문법 검사 (린트·테스트는 없음):
  ```sh
  python -c "s=open('index.html',encoding='utf8').read(); open('/tmp/c.js','w',encoding='utf8').write(s.split('<script>')[1].split('</script>')[0])" && node --check /tmp/c.js
  ```
  `split('<script>')`는 속성이 없는 마지막 인라인 스크립트를 잡는다. 세션 임시 폴더가 있으면 `/tmp` 대신 쓴다.
- DB 구조를 바꾸면 `supabase/schema.sql`을 고치고 Supabase SQL Editor에서 다시 실행한다.
- 깃허브: https://github.com/woowuuk-lab/selfstudycheck (비공개). `gh`는 `C:\Program Files\GitHub CLI\gh.exe`에 있다.

## 구조

외부 라이브러리는 jsDelivr에서 버전을 고정해 불러온다: `@supabase/supabase-js@2.119.0`(UMD, `window.supabase`), `@clerk/ui@1.46.0`(로그인 창, `window.__internal_ClerkUICtor`를 만들어 `Clerk.load({ ui: { ClerkUI } })`에 넘김), `@clerk/clerk-js@6.48.0`(`boot`에서 동적으로 불러와 `window.Clerk`), `@clerk/localizations@4.28.0`의 `koKR`(ESM 동적 import).

스크립트는 즉시 실행 함수(IIFE) 하나다.

- **시작 화면**: `<body>` 바로 뒤의 `#intro`와 `<script data-intro>`(앱 스크립트와 따로 도는 작은 스크립트). 칠판에 분필로 출석부 칸을 긋고 ○를 채운 뒤 큰 체크, "김천고등학교 / 야간 자습일지" 제목이 나오고 막이 위로 걷힌다(약 3.2초). 페이지를 열 때마다 재생하고, 화면이나 키를 누르면 건너뛴다. 그동안 앱은 뒤에서 그대로 불러온다. 움직임 줄이기 설정이면 완성된 화면만 잠깐 보여 준다. `data-intro` 속성이 있어서 문법 검사 명령의 `split('<script>')`에는 잡히지 않는다.

- **상태**: `S`에는 서버 데이터와 로그인 정보가 있다(`students`, `leaves`, `recs[날짜][반]`, `members`, `requests`, `me`, `gate`). `ui`에는 화면 상태와 저장 전 수정 내용이 있다. 체크 화면은 `draft`/`dirty`, 날짜·교시별 수정은 `editDraft`/`editDirty`를 쓴다.
- **학년**: 지금 보는 학년은 `S.grade`(이 기기 `localStorage`의 `grade`에 기억, 처음에는 내 반 학년, 없으면 2학년)다. 첫 화면 제목의 "N학년"(`grade-btn`)을 누르면 학년을 고르고, `setGrade(g)`가 학생·기록·메모 캐시와 입력 중인 내용을 비우고 그 학년 것을 새로 읽는다. `S.students`·`S.recs`·`S.memos`·통계는 지금 학년 것만 들고 있다(읽을 때 `gsel`/`inGrade`, 쓸 때 `gradeCol()`). `leaves`·`checks`는 학생 id로 찾으므로 학년 구분 없이 읽는다. `notice`는 모든 학년이 같이 쓴다. DB에 `grade` 열이 없으면(`schema.sql`을 다시 실행하지 않음) `S.noGrade`가 켜지고 2학년으로만 동작한다. 선진실 `SEAT_MAP`의 기본 자리는 2학년에만 쓴다.
- **로그인·권한** (`boot` → `refreshGate`):
  - Clerk를 불러오고 `Clerk.addListener`로 로그인 사용자가 바뀌면 상태를 비우고 `refreshGate()`를 부른다.
  - Supabase 클라이언트는 `accessToken: () => Clerk.session.getToken()`으로 만든다. Supabase가 Clerk를 Third-Party Auth로 믿고, RLS에서 `auth.jwt()->>'sub'`(Clerk 사용자 id)로 사람을 구분한다.
  - `members`에 내 줄이 있으면 `gate='ok'`가 되고 `startData()`가 데이터를 불러온다. 없으면 `pending`이 되어 접근 요청 화면이 나온다. 관리자가 한 명도 없으면 `claim_first_admin` RPC로 첫 관리자가 될 수 있다.
  - 권한 검사는 **DB의 RLS가 진짜로 막는다**. 승인되지 않은 사람은 `students`·`records`·`leaves`를 읽을 수도 없다. 화면의 문은 안내일 뿐이다.
- **데이터 불러오기**: `loadStudents`, `loadLeaves`, `loadRecords(date)`가 표를 통째로 다시 읽는다. `watchDate(date)`는 화면에 필요한 날짜의 기록을 한 번 읽어 캐시한다(최대 8개 날짜). `startRealtime()`은 `postgres_changes` 채널 하나로 변경을 받아, 바뀐 표만 300ms 묶어서 다시 읽는다.
- **화면 그리기**: `render()`가 `#app`과 하단 저장 바 `#bar`를 `h()`로 처음부터 다시 만든다. 사용자 데이터는 텍스트 노드로만 넣는다. 다시 그리기는 `scheduleRender()`를 거치고, 텍스트 입력 중이면 미룬다. Clerk 로그인 창(`signInEl`)은 한 번만 만들어 다시 붙인다.
- **화면 이동**: 해시로 바꾼다. 화면은 `home`, `check`, `absent`, `edit`(탭 `day`/`academy`), `leave`, `stats`(결석 통계), `print`(출력), `roster`(7번 학생 명단 수정하기: `vRoster`, 반 명단은 `eStudents(app)`, 선진실은 배치도에서 자리를 눌러 넣고 빼는 `sjRoster`), `admin`(관리자만).
- **결석 통계** (`vStats`): 기간 안의 `records`를 1000줄씩 나눠 모두 읽고(`loadStatRows`, 결과는 `ui.stats`에 따로 두고 `S.recs` 캐시는 건드리지 않음), 저장된 `결석`만 학생 id별로 센다. 반 필터는 학생의 지금 반 기준이다. 기록이 바뀌면 `statsRev`를 올려 다시 읽는다.
- **상태 결정 규칙** (모든 화면에서 똑같이): `effective(stu, date, p)`는 저장된 기록 값을 먼저 쓰고, 없으면 `autoStatus`(외박 기간이면 외박, 통학 학생이면 통학, 그 요일의 `academy.slots`에 교시가 있으면 그 칸의 종류(`schedKind`: 학원·스카·송학·클라), 선진실 학생이면 선진실), 그것도 없으면 미체크다. 자동 상태는 `records`에 **저장하지 않는다**. 학원 일정이 없는 칸도 체크 화면에서 학원을 고를 수 있고(붉은색 `학원x` 표시), 결석자 확인에서는 "일정 외 학원"으로 따로 모인다.
- **선진실**: 체크 화면의 반 고르기에만 `선진실`(`SJ`)이 있다. 반마다 `sunjin`인 학생을 모아 보여 주고, 저장은 각 학생의 원래 반 `records` 줄에 한다. 명단은 `supabase/import_sheet.sql`로 처음에 넣는다.
- **선진실 자리**: 자리 칸은 `SEAT_MAP`(엑셀 배치도)에 고정이고, 누가 앉는지는 `seatAssign()`이 정한다(저장된 `seat` 먼저, 없으면 엑셀의 반·번호). 체크 화면과 7번 화면 배치도에서 이름을 끌어 다른 자리(`data-drop`)에 놓으면 `moveSeat`가 맞바꿔 저장한다(`seatDraggable`: 마우스는 조금 끌면, 터치는 0.35초 꾹 누른 뒤).
- **출력** (`vPrint` → `printSheet`): 한 반이 A4 가로 한 장에 들어가게 학생 줄 높이를 인원수로 정한다(`PRINT_BODY_H`, 약 55명까지. 더 많은 선진실은 여러 장). 왼쪽과 오른쪽 끝에 반·번호·이름이 있고, 5명마다 번갈아 색칠한다(`tr.shade`). 오른쪽 이름과 색칠은 엑셀에는 없다.
- **넓은 칸 끌기** (`PAN_BOXES`): 표·배치도·출력 미리보기·탭이 화면보다 넓으면 마우스로 끌어 옮긴다. 버튼 위에서도 8px 넘게 끌면 옮기고 누르기는 무시한다.
- **엑셀 내려받기** (관리자 모드 `xlPanel` → `exportXlsx`): 고른 기간(최대 `XL_MAX_DAYS`=62일)·학년(지금 학년 또는 모든 학년)의 반마다 한 시트와 선진실 시트를 출력(`printSheet`)과 거의 같은 칸 배치로 만든다(`xlSheet`, 칸 글자는 `printText` 공통). 화면 캐시와 따로 그 학년 학생·기록을 읽고(`xlStudents`, `xlRecords`), 상태는 `dayMark`+`autoStatus`로 정한다. `exceljs@4.4.0`은 처음 내려받을 때만 jsDelivr에서 불러온다(`loadExcelJS`).
- **외박 붙여넣기** (`aiPanel`): 글을 `/api/parse-leaves`로 보내고, 결과를 `aiMatch`로 명단과 맞춰 `ui.aiRows` 확인 화면에 보여 준다. 선생님이 학생·날짜를 고치고 등록을 눌러야 `API.addLeaves`로 저장된다. 애매한 줄(학생을 못 찾음, 이름이 다름)은 꺼진 채로 나온다.
- **Claude로 한꺼번에 입력** (관리자 모드 `amPanel`): 글을 `/api/parse-leaves`에 `mode: 'marks'`로 보내 학원·기타·스카·불참·송학·클라·외박을 찾고, `ui.amRows` 확인 화면에서 고친 뒤 `amSave`로 저장한다. 외박은 `leaves`, 매주 되풀이는 학생의 `academy`, 나머지는 날짜별 `records`에 들어간다(일정에 없는 학원은 `_ok`를 붙여 확인된 학원으로, 기타 사유는 그 날짜·반 `memos`로). 이미 저장된 다른 값을 바꾸게 되면 `ui.amConf`에 보여 주고 한 번 더 눌러야 저장한다. 지금 보는 학년만 다룬다.
- **저장**: 모든 쓰기는 `guarded()`를 거친다(오류 알림, 성공 시 다시 그리기). 학생·외박은 `API` 객체, 출결은 `saveMarks(date, cls, patch)`가 서버의 최신 (날짜, 반) 줄을 읽어 patch 칸만 바꿔 upsert한다. 체크 화면은 바뀐 칸만 patch로 보낸다. patch 값이 null이면 그 칸을 지운다. 쓰기 뒤에는 해당 표를 다시 읽는다.

## 데이터 구조 (Supabase)

| 표 | 기본 키 | 열 |
|---|---|---|
| `members` | `user_id`(Clerk id) | `name`, `email`, `role`(`teacher`/`admin`), `approved_at`, `approved_by`, `grade`·`cls`(맡은 학년·반, 반이 비면 둘 다 없음. 학년을 넣기 전에 정한 반은 2학년으로 옮김. `memberCls(m)`) |
| `requests` | `user_id` | `name`, `email`, `requested_at` |
| `students` | `id`(uuid) | `grade`(1~3, 기본 2), `cls`, `no`, `name`, `sunjin`(선진실 학생 여부), `tonghak`(통학 학생 여부, 선진실과 함께 켜지 않음), `seat`(선진실 자리 이름 예: `B3`, `none`이면 자리 없음, 비면 `SEAT_MAP`의 반·번호 자리), `academy` jsonb `{slots:{"요일(0=일)":["p1","p2"]}, kinds?:{"요일":{"p1":"스카"}}}` (`slots`에 있는 칸이 일정이고, `kinds`에 적힌 칸만 스카·송학·클라, 없으면 학원) (예전 `{days, periods}` 형식은 `normAcademy`가 읽을 때 바꿈) |
| `leaves` | `id`(uuid) | `sid`→students(삭제 시 같이 삭제), `from_date`, `to_date`(포함), `memo`, `created_by` |
| `records` | (`date`, `grade`, `cls`) | `marks` jsonb `{학생id: {p1?, p2?, p1_ok?, p1_t?}}`, `updated_at`, `updated_by`. `교시_t`는 체크 화면에서 지각을 누른 시각(`"19:05"`)으로, 칸 값이 바뀌며 같이 보내지 않으면 `saveMarks`가 지운다. `교시_ok`는 자습일지 수정하기(`eDay`)에서 일정 없는 칸을 학원으로 저장했다는 표시로, 결석자 확인에서 "일정 외 학원" 대신 "확인된 학원"(`학원확인`)으로 나온다(`okAcademy`). 칸 값을 바꾸며 `_ok`를 같이 보내지 않으면 `saveMarks`가 지운다 |
| `notice` | `id`(항상 1, 한 줄만) | `body`(공지 글, 빈 글이면 첫 화면에 안 보임), `updated_at`, `updated_by` |
| `checks` | (`date`, `sid`, `kind`) | `kind`(`결석`/`학원추가`=일정 외 학원), `checked_by`, `checked_at`. 결석자 확인의 확인 칸. 첫 화면 결석자 확인 타일의 "미확인 N"은 내 반(`myCls()`)의 어제 확인 안 된 학생 수(`myUnconfirmed`) |
| `memos` | `id`(uuid) | `date`, `grade`(쓸 때 보던 학년), `cls`(쓸 때 보던 반, 선진실 화면이면 null), `body`, `created_by`, `created_at` |

학생 명단(반·번호·이름, 추가·삭제, 선진실)은 7번 "학생 명단 수정하기"(`roster`)에서만 고친다. 반을 옮겨도 예전 `records`는 원래 반 줄에 남고, `recMark`가 지금 반 줄에 없으면 그날의 다른 반 줄에서 찾는다.

`memos`는 회원이 읽고 쓴다. 체크 화면과 날짜·교시별 수정(`eDay`) 오른쪽 아래에 항상 떠 있는 메모 창(`memoFloat`, 기본은 펼침, 접으면 `localStorage`의 `memoFolded`에 기억)에서 날짜·반마다 따로 여러 개 남긴다(창에는 지금 고른 날짜·반 메모만, `memosOf`). 입력 중인 글도 `ui.memoTexts["날짜_반"]`에 반별로 따로 두고, `ui.memoText` 접근자가 지금 `ui.date`·`ui.cls` 것을 읽고 쓴다. 결석자 확인(`vAbsent`)에서는 그 날짜 메모를 반 표시와 함께 본다(반을 고르면 그 반 메모와 선진실 메모만). `S.memos[날짜]`는 `watchDate`가 기록과 함께 읽고 같은 기준으로 캐시에서 지운다.

`notice`는 회원이 읽고 관리자만 쓴다. 첫 화면(`vHome`) 제목 칸 바로 아래에 2줄까지 보이고, 관리자 모드(`vAdmin`)에서 입력·내리기를 한다.

RLS 요약: 데이터 표 3개는 `is_member()`만 읽기·쓰기. `members`는 본인 또는 회원이 읽고 관리자만 쓴다. 관리자는 한 명뿐이다(`members_one_admin` 고유 색인). 앱에서는 관리자를 내리거나 지울 수 없다(`keep_admin` 트리거). 관리자를 바꿀 때는 Supabase Table Editor에서 직접 고친다. `members.grade`·`cls`는 관리자가 관리자 모드에서 정하거나, 본인이 첫 화면에서 `set_my_class(p_grade, p_cls)` RPC로 정한다(반 고르기는 1학년 1반 ~ 3학년 9반 하나로 고른다). 결석자 확인은 열 때마다 이 반(`myCls()`, 지금 보는 학년의 반일 때만)을 고른 채로 시작하고, 전체에서는 이 반 학생이 먼저 나온다. `requests`는 본인이 넣고(회원이 아닐 때만) 본인·관리자가 읽고 지운다.

- 상태 값은 한국어 문자열 `출석`, `지각`, `송학`, `클라`, `결석`, `학원`, `기타`, `스카`, `불참`, `선진실`, `통학`, `외박`이다. 체크 화면의 학원 버튼은 다시 누를 때마다 `AWAY`(학원 → 기타 → 스카 → 불참) 순으로 바뀐다. 토·일요일에만 출석 버튼이 `PRESENT`(출석 → 송학 → 클라) 순으로 바뀐다(`isWeekend`). 결석 버튼은 다시 누를 때마다 `LATE`(결석 → 지각) 순으로 바뀐다. 지각·송학·클라·기타·스카·불참은 저장 값으로만 있고 자동 상태에는 없다. 교시 키는 `ALL_PERIODS`에서 화면 이름과 연결된다: 평일 `p1`/`p2`(야자1·2), 토요일은 `a1`/`a2`(오전1·2)가, 일요일은 `n1`/`n2`(오후1·2)가 앞에 더 있다. 그날의 교시는 `periodsOf(날짜)`로 구한다.
- 화면에서 쓰는 외박 필드 이름은 `from`/`to`이고, DB 열 이름은 `from_date`/`to_date`다. 변환은 `loadLeaves`와 `API.addLeaves`(여러 명을 한 번에 넣음)가 한다.

## 제약 사항

- 사용자에게 보내는 답변, 커밋 메시지, 문서는 한국어로만 쓴다.
- 삭제처럼 되돌릴 수 없는 동작은 화면 안에서 두 번 누르는 "정말 삭제" 방식으로 확인한다(`ui.armed`).
