# env-check-cli

一个命令行小工具:对比 `.env` 与 `.env.example`,报告缺失的必需环境变量;存在缺失时以非零退出码退出。

## 使用方法

1. 复制 `.env.example` 为 `.env`,填入实际值:

   ```bash
   cp .env.example .env
   ```

2. 运行检查脚本:

   ```bash
   ./check-env.sh
   ```

   缺失的键会以 `MISSING: <KEY>` 形式逐行输出。

### 指定文件

```bash
# 对比 .env 与指定的示例文件
./check-env.sh path/to/.env.example

# 对比指定的两个文件
./check-env.sh path/to/.env path/to/.env.example
```

### 键的判定规则

某个键满足以下任一条件即视为已设置:

- 出现在 `.env` 文件中(`KEY=value` 或 `export KEY=value`);
- 已导出为当前 shell 的环境变量。

空行、`#` 注释以及键名两侧的空白会被忽略。

## 退出码

- `0`:所有必需键均已设置。
- `1`:存在缺失的必需键,缺失的键以 `MISSING: <KEY>` 输出。
- `2`:找不到 `.env.example` 文件,或参数用法错误。

## 运行测试

```bash
./test.sh
```
