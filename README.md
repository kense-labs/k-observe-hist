# k-observe-hist

K0828 · 延迟直方图 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按微秒累计直方图，支持至多 32 个递增上界和二倍指数桶。记录毫秒时间戳最大值、总和、总数和拒绝数，关闭时交付独立快照。仅单写者，同步内存统计，不提供网络队列或持久化。

## 使用与验证

在消费项目运行 `k add kense-labs/k-observe-hist` 和 `k lock`，然后在源码中使用 `import observe_hist;`。

[实现](observe_hist.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

两次观测各十档，正常、非法时间和已关闭三种状态，核对每桶累计值、总和、拒绝计数和最后时间。另测一万次写入、溢出、重复关闭和 k3s 两种指数边界。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
