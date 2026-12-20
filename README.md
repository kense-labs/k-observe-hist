# k-observe-hist

K0828 · 延迟直方图 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按微秒累计直方图，支持至多 32 个递增上界和二倍指数桶。记录毫秒时间戳最大值、总和、总数和拒绝数，关闭时交付独立快照。仅单写者，同步内存统计，不提供网络队列或持久化。

## 架构与安装

公开接口与实现位于 [`observe_hist.k`](observe_hist.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import observe_hist;`：

```sh
k add kense-labs/k-observe-hist --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](observe_hist.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：两次观测各十档，正常、非法时间和已关闭三种状态，核对每桶累计值、总和、拒绝计数和最后时间。另测一万次写入、溢出、重复关闭和 k3s 两种指数边界。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
