# 资源使用统计接口草案

建议导入名为 `proc_usage`。以下为讨论用伪签名，未承诺 K ABI。

```text
usage_delta(before: UsageSnap, after: UsageSnap, out: UsageDelta&) -> i64
total_cpu_us(snap: UsageSnap) -> i64
cpu_permille(delta: UsageDelta, wall_us: i64) -> i64
peak_rss_kb(a: UsageSnap, b: UsageSnap) -> i64
accumulate_delta(acc: UsageDelta&, step: UsageDelta)
exceeds_rss_kb(snap: UsageSnap, limit_kb: i64) -> bool
usage_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 进程描述与事件，首个夹具使用「为资源使用统计构造最小有效进程描述与事件，调用 usage_delta。对照组覆盖正常退出和超时子进程」 |
| 成功 | 返回进程状态快照，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。禁止重复回收或泄漏描述符 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
