import std;
import kv_memcached from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var mc = kv_memcached::SlabCache { .. };
    kv_memcached::set_item(mc, 1, 7, 2);
    kv_memcached::set_item(mc, 2, 11, 4);
    var idx: i64 = 0;
    for now in 0..5 {
        for cnt in 0..3 {
            for k0 in 1..4 {
                let ks: i64[2] = [k0, 2];
                var hits:  i64 = 0;
                var total: i64 = 0;
                if cnt >= 1 {
                    if k0 == 1 && now < 2 { hits += 1; total += 7; }
                    else if k0 == 2 && now < 4 { hits += 1; total += 11; }
                }
                if cnt >= 2 && now < 4 { hits += 1; total += 11; }
                let exp = cnt > 0 && hits > 0;
                let r = kv_memcached::get_multi(mc, ks[..], cnt, now);
                let post = if exp { r.rc == 0 && r.hits == hits && r.sum_vals == total } else { r.rc > 0 && r.hits == 0 };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
