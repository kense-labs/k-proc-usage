import std;
import proc_usage from "..";

fn main() {
    let s1 = proc_usage::UsageSnap { user_us: 100, sys_us: 40, rss_kb: 2048 };
    let s2 = proc_usage::UsageSnap { user_us: 250, sys_us: 90, rss_kb: 1536 };
    var d = proc_usage::UsageDelta { .. };
    // 01: valid delta including negative RSS delta (memory freed)
    assert(proc_usage::usage_delta(s1, s2, d) == 0 && d.user_us == 150 && d.sys_us == 50 && d.total_cpu_us == 200 && d.rss_delta_kb == -512);

    // 02: sys_us regression rejected
    let s_bad = proc_usage::UsageSnap { user_us: 200, sys_us: 30, rss_kb: 2048 };
    let rc_reg = proc_usage::usage_delta(s1, s_bad, d);
    assert(rc_reg == 2 && proc_usage::usage_diagnostic(rc_reg) == "cpu usage counter regressed");

    // 03: identical snapshot yields 0 delta
    assert(proc_usage::usage_delta(s1, s1, d) == 0 && d.total_cpu_us == 0 && d.rss_delta_kb == 0);
    print("E2E OK");
}
