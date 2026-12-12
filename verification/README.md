# 有限域契约验证

- 实现提交 `51e1f0e9232785179f2975aba66ab8ecb3d21471`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按微秒累计直方图，支持至多 32 个递增上界和二倍指数桶。记录毫秒时间戳最大值、总和、总数和拒绝数，关闭时交付独立快照。仅单写者，同步内存统计，不提供网络队列或持久化。
- [独立判据及枚举](model.k) 生成 300 个观察值，期望为真的有 90 个，为假的有 210 个。
- 输入边界为两次观测各十档，正常、非法时间和已关闭三种状态，核对每桶累计值、总和、拒绝计数和最后时间。另测一万次写入、溢出、重复关闭和 k3s 两种指数边界。
- 契约文件 SHA-256 为 `c4bcbfb7733be282f6b3025cb1cedb32d54f16dd39b9570b8711aed4f4dbda42`。

## 结果

```text
states: 599 generated, 300 distinct, 0 left on queue, depth 2
actions (times enabled): Done=299 Evaluate=299
VERDICT: PASS
states: 601 generated, 301 distinct, 0 left on queue, depth 2
actions (times enabled): Done=300 Evaluate=300
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `elapsed_us <= h.bounds[j]` 改为 `elapsed_us < h.bounds[j]` 后，第 6 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
