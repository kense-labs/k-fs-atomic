# 原子文件替换接口草案

建议导入名为 `fs_atomic`。以下为讨论用伪签名，未承诺 K ABI。

```text
replace_file(path, data, limit) -> bool
replace_mode(path, data, limit, mode, preserve) -> bool
replace_if_changed(path, data, limit) -> bool
replace_with_backup(path, data, backup_path, limit) -> bool
stage_path_for(path, suffix) -> u8[>..]
atomic_diagnostic(path, data, limit) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 根路径与文件项，首个夹具使用「为原子文件替换构造最小有效根路径与文件项，调用 replace_file。对照组覆盖临时目录、空文件与链接」 |
| 成功 | 返回文件操作结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。权限不足不遗留半写入文件 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

## POSIX 权限

replace_mode(path, data, limit, mode, preserve) 在受信目录中以同目录临时文件准备内容并改名，布尔返回值表示是否发布成功。mode 是 0 至 511 的整数，384 对应 0600，420 对应 0644。preserve 为真且目标存在时采用旧文件的低九位权限。末级符号链接及非普通文件被拒绝。调用方串行写入。未承诺保留所有者、ACL、扩展属性及特殊权限位。
