namespace fs_atomic;

import std;
import os;

fn atomic_diagnostic(path: const u8[:], data: const u8[:], limit: i64) -> const u8[:] {
    if path.len == 0 || contains(path, 0) { return "invalid path"; }
    if data.len > limit { return "byte limit exceeded"; }
    if stat_kind(path, false) > 1 { return "not a regular file"; }
    return "";
}
fn replace_file(path: const u8[:], data: const u8[:], limit: i64) -> bool {
    if atomic_diagnostic(path, data, limit).len != 0 { return false; }
    return write_file_atomic(path, data);
}
