import std;
import db_influx from "..";

fn main() {
    var b = db_influx::TsBucket { retention: 5, .. };
    let ts: i64[2] = [8, 10];
    let vs: i64[2] = [3, 7];
    let r = db_influx::write_points(b, 55, 10, ts[..], vs[..], 2);
    assert(r.ok && r.accepted == 2 && b.points == 2 && b.field_sum == 10);

    let old_ts: i64[1] = [2];
    let bad = db_influx::write_points(b, 56, 10, old_ts[..], vs[..], 1);
    assert(!bad.ok && bad.rc == 2 && bad.req_id == 56 && b.points == 2);
    assert(db_influx::influx_diagnostic(bad.rc) == "timestamp outside retention policy window");
    print("E2E OK");
}
