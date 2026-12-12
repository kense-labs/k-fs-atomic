# k-fs-atomic

K0102 · 原子文件替换 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

普通文件字节预算和原子替换，拒绝末级链接。新增 POSIX 模式选择，支持保留旧文件的九位权限或显式指定新权限。

## 使用与验证

在消费项目运行 `k add kense-labs/k-fs-atomic` 和 `k lock`，然后在源码中使用 `import fs_atomic;`。

[实现](fs_atomic.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

128 个长度和预算组合，加 64 种权限、预算、目标存在与保留策略组合，核对文件内容、权限和失败保留。端到端覆盖目录、链接和非 root 用户写入受限目录。假设受信父目录与串行写入，未证明断电、任意路径竞态或进程被杀后的临时文件清理。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
