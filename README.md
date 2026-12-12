# k-fs-atomic

K 语言的原子文件替换库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

对普通文件或新路径调用标准库原子替换，限制写入字节数并拒绝末级链接。未模拟断电、权限切换或并发路径替换。

## 使用

```k
import fs_atomic from "kense-labs/k-fs-atomic@main";
```

[实际接口](fs_atomic.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为0 至 15 字节与 8 个预算组合，检查落盘值。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
