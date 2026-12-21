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

inline fn total_cpu_us(snap: UsageSnap) -> i64 {
    return snap.user_us + snap.sys_us;
}

inline fn cpu_permille(delta: UsageDelta, wall_us: i64) -> i64 {
    if wall_us <= 0 || delta.total_cpu_us < 0 { return -1; }
    return (delta.total_cpu_us * 1000) / wall_us;
}

inline fn peak_rss_kb(a: UsageSnap, b: UsageSnap) -> i64 {
    return if a.rss_kb >= b.rss_kb { a.rss_kb } else { b.rss_kb };
}

inline fn accumulate_delta(acc: UsageDelta&, step: UsageDelta) {
    acc.user_us += step.user_us;
    acc.sys_us += step.sys_us;
    acc.total_cpu_us += step.total_cpu_us;
    acc.rss_delta_kb += step.rss_delta_kb;
}

inline fn exceeds_rss_kb(snap: UsageSnap, limit_kb: i64) -> bool {
    return limit_kb >= 0 && snap.rss_kb > limit_kb;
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
