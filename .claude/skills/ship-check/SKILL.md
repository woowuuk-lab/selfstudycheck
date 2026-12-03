---
name: ship-check
description: 커밋·푸시·배포 전에 비밀 키, 문법, 라이브러리 버전, 문서, 커밋 메시지를 점검한다.
disable-model-invocation: true
---

# 배포 전 점검

아래를 차례로 확인하고, 끝에 항목별 통과/문제를 표로 보고한다. 점검만 한다. 문제를 고치거나 커밋·푸시하는 것은 사용자가 원할 때만 한다.

## 1. 바뀐 내용

`git status`와 `git diff`(올리지 않은 커밋이 있으면 `git log origin/main..HEAD`와 `git diff origin/main`)로 무엇이 올라가는지 본다.

## 2. 비밀 키

- `config.js`에는 공개 값만 있어야 한다: Clerk `pk_...`, Supabase 주소, anon 키.
- 바뀐 파일 전체에서 다음이 없는지 찾는다: `sk_live`, `sk_test`, `service_role`, `sk-ant-`, `SUPABASE_SERVICE`, `.env` 파일.
  - Supabase 키가 보이면 JWT 가운데 부분을 base64로 풀어 `"role":"anon"`인지 확인한다. `service_role`이면 **멈추고** 사용자에게 알린다.
- `api/parse-leaves.js`의 키는 `process.env`에서만 읽어야 한다.

## 3. 문법

`python .claude/skills/syntax-check/check.py index.html`이 통과해야 한다. `api/`의 파일이 바뀌었으면 `node --check api/파일.js`도 한다.

## 4. 외부 라이브러리 버전 고정

index.html의 jsDelivr 주소가 모두 `@버전`이 붙은 고정 주소인지 본다(`@latest`나 버전 없는 주소 금지). CLAUDE.md의 **구조** 절에 적힌 버전과 같은지도 본다.

## 5. 문서

- DB 구조가 바뀌었으면 `CLAUDE.md`의 데이터 구조 표가 맞는지 본다. `supabase/schema.sql`을 다시 실행해야 한다는 안내가 필요한지 적는다.
- 새 화면·상태 값·함수 이름이 생겼으면 CLAUDE.md에 반영됐는지 본다.

## 6. 커밋 메시지

- 한국어로만 쓴다. 기존 커밋처럼 바뀐 내용을 한 줄로 쓴다(예: `체크 화면에서 선택해도 스크롤 위치가 맨 위로 튕기지 않게`).
- 마지막에 시스템이 알려 준 Co-Authored-By 줄을 붙인다.

## 7. 배포 후 확인할 것

배포 방법(깃허브 연결로 자동 배포인지, `vercel deploy`인지)을 모르면 사용자에게 묻는다. 사용자가 배포된 사이트에서 직접 볼 것을 한두 줄로 알려 준다(바뀐 화면, 외박 붙여넣기처럼 서버 함수가 필요한 기능).
