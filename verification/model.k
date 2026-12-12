import std;
import observe_hist from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var n = 0; let bounds = [1, 3, 7]; let counts = [0, 0, 0];
    for a in 10 { for b in 10 { for mode in 3 {
        var h = observe_hist::Histogram { .. }; let init = observe_hist::configure(bounds, h);
        let first = observe_hist::observe_latency(h, 5, a);
        if mode == 2 { var snap = observe_hist::Histogram { .. }; let closed = observe_hist::close(h, snap); }
        let rc = observe_hist::observe_latency(h, if mode == 1 { -1 } else { 4 }, b - 1);
        let ok = mode == 0 && b > 0;
        var post = init == 0 && first == 0 && h.total == (if ok { 2 } else { 1 }) && h.sum_us == (if ok { a + b - 1 } else { a }) && h.last_ms == 5 && h.dropped == (if !ok && mode != 2 { 1 } else { 0 });
        for j in 3 {
            let expected = (if a < bounds[j] + 1 { 1 } else { 0 }) + (if ok && b < bounds[j] + 2 { 1 } else { 0 });
            post = post && h.counts[j] == expected;
        }
        law(n, ok, rc == 0, post); n += 1;
    } } }
}
