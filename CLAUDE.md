# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 프로젝트 개요

"2026 2학년 자습일지"는 2학년 1~8반의 야간자율학습(야자1·야자2) 출결을 기록하는 앱이다. 앱 전체가 `index.html` 한 파일로 되어 있다. CSS와 자바스크립트가 파일 안에 들어 있고, 빌드 과정이나 외부 라이브러리는 없다. 일반 웹사이트가 아니라 **claude.ai 아티팩트**로 동작한다. 요구사항은 `prd.md`에 있고, 화면 문구는 모두 한국어다.

- 배포 주소: https://claude.ai/artifact/V5bD1mgEQBY1R2tzGtKcUK
- 데이터는 아티팩트의 공유 데이터베이스(`db` 기능)에 저장된다. 그래서 `index.html`을 브라우저에서 바로 열면 "저장소에 연결할 수 없습니다" 안내만 나오고 데이터는 보이지 않는다.

## 명령어

- 스크립트 문법 검사 (이 밖의 린트나 테스트는 없음):
  ```sh
  python -c "s=open('index.html',encoding='utf8').read(); open('/tmp/c.js','w',encoding='utf8').write(s.split('<script>')[1].split('</script>')[0])" && node --check /tmp/c.js
  ```
  세션에 임시 작업 폴더(scratchpad)가 있으면 `/tmp` 대신 그 폴더를 쓴다.
- 배포: Artifact 도구로 `index.html`을 게시하면서 `url: https://claude.ai/artifact/V5bD1mgEQBY1R2tzGtKcUK`를 넘겨야 같은 링크가 유지된다. 다시 배포할 때는 `capabilities`를 생략해야 기존 설정이 유지된다. 기능 설정은 다음과 같다.
  ```json
  {"db": {"rules": [
     {"path": "access", "read": "view", "write": "admin"},
     {"path": "requests", "read": "admin", "write": "admin"},
     {"path": "requests/{self}", "read": "interact", "write": "interact"}]},
   "user": {"scopes": ["profile"]}}
  ```
- 데이터 확인·입력: 같은 주소로 `ArtifactData` 도구를 쓴다. 컬렉션 구조는 아래 데이터 구조 항목에 있다.
- 깃허브: https://github.com/woowuuk-lab/selfstudycheck (비공개, `main` 브랜치). `gh`는 `C:\Program Files\GitHub CLI\gh.exe`에 설치되어 있다.

## 구조

파일은 아티팩트 페이지 규칙을 따른다.
- `<html>`, `<head>`, `<body>` 태그를 쓰지 않는다. 게시할 때 플랫폼이 감싼다.
- 맨 앞에 `<title>`을 둔다.
- 색은 모두 `:root`의 CSS 변수로 정의하고, 다크 모드 값은 `prefers-color-scheme` 블록과 `[data-theme="dark"]`에서 다시 정의한다.

스크립트는 즉시 실행 함수(IIFE) 하나로 되어 있다.

- **상태**: `S`에는 서버 데이터가 있다(`students`, `leaves`, `recs[날짜][반]`, 날짜별 구독). `ui`에는 화면 상태와 아직 저장하지 않은 수정 내용이 있다. 체크 화면은 `draft`/`dirty`, 날짜·교시별 수정 화면은 `editDraft`/`editDirty`를 쓴다.
- **로그인·권한** (`boot`, `updateGate`, `vGate`, `vAdmin`):
  - 로그인은 claude.ai 계정 그대로다. `user.me()`로 id·이름을 얻고, id가 없으면 로그인 안내만 보인다.
  - 관리자 = 소유자 또는 공유 메뉴 편집자(`me.isOwner || me.canEdit`). 관리자가 아니면 `access/{내 id}` 문서가 있어야 `S.gate = 'ok'`가 되고, 그때 `startData()`가 학생·외박·기록 구독을 시작한다.
  - 권한이 없는 사람은 `requests/{내 id}`에 접근 요청을 쓰고, 관리자 모드에서 승인(`grant`)하면 `access`에 기록된다. `user.search()`로 직접 찾아 권한을 줄 수도 있다.
  - 사람은 id로만 저장하고 이름은 `nameOf(id)`가 `user.profiles()`로 그때그때 조회한다. 이름을 db에 저장하지 않는다.
  - 이 문은 화면을 가리는 것이다. 공유를 받은 사람은 db 규칙상 `students`·`records`를 읽을 수 있으므로, 진짜 접근 제한은 공유 메뉴가 맡는다.
- **데이터 불러오기** (`startData`):
  - `claude.use('db')`와 `claude.use('user')`로 기능을 가져온다.
  - `students`와 `leaves`는 컬렉션 전체를 한 번씩만 구독한다.
  - `records`는 `watchDate(date)`가 날짜별로 구독한다(`where('date','==',date)`). 최대 6개 날짜까지만 유지하고 오늘 날짜는 항상 남긴다.
  - 10초 안에 응답이 없으면 연결 실패 안내를 띄운다.
  - `user.can('data.write') === false`이거나 저장이 `invalid_argument`로 거부되면 보기 전용 모드가 된다.
- **화면 그리기**: `render()`가 `#app`과 하단 고정 저장 바 `#bar`를 `h()` 함수로 처음부터 다시 만든다. 사용자 데이터는 모두 텍스트 노드로 넣고 innerHTML은 쓰지 않는다. 데이터 변경 알림은 `scheduleRender()`를 거친다. 입력칸에 글자를 입력하는 중이면 다시 그리기를 미뤄서 입력이 끊기지 않게 한다.
- **화면 이동**: 주소의 해시로 화면을 바꾼다. 화면은 `home`, `check`, `absent`, `edit`, `leave` 다섯 개이고, `edit`에는 `day`, `academy`, `students` 탭이 있다.
- **상태 결정 규칙** (핵심 로직이므로 모든 화면에서 똑같이 지킨다): `effective(stu, date, p)`는 저장된 기록 값을 먼저 쓴다. 없으면 `autoStatus`를 쓴다. `autoStatus`는 날짜가 외박 기간 안이면 외박, 요일·교시가 `student.academy`와 맞으면 학원을 돌려준다. 둘 다 아니면 미체크다. 자동 상태는 `records`에 **절대 저장하지 않는다**. 그래야 학원 일정이나 외박을 나중에 바꿨을 때, 저장된 값이 없는 칸에 바로 반영된다.
- **저장**:
  - `saveMarks(date, cls, patch)`는 현재 기록에 수정 내용을 합친 뒤 `records/{날짜}_c{반}` 문서 전체를 `set`한다. 수정 내용의 값이 null이면 그 칸을 지운다.
  - 모든 저장은 `guarded()`를 거친다. 이 함수가 보기 전용 확인, 오류 알림, 권한 하향을 맡는다.
  - 학원 일정은 학생 문서를 직접 `update`한다.

## 데이터 구조 (`db`)

| 컬렉션 | 문서 ID | 필드 |
|---|---|---|
| `students` | 자동 생성 | `cls`, `no`, `name`, `academy: {days:[0~6, 0=일], periods:["p1","p2"]}` |
| `records` | `YYYY-MM-DD_c{반}` | `date`, `cls`, `marks: {학생ID: {p1?, p2?}}`, `updatedAt` |
| `leaves` | 자동 생성 | `sid`, `from`, `to` (YYYY-MM-DD, 종료일 포함), `memo`, `by`(사용자 id) |
| `access` | 사용자 id | `role: "teacher"`, `at`, `by`(승인한 관리자 id) — 관리자만 쓰기 |
| `requests` | 사용자 id | `at` — 본인만 자기 요청을 쓰고, 관리자만 전체를 읽음 |

`records.updatedBy`도 사용자 id다.

- 상태 값은 한국어 문자열 `출석`, `결석`, `학원`, `외박`이다.
- 교시 키 `p1`/`p2`는 `PERIODS`에서 화면 이름과 연결된다.
- `CLASSES`나 `PERIODS`를 바꾸면 앱 전체가 바뀐다. 하지만 이미 저장된 기록은 예전 키 그대로 남는다.

## 제약 사항

- 아티팩트 화면에서는 `alert`, `confirm`, `prompt`가 동작하지 않는다. 그래서 삭제처럼 되돌릴 수 없는 동작은 화면 안에서 두 번 누르는 "정말 삭제" 방식으로 확인한다(`ui.armed`).
- 다른 사람이 데이터를 저장하려면 아티팩트 공유 메뉴에서 참여자(Contributor) 이상 권한을 받아야 한다.
- 사용자에게 보내는 답변, 커밋 메시지, 문서는 한국어로만 쓴다.
