# 有限域契约验证

- 实现提交 `5774ec1c2a1c8d15a84dc5daf5fe9bf6cfc143de`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为进程资源统计差分计算器，校验用户态与内核态 CPU 计时单调递增及非负内存驻留集，计算总 CPU 增量与可正可负的 RSS 变化量。
- [独立判据及枚举](model.k) 生成 18 个观察值，期望为真的有 8 个，为假的有 10 个。
- 输入边界为枚举 user_us、sys_us 递增/回退与 RSS 增减组合，验证单调性拒绝与 total_cpu_us == d_user + d_sys 恒等式。
- 契约文件 SHA-256 为 `d1c707fc0825a05384ec84692bed91957d346655d215129ee14e29cb58a61b96`。

## 结果

```text
states: 35 generated, 18 distinct, 0 left on queue, depth 2
actions (times enabled): Done=17 Evaluate=17
VERDICT: PASS
states: 37 generated, 19 distinct, 0 left on queue, depth 2
actions (times enabled): Done=18 Evaluate=18
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if after.user_us < before.user_us || after.sys_us < before.sys_us` 改为 `if after.user_us < before.user_us` 后，第 6 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
