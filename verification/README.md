# 有限域契约验证

- 实现提交 `abd11bb5bd1fba51f18737dfe643db8d6875e6fc`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为InfluxDB 时序点写入引擎，强制时间戳位于保留策略窗口 [now-retention, now] 内，超窗点整批拒绝并保留请求号。
- [独立判据及枚举](model.k) 生成 48 个观察值，期望为真的有 12 个，为假的有 36 个。
- 输入边界为当前时间 now=10、保留时长 2..4、点时间戳 5..12 共 48 组时序点写入。
- 契约文件 SHA-256 为 `da8a88864e4c431036c28ce492a190632b92e38d0c4c5b6cce8a08f07a769ace`。

## 结果

```text
states: 95 generated, 48 distinct, 0 left on queue, depth 2
actions (times enabled): Done=47 Evaluate=47
VERDICT: PASS
states: 97 generated, 49 distinct, 0 left on queue, depth 2
actions (times enabled): Done=48 Evaluate=48
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `        if !db_influx_core::in_retention(ts[i], now, db.retention) {` 改为 `        if db_influx_core::in_retention(ts[i], now, db.retention) {` 后，第 1 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
