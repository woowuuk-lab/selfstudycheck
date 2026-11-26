# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

"2026 2학년 자습일지" — a self-study attendance log for grade 2, classes 1–8, periods 야자1/야자2. The whole app is one file, `index.html` (inline CSS + vanilla JS, no build, no dependencies). It runs as a **claude.ai Artifact**, not a standalone site. Product requirements are in `prd.md`. UI text is Korean.

- Published URL: https://claude.ai/artifact/V5bD1mgEQBY1R2tzGtKcUK
- Data lives in the artifact's shared `db` capability, so opening `index.html` locally in a browser shows the "저장소에 연결할 수 없습니다" notice and no data.

## Commands

- Syntax-check the inline script (no other lint/test exists):
  ```sh
  python -c "s=open('index.html',encoding='utf8').read(); open('/tmp/c.js','w',encoding='utf8').write(s.split('<script>')[1].split('</script>')[0])" && node --check /tmp/c.js
  ```
  (Use the session scratchpad instead of `/tmp` when one is provided.)
- Deploy: publish `index.html` with the Artifact tool, passing `url: https://claude.ai/artifact/V5bD1mgEQBY1R2tzGtKcUK` so the link is kept. Capabilities are `{db: {}, user: {}}`; omit `capabilities` on redeploys to keep them.
- Inspect or seed data: `ArtifactData` tool on the same URL (collections below).

## Architecture

The file follows the Artifact page contract: no `<html>/<head>/<body>` tags (the platform wraps it), `<title>` first, colors only as CSS tokens on `:root` with dark-mode overrides in the `prefers-color-scheme` block and `[data-theme="dark"]`.

The script is one IIFE:

- **State**: `S` holds server data (`students`, `leaves`, `recs[date][cls]`, per-date subscriptions). `ui` holds view state and unsaved drafts (`draft`/`dirty` for the check screen, `editDraft`/`editDirty` for the date·period editor).
- **Data loading** (`boot`): `claude.use('db')` and `claude.use('user')`. It subscribes once to the whole `students` and `leaves` collections. `records` is subscribed per date via `watchDate(date)` (`where('date','==',date)`), keeping at most 6 dates and always today. There is a 10 s offline timer. `user.can('data.write') === false` sets read-only mode, and so does an `invalid_argument` write rejection.
- **Rendering**: `render()` rebuilds `#app` (and the fixed `#bar` save bar) from scratch with the `h()` DOM helper. All user data goes through text nodes, never innerHTML. Snapshot callbacks call `scheduleRender()`, which waits while a text input is focused so typing isn't interrupted.
- **Routing**: hash-based. The views are `home`, `check`, `absent` and `edit` (tabs: `day` / `academy` / `students`), plus `leave`.
- **Status rule** (core logic, keep consistent across views): `effective(stu, date, p)` = the saved record mark, else `autoStatus` (외박 if the date falls in a leave range, then 학원 if the weekday and period match `student.academy`), else unchecked. Auto statuses are **never written** to `records`, so later changes to academy/leave settings apply to any cell without a saved mark.
- **Writes**: `saveMarks(date, cls, patch)` merges a patch into the current marks and `set`s the whole `records/{date}_c{cls}` doc. A null in the patch clears that cell. All writes go through `guarded()` for read-only checks, error toasts and permission downgrade. `academy` edits `update` the student doc directly.

## Data model (`db`)

| collection | doc id | fields |
|---|---|---|
| `students` | auto | `cls`, `no`, `name`, `academy: {days:[0-6, 0=일], periods:["p1","p2"]}` |
| `records` | `YYYY-MM-DD_c{cls}` | `date`, `cls`, `marks: {studentId: {p1?, p2?}}`, `updatedAt` |
| `leaves` | auto | `sid`, `from`, `to` (inclusive YYYY-MM-DD), `memo` |

Status values are the Korean strings `출석`, `결석`, `학원`, `외박`. The period keys `p1`/`p2` map to labels via `PERIODS`. Changing `CLASSES` or `PERIODS` changes the whole app, but existing records stay keyed by the old ids.

## Constraints

- The viewer sandbox has no `alert/confirm/prompt`, so destructive actions use the in-page two-click "정말 삭제" pattern (`ui.armed`).
- Writing shared data requires the viewer to have Contributor-or-higher access via the artifact's Share menu.
