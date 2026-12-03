# 002 처음으로·작은 칩·더 보기·메모 버튼 등이 터치 화면에서 44px보다 작음

- 규칙: KR-3 (hard, 판단 검사)
- 규칙 모음: public-2026.11.06-1 (체크섬 2ff9cedd3abd8868acb8ea7c4fffa3b32cd6ed6971788ad3aca4a1a8d19ab78f), unslop 1.0.3 검사기 J-3a와 일부 같은 곳
- 차단 상태: 없음 (바로 실행 가능)
- TOUCHES-DS: 예 (`index.html` 안의 공용 버튼 CSS)

## 문제 (지금 코드, `index.html`)

| 줄 | 규칙 | 지금 높이(대략) | 쓰이는 곳 |
|---|---|---|---|
| 44 | `.back { … padding: 6px 14px; font-size: 14px; }` | 33px | 모든 화면 왼쪽 위 "← 처음으로" |
| 70, 72 | `.chip { padding: 6px 12px … }`, `.chip.sm { padding: 3px 9px; font-size: 13px; min-width: 0; }` | 34px, 26px | 반 고르기, 보기(배치도/명단), 교시, 이전 주·다음 주, 모두 선택, 선진실·통학 켜기 |
| 74 | `.tab { … padding: 10px 14px; }` | 42px | 수정 화면 탭 |
| 77 | `.btn { … padding: 8px 14px; }` | 40px | 대부분의 버튼 |
| 200 | `.datenav .btn { padding: 0 10px; min-width: 38px; }` | 날짜 칸 높이 | 날짜 앞뒤 버튼 |
| 223 | `.board .more { … padding: 2px 0 0; font-size: 12px; }` | 20px | 첫 화면 공지 "더 보기/접기" |
| 235 | `.wk-item .acts .btn { padding: 6px 10px; }` | 36px | 외박 목록의 버튼 |
| 258 | `.memo-pop .btn { padding: 5px 10px; font-size: 13px; }` | 30px | 메모 창 버튼 |
| 281 | `.cover .my-cls { … padding: 2px 8px; font-size: 13px; }` | 24px | 첫 화면 "내 반" 고르기 |

## 목표

`</style>` 바로 위(285줄 근처)에, 001 계획의 덩어리가 이미 있으면 그 아래에 다음을 그대로 넣는다. 터치 화면에서만 적용되어 컴퓨터 화면의 촘촘함은 그대로다. 글자 크기·색·안쪽 여백은 바꾸지 않고 최소 높이·너비만 정한다(내용은 `inline-flex`로 가운데에 온다).

```css
/* 터치 화면: 손가락으로 누르는 것은 44px 이상 (KR-3) */
@media (pointer: coarse) {
  .back, .btn, .chip, .chip.sm, .tab, .datenav .btn, .board .more, .cover .my-cls {
    min-height: 44px; min-width: 44px;
  }
  .back, .btn, .chip, .chip.sm, .board .more { display: inline-flex; align-items: center; justify-content: center; }
}
```

`.chip.sm`을 따로 적는 까닭: 72줄의 `.chip.sm { min-width: 0 }`이 `.chip`보다 구체적이라, 따로 적지 않으면 이기기 때문이다.

## 이 저장소의 관례

- 모든 CSS는 `index.html`의 `<style>` 하나에 있고, 화면 조건 규칙은 `@media (max-width: 520px) { … }`(54줄)처럼 덧붙인다.
- 새 색·간격 변수는 만들지 않는다.

## 단계

1. `index.html`에서 `</style>`을 찾는다.
2. 그 바로 위(001 덩어리가 있으면 그 아래)에 "목표"의 CSS를 그대로 붙인다.
3. 다른 줄은 바꾸지 않는다.

## 건드리지 말 것

- `.seg button`, `.slot-btn`은 001 계획 소관이다. 여기서 다루지 않는다.
- 버튼 글자·색·순서·스크립트, 마우스 화면 크기.
- `.seat`(배치도 자리)는 이미 높이 58px 이상이다.

## 확인

1. `CLAUDE.md`의 스크립트 문법 검사를 돌린다.
2. 터치 기기(또는 개발자 도구의 터치 흉내)에서 위 표의 화면을 하나씩 열어, 계산된 높이가 44px 이상인지 본다: 첫 화면(공지 더 보기, 내 반), 체크 화면(반 칩, 선진실 보기·교시 칩, 날짜 앞뒤 버튼), 외박 화면(이전 주·다음 주, 목록 버튼), 메모 창, 7번 명단(선진실·통학 칩).
3. 버튼 안 글자가 세로 가운데에 있는지, 칩 줄이 이상하게 늘어나지 않는지 본다. 밝은·어두운 화면 둘 다.
4. 이웃 버튼끼리 겹치지 않는지 본다(칩 사이 간격 6px은 그대로 남는다).
5. 컴퓨터(마우스) 화면은 전과 같은지 본다.
6. 확인하지 못한 화면은 "확인 안 됨"으로 적는다.
