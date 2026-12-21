namespace fs_atomic;

import std;
import os;

inline fn atomic_diagnostic(path: const u8[:], data: const u8[:], limit: i64) -> const u8[:] {
    if path.len == 0 || contains(path, 0) { return "invalid path"; }
    if data.len > limit { return "byte limit exceeded"; }
    if stat_kind(path, false) > 1 { return "not a regular file"; }
    return "";
}

inline fn replace_file(path: const u8[:], data: const u8[:], limit: i64) -> bool {
    if atomic_diagnostic(path, data, limit).len != 0 { return false; }
    return write_file_atomic(path, data);
}

inline fn stage_path_for(path: const u8[:], suffix: const u8[:]) -> u8[>..] {
    var out: u8[>..] = [];
    if path.len == 0 || suffix.len == 0 || contains(path, 0) || contains(suffix, 0) {
        return out;
    }
    out.append(path);
    out.push('.');
    out.append(suffix);
    return out;
}

inline fn replace_if_changed(path: const u8[:], data: const u8[:], limit: i64) -> bool {
    if atomic_diagnostic(path, data, limit).len != 0 { return false; }
    if stat_kind(path, false) == 1 && stat_size(path, false) == data.len {
        var existing: u8[>..] = [];
        if read_file(path, existing) && existing[..] == data {
            return true;
        }
    }
    return write_file_atomic(path, data);
}

inline fn replace_with_backup(path: const u8[:], data: const u8[:], backup_path: const u8[:], limit: i64) -> bool {
    if atomic_diagnostic(path, data, limit).len != 0 { return false; }
    if backup_path.len == 0 || contains(backup_path, 0) || stat_kind(backup_path, false) > 1 {
        return false;
    }
    if stat_kind(path, false) == 1 {
        var prev: u8[>..] = [];
        if !read_file(path, prev) { return false; }
        if !write_file_atomic(backup_path, prev) { return false; }
    }
    return write_file_atomic(path, data);
}

// POSIX, trusted parent, serialized writers. Apply the requested mode before
// publishing. K's atomic writer copies permissions from its existing target.
inline fn replace_mode(path: const u8[:], data: const u8[:], limit: i64, mode: i64, preserve: bool) -> bool {
    if mode < 0 || mode > 511 || atomic_diagnostic(path, data, limit).len != 0 { return false; }
    var selected = mode;
    if preserve && stat_kind(path, false) == 1 {
        let old = stat_mode(path, false);
        if old < 0 { return false; }
        selected = (old as i64) & 511;
    }
    var nonce: u8[16] = [0; 16];
    if !random_bytes(nonce) { return false; }
    let hex = "0123456789abcdef";
    var stage: u8[>..] = [];
    stage.append(path);
    stage.append(".stage-");
    for b in nonce {
        stage.push(hex[(b >> 4) & 15]);
        stage.push(hex[b & 15]);
    }
    if stat_kind(stage, false) != 0 || !write_file(stage, data) { return false; }
    var published = false;
    defer { if !published { delete_file(stage); } }
    if !chmod(stage, selected as i32) { return false; }
    if stat_mode(stage, false) != selected || stat_kind(path, false) > 1 { return false; }
    published = rename_file(stage, path);
    return published;
}
