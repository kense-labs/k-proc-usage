namespace proc_usage_core;
import std;

inline fn valid_snap(u: i64, s: i64, rss: i64) -> bool {
    return u >= 0 && s >= 0 && rss >= 0;
}
