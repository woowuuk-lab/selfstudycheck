# 008 메모 창 본문 글자가 13px로 작음

- 규칙: 검사기 J-5 (body text below 14px). 이 규칙은 이번 규칙 모음(public-2026.11.06-1)에는 없는 **검사기 규칙**이며, 규칙 모음 기준 통과·실패 판정이 아니다
- 검사기: unslop 1.0.3 `detect.mjs`
- 차단 상태: 없음 (우선순위 낮음)
- TOUCHES-DS: 아니오

## 문제 (지금 코드, `index.html`)

검사기는 14px 미만 글자 25곳을 지적했다. 재확인해 보니 대부분 표 머리·번호·상태 표시 같은 짧은 보조 글자라 문제로 보지 않았다. 사람이 문장을 쓰고 읽는 **메모 본문**만 남겼다.

```css
/* 254줄 */ .memo-pop { … font-size: 13px; … }
/* 257줄 */ .memo-pop textarea { min-height: 52px; font-size: 13px; padding: 6px 8px; }
/* 264줄 */ .memo-item .txt { white-space: pre-wrap; overflow-wrap: anywhere; font-size: 13px; }
```

## 목표

- 254줄 `.memo-pop`의 `font-size: 13px` → `font-size: 14px`
- 257줄 `.memo-pop textarea`의 `font-size: 13px` → `font-size: 14px`
- 264줄 `.memo-item .txt`의 `font-size: 13px` → `font-size: 14px`

## 이 저장소의 관례

본문 글자는 `.board .body { font-size: 14px; line-height: 1.5; }`(221줄)처럼 14px이다. 메모 본문도 같게 한다.

## 단계

1. 위 세 줄에서 `font-size: 13px`만 `font-size: 14px`로 바꾼다.
2. `.memo-pop .group-h`(255줄, 제목), `.memo-pop .btn`(258줄), `.memo-item .meta`(265줄, 12px)는 바꾸지 않는다.

## 건드리지 말 것

메모 창 너비(`min(270px, …)`), 위치, 접기 동작, 스크립트.

## 확인

1. `CLAUDE.md`의 스크립트 문법 검사.
2. 체크 화면과 자습일지 수정 화면에서 메모 창을 펼쳐, 긴 메모가 창 안에서 줄바꿈되고 창이 화면 밖으로 넘치지 않는지 휴대폰 폭(360px)에서 본다. 밝은·어두운 화면 둘 다.
