# 006 버튼을 눌렀을 때 눌림 반응이 없음

- 규칙: KR-10 (hard, 판단 검사) — 누른 버튼은 scale(0.96)으로 반응. 반응이 없으면 문제. KR-16 — 바로 오는 반응은 100~160ms
- 규칙 모음: public-2026.11.06-1 (체크섬 2ff9cedd3abd8868acb8ea7c4fffa3b32cd6ed6971788ad3aca4a1a8d19ab78f)
- 차단 상태: 없음
- TOUCHES-DS: 예 (공용 버튼 CSS)

## 문제

`index.html`의 CSS에 `:active`도 `transition`도 없다(`grep -n ":active\|transition" index.html` → 0줄). 휴대폰으로 체크할 때 눌렸는지 손끝에서 바로 알 수 없다. 버튼을 누르면 화면을 다시 그리므로(`render()`), 반응은 누르고 있는 동안에만 보이면 된다.

## 목표

77~81줄의 `.btn` 규칙들 바로 아래(81줄 `.btn:disabled { … }` 다음 줄)에 그대로 넣는다.

```css
/* 누름 반응 (KR-10): 누르는 동안 살짝 작아진다. 움직임 줄이기 설정이면 하지 않는다 */
@media (prefers-reduced-motion: no-preference) {
  .btn, .chip, .back, .tile, .slot-btn, .seg button { transition: transform .12s ease-out; }
  .btn:active:not(:disabled), .chip:active:not(:disabled), .back:active, .tile:active,
  .slot-btn:active:not(:disabled), .seg button:active:not(:disabled) { transform: scale(.96); }
}
```

## 이 저장소의 관례

움직임은 이미 268줄처럼 `@media (prefers-reduced-motion: no-preference) { … }` 안에서만 쓴다(`.toast`의 `animation: up .2s ease-out`). 같은 방식을 따른다.

## 단계

1. `index.html`에서 `.btn:disabled { opacity: .45; cursor: not-allowed; }`(81줄)를 찾는다.
2. 그 다음 줄에 "목표"의 CSS를 그대로 넣는다.
3. 다른 줄은 바꾸지 않는다.

## 건드리지 말 것

- `.seat`(배치도 자리)는 끌어 옮기기(`seatDraggable`)와 겹치므로 넣지 않는다.
- `.seat-drag`, `.memo-fab`, 스크립트.

## 확인

1. `CLAUDE.md`의 스크립트 문법 검사.
2. 휴대폰에서 첫 화면 메뉴 타일, 체크 화면 상태 버튼, 반 칩, 저장 버튼을 꾹 눌러 살짝 작아졌다가 떼면 돌아오는지 본다.
3. 꺼진 버튼(읽기 전용일 때)은 작아지지 않는지 본다.
4. 운영체제의 "움직임 줄이기"를 켜면 반응이 없는지 본다.
5. 체크 화면 표에서 누를 때 표가 흔들리거나 옆 칸이 움직이지 않는지(scale은 자리를 차지하지 않으므로 움직이지 않아야 한다) 본다.
6. 7번 화면 배치도에서 자리 끌어 옮기기가 전처럼 되는지 본다.
