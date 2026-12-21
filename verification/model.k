import std;
import fs_atomic from "..";
import os;

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let path = str("fixture-", random_seed());

    for i in 128 {
        assert(write_file(path, "original"));
        let msg = "abcdefghijklmnop"[..i % 16];
        let ok = fs_atomic::replace_file(path, msg, i / 16);
        var data: u8[>..] = [];
        let read = read_file(path, data);
        law(i, i % 16 <= i / 16, ok, read && (if ok { data[..] == msg } else { data[..] == "original" }));
    }
    assert(delete_file(path));
    let modes = [-1, 384, 416, 420, 448, 493, 511, 512];
    for i in 64 {
        let present = i % 2 != 0; let preserve = (i / 2) % 2 != 0;
        let limit = if (i / 4) % 2 == 0 { 2 } else { 3 };
        let mode = modes[i / 8];
        if present { assert(write_file(path, "old") && chmod(path, 400)); }
        let ok = fs_atomic::replace_mode(path, "new", limit, mode, preserve);
        let expected = i / 8 >= 1 && i / 8 <= 6 && limit == 3;
        var post = stat_kind(path, false) == 0;
        if present || expected {
            var data = str("");
            let wanted = if !expected || (preserve && present) { 400 } else { mode };
            post = read_file(path, data) && data[..] == (if expected { "new" } else { "old" }) && stat_mode(path, false) == wanted;
        }
        law(128 + i, expected, ok, post);
        if stat_kind(path, false) == 1 { assert(delete_file(path)); }
    }
    let bak = str(path, ".bak");
    assert(write_file(path, "same"));
    let ok_same = fs_atomic::replace_if_changed(path, "same", 8);
    let ok_bak = fs_atomic::replace_with_backup(path, "next", bak, 8);
    var cur: u8[>..] = [];
    var prev: u8[>..] = [];
    let stg = fs_atomic::stage_path_for("/a/b", "tmp");
    law(192, true, ok_same && ok_bak, read_file(path, cur) && cur[..] == "next" && read_file(bak, prev) && prev[..] == "same" && stg == "/a/b.tmp");
    assert(delete_file(path) && delete_file(bak));
}
