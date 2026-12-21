import std;
import proc_usage from "..";

fn main() {
    let s1 = proc_usage::UsageSnap { user_us: 100, sys_us: 40, rss_kb: 2048 };
    let s2 = proc_usage::UsageSnap { user_us: 250, sys_us: 90, rss_kb: 1536 };
    assert(proc_usage::total_cpu_us(s1) == 140 && proc_usage::peak_rss_kb(s1, s2) == 2048);
    assert(proc_usage::exceeds_rss_kb(s1, 2000) && !proc_usage::exceeds_rss_kb(s2, 2000));
    var d = proc_usage::UsageDelta { .. };
    // 01: valid delta including negative RSS delta (memory freed)
    assert(proc_usage::usage_delta(s1, s2, d) == 0 && d.user_us == 150 && d.sys_us == 50 && d.total_cpu_us == 200 && d.rss_delta_kb == -512);
    assert(proc_usage::cpu_permille(d, 1000) == 200 && proc_usage::cpu_permille(d, 0) == -1);
    var acc = proc_usage::UsageDelta { .. };
    proc_usage::accumulate_delta(acc, d);
    proc_usage::accumulate_delta(acc, d);
    assert(acc.total_cpu_us == 400 && acc.rss_delta_kb == -1024);

    // 02: sys_us regression rejected
    let s_bad = proc_usage::UsageSnap { user_us: 200, sys_us: 30, rss_kb: 2048 };
    let rc_reg = proc_usage::usage_delta(s1, s_bad, d);
    assert(rc_reg == 2 && proc_usage::usage_diagnostic(rc_reg) == "cpu usage counter regressed");

    // 03: identical snapshot yields 0 delta
    assert(proc_usage::usage_delta(s1, s1, d) == 0 && d.total_cpu_us == 0 && d.rss_delta_kb == 0);

    // 04: negative usage counter diagnostic
    let s_neg = proc_usage::UsageSnap { user_us: -1, sys_us: 0, rss_kb: 0 };
    let rc_neg = proc_usage::usage_delta(s_neg, s1, d);
    assert(rc_neg == 1 && proc_usage::usage_diagnostic(rc_neg) == "negative usage counter");
    assert(proc_usage::usage_diagnostic(0) == "ok");
    print("E2E OK");
}
