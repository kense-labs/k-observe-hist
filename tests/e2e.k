import std;
import observe_hist from "..";
fn main() {
    var h = observe_hist::Histogram { .. }; var snap = observe_hist::Histogram { .. };
    assert(observe_hist::exponential(1000, 15, h) == 0 && h.bounds[14] == 16384000);
    for j in 10000 { assert(observe_hist::observe_latency(h, j, (j % 4) * 1000) == 0); }
    assert(observe_hist::observe_latency(h, 1, -1) == 3 && h.dropped == 1);
    assert(observe_hist::observe_latency(h, 1, 9223372036854775807) == 4);
    assert(observe_hist::close(h, snap) && !observe_hist::close(h, snap));
    assert(snap.total == 10000 && snap.dropped == 2 && snap.counts[0] == 5000 && snap.counts[1] == 7500 && snap.counts[2] == 10000 && snap.sum_us == 15000000);
    assert(observe_hist::observe_latency(h, 10000, 1) == 2);
    let dup = [1, 1]; assert(observe_hist::configure(dup, h) == 1 && h.total == 10000);
    assert(observe_hist::exponential(8000, 15, h) == 0 && h.total == 0 && snap.total == 10000);
    assert(observe_hist::observe_latency(h, 3, 9000) == 0 && observe_hist::observe_latency(h, 2, 0) == 0 && h.last_ms == 3);
    print("E2E OK");
}
