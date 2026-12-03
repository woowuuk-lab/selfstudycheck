# 004 첫 화면 공지 상자의 왼쪽 굵은 색 띠 없애기

- 규칙: DEC-1, DEC-2 (hard, 판단 검사) — 장식은 내용이 그것 없이 읽히지 않을 때만. 같은 가장자리를 이미 두 가지가 표시하면 선을 뺀다
- 규칙 모음: public-2026.11.06-1 (체크섬 2ff9cedd3abd8868acb8ea7c4fffa3b32cd6ed6971788ad3aca4a1a8d19ab78f)
- 차단 상태: 없음
- TOUCHES-DS: 아니오 (공지 상자 한 곳)

## 문제 (지금 코드, `index.html` 219줄)

```css
.board { background: var(--surface); border: 1px solid var(--line); border-left: 4px solid var(--accent); border-radius: var(--r); padding: 10px 14px; display: flex; gap: 10px; align-items: flex-start; }
```

공지 상자는 이미 ① 1px 테두리 ② 강조색의 "공지" 표시(`.board .tag`, 220줄)로 구분된다. 왼쪽 4px 강조색 띠는 같은 것을 세 번째로 표시하는 장식이고, 생성된 화면의 대표적인 흔적(옆 띠 강조 테두리)이다. 빼도 공지라는 것은 "공지" 표시로 그대로 읽힌다.

## 목표

219줄에서 `border-left: 4px solid var(--accent); `만 지운다. 결과:

```css
.board { background: var(--surface); border: 1px solid var(--line); border-radius: var(--r); padding: 10px 14px; display: flex; gap: 10px; align-items: flex-start; }
```

## 이 저장소의 관례

다른 상자(`.panel` 62줄, `.tile` 55줄)는 모두 `border: 1px solid var(--line); border-radius: var(--r);`만 쓴다. 공지 상자도 같은 모양이 된다.

## 단계

1. `index.html` 219줄에서 `border-left: 4px solid var(--accent); `(뒤 공백 포함)를 지운다.
2. 다른 것은 바꾸지 않는다.

## 건드리지 말 것

`.board .tag`의 강조색, 공지 글 2줄 자르기, "더 보기" 버튼, 공지 내용·스크립트.

## 확인

1. `CLAUDE.md`의 스크립트 문법 검사.
2. 관리자 모드에서 공지를 하나 올리고 첫 화면을 밝은·어두운 화면에서 본다: 왼쪽 띠가 없고, 왼쪽 위 "공지" 표시가 강조색으로 보이며, 상자 모서리가 다른 상자처럼 고르게 둥근지 본다.
3. 공지가 3줄 이상일 때 "더 보기/접기"가 그대로 동작하는지 본다.
