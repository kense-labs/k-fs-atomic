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
}
