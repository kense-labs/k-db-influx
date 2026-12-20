namespace db_influx_core;

import std;

fn in_retention(ts: i64, now: i64, retention: i64) -> bool {
    return ts >= (now - retention) && ts <= now;
}
