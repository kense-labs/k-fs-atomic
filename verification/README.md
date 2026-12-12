# 有限域契约验证

- 实现提交 `0a930aba50894fd98bea117e3629f0c193cdaf0b`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为普通文件字节预算和原子替换，拒绝末级链接。新增 POSIX 模式选择，支持保留旧文件的九位权限或显式指定新权限。
- [独立判据及枚举](model.k) 生成 192 个观察值，期望为真的有 60 个，为假的有 132 个。
- 输入边界为128 个长度和预算组合，加 64 种权限、预算、目标存在与保留策略组合，核对文件内容、权限和失败保留。端到端覆盖目录、链接和非 root 用户写入受限目录。假设受信父目录与串行写入，未证明断电、任意路径竞态或进程被杀后的临时文件清理。
- 契约文件 SHA-256 为 `371dbfda061f06098d52563b5aac6a792315d48f570f46f954f4541d20427588`。

## 结果

```text
states: 383 generated, 192 distinct, 0 left on queue, depth 2
actions (times enabled): Done=191 Evaluate=191
VERDICT: PASS
states: 385 generated, 193 distinct, 0 left on queue, depth 2
actions (times enabled): Done=192 Evaluate=192
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if preserve && stat_kind(path, false) == 1` 改为 `if stat_kind(path, false) == 1` 后，第 141 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
