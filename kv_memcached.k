namespace kv_memcached;

import std;
import .internal.kv_memcached_core;

struct SlabCache {
    present:  bool[16] = [false; 16],
    vals:     i64[16]  = [0; 16],
    exp:      i64[16]  = [0; 16],
    cas:      i64[16]  = [0; 16],
    next_cas: i64      = 1,
}

struct MultiReply {
    ok:       bool = false,
    rc:       i64  = 0,
    hits:     i64  = 0,
    hit_mask: i64  = 0,
    sum_vals: i64  = 0,
}

fn memcached_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid multi-get batch size"; }
    return "no live keys found";
}

fn set_item(mc: SlabCache&, key: i64, val: i64, exp_ts: i64) -> i64 {
    if key < 0 || key >= 16 { return 0; }
    mc.present[key] = true;
    mc.vals[key] = val;
    mc.exp[key] = exp_ts;
    let tok = mc.next_cas;
    mc.cas[key] = tok;
    mc.next_cas += 1;
    return tok;
}

fn get_multi(mc: SlabCache&, keys: const i64[:], count: i64, now: i64) -> MultiReply {
    if count <= 0 || count > 8 || count > keys.len || now < 0 {
        return MultiReply { ok: false, rc: 1, hits: 0, hit_mask: 0, sum_vals: 0 };
    }
    var hits:  i64 = 0;
    var mask:  i64 = 0;
    var total: i64 = 0;
    for i in 0..count {
        let slot = keys[i];
        let live = slot >= 0 && slot < 16 && mc.present[(slot) & 15];
        if live && !kv_memcached_core::is_expired(mc.exp[slot], now) {
            hits += 1;
            mask = mask | (1 << i);
            total += mc.vals[(slot) & 15];
        }
    }
    if hits == 0 {
        return MultiReply { ok: false, rc: 2, hits: 0, hit_mask: 0, sum_vals: 0 };
    }
    return MultiReply { ok: true, rc: 0, hits: hits, hit_mask: mask, sum_vals: total };
}
