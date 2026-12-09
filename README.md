# env-check-cli

一个命令行小工具:对比 `.env.example` 中声明的键与当前环境变量,任何必需键缺失时以退出码 1 退出。

## 使用方法

1. 复制 `.env.example` 为 `.env` 并导出所需变量,或直接导出环境变量:

   ```bash
   export DATABASE_URL=postgres://localhost:5432/db
   export API_KEY=your-api-key
   export PORT=3000
   export DEBUG=true
   ```

2. 运行检查脚本:

   ```bash
   ./check-env.sh
   ```

   也可以指定其他示例文件:

   ```bash
   ./check-env.sh path/to/.env.example
   ```

## 退出码

- `0`:所有必需键均已设置。
- `1`:存在缺失的必需键,缺失的键会以 `MISSING: <KEY>` 形式输出。
- `2`:找不到 `.env.example` 文件。

## 运行测试

```bash
./test.sh
```
