import std;
import kv_memcached from "..";

fn main() {
    var mc = kv_memcached::SlabCache { .. };
    assert(kv_memcached::set_item(mc, 1, 10, 5) == 1);
    assert(kv_memcached::set_item(mc, 2, 20, 0) == 2);
    let ks: i64[2] = [1, 2];
    let r1 = kv_memcached::get_multi(mc, ks[..], 2, 3);
    assert(r1.ok && r1.hits == 2 && r1.hit_mask == 3 && r1.sum_vals == 30);

    let r2 = kv_memcached::get_multi(mc, ks[..], 2, 5);
    assert(r2.ok && r2.hits == 1 && r2.hit_mask == 2 && r2.sum_vals == 20);

    let bad = kv_memcached::get_multi(mc, ks[..], 0, 1);
    assert(!bad.ok && bad.rc == 1);
    assert(kv_memcached::memcached_diagnostic(bad.rc) == "invalid multi-get batch size");
    print("E2E OK");
}
