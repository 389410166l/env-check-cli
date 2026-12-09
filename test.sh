#!/usr/bin/env bash
# test.sh: 验证 check-env.sh 的通过与缺失两种情况
set -u

cd "$(dirname "$0")"
fail=0

echo "测试 1:所有键已设置,应通过(退出码 0)"
if DATABASE_URL=x API_KEY=y PORT=3000 DEBUG=true ./check-env.sh >/dev/null 2>&1; then
  echo "  PASS"
else
  echo "  FAIL: 期望退出码 0"
  fail=1
fi

echo "测试 2:缺少 API_KEY,应失败(退出码 1)"
DATABASE_URL=x PORT=3000 DEBUG=true ./check-env.sh >/dev/null 2>&1
code=$?
if [[ $code -eq 1 ]]; then
  echo "  PASS"
else
  echo "  FAIL: 期望退出码 1,实际 $code"
  fail=1
fi

echo "测试 3:缺失键应输出 MISSING 提示"
output="$(DATABASE_URL=x PORT=3000 DEBUG=true ./check-env.sh 2>/dev/null)"
if echo "$output" | grep -q "MISSING: API_KEY"; then
  echo "  PASS"
else
  echo "  FAIL: 未输出 MISSING: API_KEY"
  fail=1
fi

if [[ $fail -eq 0 ]]; then
  echo "全部测试通过。"
  exit 0
else
  echo "存在失败的测试。" >&2
  exit 1
fi
