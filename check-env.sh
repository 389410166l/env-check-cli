#!/usr/bin/env bash
# check-env.sh: 对比 .env.example 中的键与当前环境变量,缺失则退出码 1
set -u

EXAMPLE_FILE="${1:-.env.example}"

if [[ ! -f "$EXAMPLE_FILE" ]]; then
  echo "Error: 找不到示例文件 '$EXAMPLE_FILE'" >&2
  exit 2
fi

missing=0
while IFS= read -r line || [[ -n "$line" ]]; do
  # 跳过空行和注释
  [[ -z "${line// }" ]] && continue
  [[ "$line" =~ ^[[:space:]]*# ]] && continue
  key="${line%%=*}"
  key="$(echo "$key" | tr -d '[:space:]')"
  [[ -z "$key" ]] && continue
  if [[ -z "${!key+x}" ]]; then
    echo "MISSING: $key"
    missing=1
  fi
done < "$EXAMPLE_FILE"

if [[ $missing -eq 1 ]]; then
  echo "环境变量检查失败:存在缺失的必需键。" >&2
  exit 1
fi

echo "环境变量检查通过:所有必需键均已设置。"
exit 0
