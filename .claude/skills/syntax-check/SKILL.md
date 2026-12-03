---
name: syntax-check
description: index.html 앱 스크립트의 자바스크립트 문법을 node --check로 검사한다. index.html을 고친 뒤, 커밋 전에, 또는 사용자가 문법 검사를 부탁할 때 쓴다.
---

# 스크립트 문법 검사

프로젝트 루트에서 실행한다.

```sh
python .claude/skills/syntax-check/check.py index.html
```

- 속성이 없는 마지막 `<script>`(앱 전체 IIFE)를 임시 파일로 꺼내 `node --check`로 검사한다. 임시 파일은 끝나면 지운다.
- 통과하면 `문법 검사 통과`와 줄 수가 나온다.
- 오류가 나면 스크립트가 index.html의 몇 번째 줄부터 시작하는지 같이 나온다. 오류 줄 번호에 그 시작 줄을 더하면 index.html의 실제 줄이다. 그 줄을 열어 고치고 다시 검사한다.
- 문법 검사만 한다. 동작 확인은 `/screen-test`로 한다.
