import std;
import db_influx from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for ret in 2..5 {
        for t0 in 5..13 {
            for cnt in 0..2 {
                var b = db_influx::TsBucket { retention: ret, .. };
                let ts: i64[1] = [t0];
                let vs: i64[1] = [9];
                let exp = cnt > 0 && t0 >= (10 - ret) && t0 <= 10;
                let r = db_influx::write_points(b, 12, 10, ts[..], vs[..], cnt);
                let post = if exp {
                    r.rc == 0 && r.req_id == 12 && b.points == 1 && b.field_sum == 9
                } else {
                    r.rc > 0 && r.req_id == 12 && b.points == 0 && b.field_sum == 0
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
