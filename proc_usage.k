namespace proc_usage;
import std;
import .internal.proc_usage_core;

struct UsageSnap {
    user_us: i64 = 0,
    sys_us:  i64 = 0,
    rss_kb:  i64 = 0,
}

struct UsageDelta {
    user_us:      i64 = 0,
    sys_us:       i64 = 0,
    total_cpu_us: i64 = 0,
    rss_delta_kb: i64 = 0,
}

inline fn usage_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "negative usage counter"; }
    return "cpu usage counter regressed";
}

inline fn usage_delta(before: UsageSnap, after: UsageSnap, out: UsageDelta&) -> i64 {
    out = UsageDelta { .. };
    if !proc_usage_core::valid_snap(before.user_us, before.sys_us, before.rss_kb) || !proc_usage_core::valid_snap(after.user_us, after.sys_us, after.rss_kb) {
        return 1;
    }
    if after.user_us < before.user_us || after.sys_us < before.sys_us {
        return 2;
    }
    let du = after.user_us - before.user_us;
    let ds = after.sys_us - before.sys_us;
    out = UsageDelta {
        user_us:      du,
        sys_us:       ds,
        total_cpu_us: du + ds,
        rss_delta_kb: after.rss_kb - before.rss_kb,
    };
    return 0;
}
