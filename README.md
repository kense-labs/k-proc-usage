# k-proc-usage

K0140 · 资源使用统计 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

进程资源统计差分计算器，校验用户态与内核态 CPU 计时单调递增及非负内存驻留集，计算总 CPU 增量与可正可负的 RSS 变化量。

## 架构与安装

根门面 [`proc_usage.k`](proc_usage.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import proc_usage;`：

```sh
k add kense-labs/k-proc-usage --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](proc_usage.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：枚举 user_us、sys_us 递增/回退与 RSS 增减组合，验证单调性拒绝与 total_cpu_us == d_user + d_sys 恒等式。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
