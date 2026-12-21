import std;
import proc_usage from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    let u_vals: i64[3] = [80, 100, 130];
    let s_vals: i64[3] = [30, 50, 70];
    let r_vals: i64[2] = [500, 1500];
    let b = proc_usage::UsageSnap { user_us: 100, sys_us: 50, rss_kb: 1000 };
    for ui in 3 {
        for si in 3 {
            for ri in 2 {
                let a = proc_usage::UsageSnap { user_us: u_vals[ui], sys_us: s_vals[si], rss_kb: r_vals[ri] };
                let want = a.user_us >= b.user_us && a.sys_us >= b.sys_us;
                var d = proc_usage::UsageDelta { .. };
                let rc = proc_usage::usage_delta(b, a, d);
                var ok = true;
                if want {
                    if rc != 0 || d.total_cpu_us != (a.user_us - b.user_us) + (a.sys_us - b.sys_us) || d.rss_delta_kb != a.rss_kb - b.rss_kb { ok = false; }
                } else {
                    if rc == 0 || d.total_cpu_us != 0 { ok = false; }
                }
                law(k, want, rc == 0, ok);
                k += 1;
            }
        }
    }
    let a = proc_usage::UsageSnap { user_us: 250, sys_us: 100, rss_kb: 1600 };
    var d = proc_usage::UsageDelta { .. };
    let rc = proc_usage::usage_delta(b, a, d);
    var acc = proc_usage::UsageDelta { .. };
    proc_usage::accumulate_delta(acc, d);
    law(k, true, rc == 0 && proc_usage::total_cpu_us(a) == 350, proc_usage::cpu_permille(acc, 1000) == 200 && proc_usage::peak_rss_kb(b, a) == 1600 && proc_usage::exceeds_rss_kb(a, 1500)); k += 1;
}
