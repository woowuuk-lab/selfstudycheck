"""index.html 안의 앱 스크립트(속성 없는 마지막 <script>)를 꺼내 node --check로 문법을 검사한다.

사용: python .claude/skills/syntax-check/check.py [index.html 경로]
통과하면 0, 문법 오류가 있으면 1을 돌려준다.
"""
import os
import subprocess
import sys
import tempfile

path = sys.argv[1] if len(sys.argv) > 1 else "index.html"
src = open(path, encoding="utf8").read()
parts = src.split("<script>")
if len(parts) < 2:
    print(f"{path}: 속성 없는 <script>를 찾지 못했습니다.")
    sys.exit(1)
code = parts[-1].split("</script>")[0]

fd, tmp = tempfile.mkstemp(suffix=".js")
try:
    with os.fdopen(fd, "w", encoding="utf8") as f:
        f.write(code)
    r = subprocess.run(["node", "--check", tmp], capture_output=True, text=True, encoding="utf8")
finally:
    os.remove(tmp)

if r.returncode == 0:
    print(f"문법 검사 통과: {path} ({code.count(chr(10)) + 1}줄)")
    sys.exit(0)

# 오류 줄 번호를 index.html 기준으로 바꿔 보여 준다.
offset = src[: src.rfind("<script>") + len("<script>")].count("\n")
print(f"문법 오류: {path} (스크립트는 {offset + 1}번째 줄부터 시작)")
print(r.stderr.replace(tmp, "스크립트"))
sys.exit(1)
