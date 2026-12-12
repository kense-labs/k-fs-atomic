import std;
import fs_atomic from "..";
import os;

fn main() {
    let path = str("fixture-", random_seed());

    assert(fs_atomic::replace_file(path, "", 0));
    let link = str(path, "-link"); assert(symlink(path, link));
    assert(!fs_atomic::replace_file(link, "bad", 4) && stat_size(path, false) == 0);
    assert(fs_atomic::replace_file(path, "new", 3) && stat_size(link, true) == 3);
    assert(delete_file(link) && delete_file(path));
    print("E2E OK");
}
