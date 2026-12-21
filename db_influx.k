namespace db_influx;

import std;
import .internal.db_influx_core;

struct TsBucket {
    retention: i64 = 10,
    points:    i64 = 0,
    field_sum: i64 = 0,
}

struct WriteReply {
    ok:       bool = false,
    rc:       i64  = 0,
    req_id:   i64  = 0,
    accepted: i64  = 0,
}

inline fn influx_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid request or empty point batch"; }
    return "timestamp outside retention policy window";
}

inline fn write_points(db: TsBucket&, req_id: i64, now: i64, ts: const i64[:], vals: const i64[:], count: i64) -> WriteReply {
    if req_id <= 0 || count <= 0 || count > ts.len || count > vals.len || db.retention <= 0 {
        return WriteReply { ok: false, rc: 1, req_id: req_id, accepted: 0 };
    }
    var sum: i64 = 0;
    for i in 0..count {
        if !db_influx_core::in_retention(ts[i], now, db.retention) {
            return WriteReply { ok: false, rc: 2, req_id: req_id, accepted: 0 };
        }
        sum += vals[i];
    }
    db.points += count;
    db.field_sum += sum;
    return WriteReply { ok: true, rc: 0, req_id: req_id, accepted: count };
}
