import std;
import fs_atomic from "..";
import os;

fn main() {
    let path = str("fixture-", random_seed());

    assert(fs_atomic::replace_file(path, "", 0));
    let link = str(path, "-link"); assert(symlink(path, link));
    assert(!fs_atomic::replace_file(link, "bad", 4) && stat_size(path, false) == 0);
    assert(fs_atomic::replace_file(path, "new", 3) && stat_size(link, true) == 3);
    assert(fs_atomic::replace_if_changed(path, "new", 3));
    assert(fs_atomic::replace_if_changed(path, "upd", 3));
    let bak = str(path, ".bak");
    assert(fs_atomic::replace_with_backup(path, "v2", bak, 4));
    var bak_data: u8[>..] = [];
    assert(read_file(bak, bak_data) && bak_data[..] == "upd");
    assert(fs_atomic::stage_path_for("/tmp/a", "tmp") == "/tmp/a.tmp");
    assert(fs_atomic::stage_path_for("", "tmp") == "");
    assert(delete_file(bak) && delete_file(link) && delete_file(path));
    let dir = str("atomic-", random_seed());
    assert(make_dir(dir));
    let file = str(dir, "/name"); let alias = str(dir, "/alias");
    assert(fs_atomic::replace_mode(file, "node", 4, 384, false) && stat_mode(file, false) == 384);
    assert(fs_atomic::replace_mode(file, "other", 5, 420, true) && stat_mode(file, false) == 384);
    assert(symlink(file, alias) && !fs_atomic::replace_mode(alias, "bad", 3, 420, false));
    assert(delete_file(alias) && !fs_atomic::replace_mode(dir, "", 0, 420, false));
    if getuid() != 0 {
        assert(chmod(dir, 320));
        let failed = !fs_atomic::replace_mode(file, "lost", 4, 420, false);
        assert(chmod(dir, 448) && failed);
    }
    var old = str(""); assert(read_file(file, old) && old[..] == "other" && stat_mode(file, false) == 384);
    assert(fs_atomic::replace_mode(file, "", 0, 420, false) && stat_mode(file, false) == 420 && stat_size(file, false) == 0);
    assert(delete_file(file) && delete_dir(dir));
    print("E2E OK");
}
