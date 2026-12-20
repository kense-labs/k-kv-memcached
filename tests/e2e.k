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
    // diagnostic coverage
    assert(kv_memcached::memcached_diagnostic(0) == "ok");
    assert(kv_memcached::memcached_diagnostic(1) == "invalid multi-get batch size");
    assert(kv_memcached::memcached_diagnostic(99) == "no live keys found");
    assert(kv_memcached::memcached_diagnostic(-1) == "no live keys found");
    // edge coverage
    let miss_ks: i64[1] = [9];
    let miss = kv_memcached::get_multi(mc, miss_ks[..], 1, 1);
    assert(!miss.ok && miss.rc == 2 && miss.hits == 0);
    print("E2E OK");
}
