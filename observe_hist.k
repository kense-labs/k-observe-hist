namespace observe_hist;
import std;
struct Histogram {
    bounds: i64[32] = [0; 32], counts: i64[32] = [0; 32], n: i64 = 0,
    total:  i64     = 0, sum_us: i64 = 0, dropped: i64 = 0, last_ms: i64 = -1, closed: bool = false,
}
inline fn hist_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "invalid histogram"; } if rc == 2 { return "closed"; } if rc == 3 { return "invalid event"; } return "counter overflow";
}
inline fn configure(bounds: const i64[:], h: Histogram&) -> i64 {
    if bounds.len == 0 || bounds.len > 32 || (h.n != 0 && !h.closed) { return 1; }
    var fresh = Histogram { .. }; fresh.n = bounds.len;
    for i in bounds.len { if bounds[i] < 0 || (i > 0 && bounds[i] <= bounds[i - 1]) { return 1; } fresh.bounds[i] = bounds[i]; }
    h = fresh; return 0;
}
inline fn exponential(first_us: i64, count: i64, h: Histogram&) -> i64 {
    if first_us < 1 || count < 1 || count > 32 { return 1; }
    var b: i64[32] = [0; 32]; b[0] = first_us;
    for i in 1..count { if b[i - 1] > 4611686018427387903 { return 1; } b[i] = b[i - 1] * 2; }
    return configure(b[0..count], h);
}
fn observe_latency(h: Histogram&, stamp_ms: i64, elapsed_us: i64) -> i64 {
    if h.n < 1 || h.n > 32 || h.total < 0 || h.sum_us < 0 { return 1; } if h.closed { return 2; }
    let overflow = h.total == 9223372036854775807 || elapsed_us > 9223372036854775807 - h.sum_us;
    if stamp_ms < 0 || elapsed_us < 0 || overflow {
        if h.dropped < 9223372036854775807 { h.dropped += 1; }
        return if overflow { 4 } else { 3 };
    }
    for j in h.n { if elapsed_us <= h.bounds[j] { h.counts[j] += 1; } }
    h.total += 1; h.sum_us += elapsed_us; if stamp_ms > h.last_ms { h.last_ms = stamp_ms; } return 0;
}
inline fn close(h: Histogram&, final: Histogram&) -> bool {
    if h.n < 1 || h.closed { return false; } h.closed = true; final = h; return true;
}
