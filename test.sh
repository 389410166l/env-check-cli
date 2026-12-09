#!/usr/bin/env bash
# test.sh: check-env.sh 的单元测试(对比 .env 与 .env.example)
set -u

cd "$(dirname "$0")"
SCRIPT="$(pwd)/check-env.sh"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
fail=0

run_case() {
  local desc="$1" expect_code="$2" env_content="$3" extra_env="${4:-}"; shift 4
  local code output
  printf '%s\n' "$env_content" > "$WORK/.env"
  printf 'DATABASE_URL\nAPI_KEY\nPORT\nDEBUG\n' > "$WORK/.env.example"
  if [[ -n "$extra_env" ]]; then
    output="$(cd "$WORK" && env $extra_env "$SCRIPT" 2>&1)"
  else
    output="$(cd "$WORK" && "$SCRIPT" 2>&1)"
  fi
  code=$?
  if [[ $code -eq $expect_code ]]; then
    echo "  PASS"
  else
    echo "  FAIL: $desc 期望退出码 $expect_code,实际 $code"
    echo "  输出: $output"
    fail=1
  fi
  LAST_OUTPUT="$output"
}

echo "测试 1:.env 包含全部键,应通过(退出码 0)"
run_case "全部键已设置" 0 'DATABASE_URL=postgres://localhost/db
API_KEY=secret
PORT=3000
DEBUG=true'

echo "测试 2:.env 缺少 API_KEY,应失败(退出码 1)"
run_case "缺少 API_KEY" 1 'DATABASE_URL=postgres://localhost/db
PORT=3000
DEBUG=true'
if echo "$LAST_OUTPUT" | grep -q "MISSING: API_KEY"; then
  echo "  PASS(MISSING: API_KEY)"
else
  echo "  FAIL: 未输出 MISSING: API_KEY"
  fail=1
fi

echo "测试 3:键不在 .env 但已导出为环境变量,应通过(退出码 0)"
run_case "环境变量回退" 0 'DATABASE_URL=postgres://localhost/db
PORT=3000
DEBUG=true' "API_KEY=from-env"

echo "测试 4:.env 为空文件,应失败(退出码 1)"
run_case "空 .env" 1 ''

echo "测试 5:注释与空行、export 前缀应被正确处理"
printf '# 注释\n\nexport DATABASE_URL=x\nAPI_KEY=y\nPORT=3000\nDEBUG=true\n' > "$WORK/.env"
printf '# 示例\n\nDATABASE_URL\n# 注释键\nAPI_KEY\nPORT\nDEBUG\n' > "$WORK/.env.example"
if (cd "$WORK" && "$SCRIPT" >/dev/null 2>&1); then
  echo "  PASS"
else
  echo "  FAIL: 注释/空行/export 处理错误"
  fail=1
fi

echo "测试 6:显式指定两个文件路径"
if "$SCRIPT" "$WORK/.env" "$WORK/.env.example" >/dev/null 2>&1; then
  echo "  PASS"
else
  echo "  FAIL: 显式路径调用失败"
  fail=1
fi

echo "测试 7:示例文件不存在,应退出码 2"
"$SCRIPT" "$WORK/.env" "$WORK/nope.example" >/dev/null 2>&1
code=$?
if [[ $code -eq 2 ]]; then
  echo "  PASS"
else
  echo "  FAIL: 期望退出码 2,实际 $code"
  fail=1
fi

if [[ $fail -eq 0 ]]; then
  echo "全部测试通过。"
  exit 0
else
  echo "存在失败的测试。" >&2
  exit 1
fi
