# k-fs-atomic

K0102 · 原子文件替换 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

普通文件字节预算和原子替换，拒绝末级链接。新增 POSIX 模式选择，支持保留旧文件的九位权限或显式指定新权限。

## 架构与安装

公开接口与实现位于 [`fs_atomic.k`](fs_atomic.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import fs_atomic;`：

```sh
k add kense-labs/k-fs-atomic --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](fs_atomic.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：128 个长度和预算组合，加 64 种权限、预算、目标存在与保留策略组合，核对文件内容、权限和失败保留。端到端覆盖目录、链接和非 root 用户写入受限目录。假设受信父目录与串行写入，未证明断电、任意路径竞态或进程被杀后的临时文件清理。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
