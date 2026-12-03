# 007 일반 글의 숫자에 고정폭 숫자(tabular-nums)를 씀

- 규칙: TY-1 (hard, 판단 검사) — 일반 글은 글꼴의 보통 숫자를 쓴다. 단, ST-4(바뀌는 값 때문에 화면이 튀지 않게)로 실시간으로 바뀌는 숫자와 표의 숫자 열은 남긴다
- 규칙 모음: public-2026.11.06-1 (체크섬 2ff9cedd3abd8868acb8ea7c4fffa3b32cd6ed6971788ad3aca4a1a8d19ab78f)
- 차단 상태: 없음 (우선순위 낮음)
- TOUCHES-DS: 아니오 (`.tnum` 클래스 정의는 그대로 두고, 쓰는 곳만 줄임)

## 문제

`.tnum { font-variant-numeric: tabular-nums; }`(39줄)가 날짜·시간·"3반 5번" 같은 일반 글에도 붙어 있다.

## 목표: `tnum`을 남길 곳과 뺄 곳

**남긴다** (실시간으로 바뀌는 숫자나 표의 숫자 열):
- 1183줄 근처 출석 인원 창: `h('div', { class: 'tnum' }, p.label + ' ', …)`
- 1185줄 근처 상태별 개수: `h('span', { class: 'pill tnum ' + …`
- 1198줄 근처 표의 반·번호 칸: `class: 'no tnum ' + fz(…)` (두 곳)
- 1054줄 근처 메모 개수: `{ class: 'cnt tnum' }`

**뺀다** (클래스 문자열에서 `tnum` 낱말과 그 앞뒤 공백 하나만 지운다):
| 줄(근처) | 지금 | 바뀐 뒤 |
|---|---|---|
| 751 | `{ class: 'today tnum' }` | `{ class: 'today' }` |
| 870 | `{ class: 'today tnum' }` | `{ class: 'today' }` |
| 805 | `{ class: 'muted tnum', style: 'font-weight:400;font-size:13px' }` | `{ class: 'muted', style: … }` |
| 817 | `{ class: 'muted tnum', style: 'font-weight:400' }` | `{ class: 'muted', … }` |
| 819 | `{ class: 'muted tnum', style: 'font-size:13px;font-weight:400' }` | `{ class: 'muted', … }` |
| 826 | `{ class: 'muted tnum', style: 'font-weight:400' }` | `{ class: 'muted', … }` |
| 831 | `{ class: 'muted tnum', style: 'font-size:13px;font-weight:400' }` | `{ class: 'muted', … }` |
| 993, 1016, 1025 | `{ class: 'sub tnum' }` | `{ class: 'sub' }` |
| 1031 | `h('span', { class: 'tnum' }, rest.length + '명')` | `h('span', null, rest.length + '명')` |
| 1041 | `h('span', { class: 'tnum', style: 'flex:1' }, …)` | `h('span', { style: 'flex:1' }, …)` |
| 1061 | `{ class: 'muted tnum', style: 'font-weight:400;flex:1' }` | `{ class: 'muted', … }` |
| 1275 | `{ class: 'tnum muted', style: 'font-weight:400' }` | `{ class: 'muted', … }` |
| 1294 | `h('span', { class: 'tnum' }, rows.length + '명', …` | `h('span', null, rows.length + '명', …` |
| 1296 | `{ class: 'tnum muted', style: 'min-width:64px' }` | `{ class: 'muted', … }` |

줄 번호는 다른 계획을 먼저 실행하면 밀린다. 줄 번호 대신 위 "지금" 글자로 찾는다.

## 이 저장소의 관례

`h(태그, 속성, …자식)`으로 화면을 만든다. 속성이 없으면 `null`을 넘긴다(예: `h('b', null, s.name)`).

## 단계

1. 위 "뺀다" 표의 줄을 하나씩 찾아 "바뀐 뒤"처럼 고친다. 속성이 `class` 하나뿐이면 객체 대신 `null`.
2. "남긴다" 목록의 줄은 건드리지 않는다.
3. 39줄 `.tnum` 정의는 남긴다.

## 건드리지 말 것

글 내용, 다른 클래스, 스타일, 순서.

## 확인

1. `CLAUDE.md`의 스크립트 문법 검사(스크립트를 고쳤으니 꼭).
2. `grep -n "tnum" index.html`이 39줄 정의와 "남긴다" 목록의 줄만, 모두 5줄(정의 1줄 + 1054·1183·1185·1198 근처 4줄)을 보여 주는지 본다.
3. 첫 화면 날짜, 관리자 모드 목록, 선진실 배치도, 메모 창, 결석자 확인을 열어 오류 없이 그려지는지 본다.
