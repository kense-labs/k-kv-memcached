namespace kv_memcached_core;

import std;

inline fn is_expired(exp_ts: i64, now: i64) -> bool {
    return exp_ts > 0 && now >= exp_ts;
}
