#!/usr/bin/env bash
# check-env.sh: 对比 .env 与 .env.example,报告缺失的必需键;存在缺失时以非零退出码退出
# 用法:
#   ./check-env.sh                              # 对比当前目录的 .env 与 .env.example
#   ./check-env.sh <示例文件>                    # 对比 .env 与指定的示例文件
#   ./check-env.sh <env文件> <示例文件>           # 对比指定的两个文件
# 某个键只要出现在 .env 文件中,或已导出为环境变量,即视为已设置。
set -u

ENV_FILE=".env"
EXAMPLE_FILE=".env.example"

case $# in
  0) ;;
  1) EXAMPLE_FILE="$1" ;;
  2) ENV_FILE="$1"; EXAMPLE_FILE="$2" ;;
  *)
    echo "用法: ./check-env.sh [env文件] [示例文件]" >&2
    exit 2
    ;;
esac

if [[ ! -f "$EXAMPLE_FILE" ]]; then
  echo "Error: 找不到示例文件 '$EXAMPLE_FILE'" >&2
  exit 2
fi

# 判断某键是否已出现在 env 文件中(支持 KEY=... 与 export KEY=...)
env_has_key() {
  local key="$1" file="$2"
  [[ -f "$file" ]] || return 1
  grep -Eq "^[[:space:]]*(export[[:space:]]+)?${key}=" "$file"
}

missing=0
while IFS= read -r line || [[ -n "$line" ]]; do
  line="${line%$'\r'}"
  # 跳过空行和注释
  [[ -z "${line//[[:space:]]/}" ]] && continue
  [[ "$line" =~ ^[[:space:]]*# ]] && continue
  # 提取键名:去掉可选的 export 前缀与首尾空白
  key="${line%%=*}"
  key="$(printf '%s' "$key" | sed -E 's/^[[:space:]]*(export[[:space:]]+)?//; s/[[:space:]]+$//')"
  [[ -z "$key" ]] && continue
  if ! env_has_key "$key" "$ENV_FILE" && [[ -z "${!key+x}" ]]; then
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
