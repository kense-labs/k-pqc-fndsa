namespace pqc_fndsa_core;

import std;

let Q: i64 = 12289;

fn mod_q(x: i64) -> i64 {
    var r = x % Q;
    if r < 0 { r += Q; }
    return r;
}

fn center_q(x: i64) -> i64 {
    let r = mod_q(x);
    if r > Q / 2 { return r - Q; }
    return r;
}

fn poly_mul_ntru(a: i64[16], b: i64[16]) -> i64[16] {
    var r: i64[16] = [0; 16];
    for i in 0..16 {
        for j in 0..16 {
            let p = a[i] * b[j];
            if i + j < 16 {
                r[i + j] = mod_q(r[i + j] + p);
            } else {
                r[i + j - 16] = mod_q(r[i + j - 16] - p);
            }
        }
    }
    return r;
}

fn poly_add_ntru(a: i64[16], b: i64[16]) -> i64[16] {
    var r: i64[16] = [0; 16];
    for i in 0..16 { r[i] = mod_q(a[i] + b[i]); }
    return r;
}

fn poly_sub_ntru(a: i64[16], b: i64[16]) -> i64[16] {
    var r: i64[16] = [0; 16];
    for i in 0..16 { r[i] = mod_q(a[i] - b[i]); }
    return r;
}

fn l2_norm_sq(a: i64[16], b: i64[16]) -> i64 {
    var sum: i64 = 0;
    for i in 0..16 {
        let ca = center_q(a[i]);
        let cb = center_q(b[i]);
        sum += ca * ca + cb * cb;
    }
    return sum;
}

fn gen_pub_h(seed: i64) -> i64[16] {
    var h:  i64[16] = [0; 16];
    var st: u64     = ((seed as u64) + 1) * 6364136223846793005;
    for i in 0..16 {
        st = st * 6364136223846793005 + 1442695040888963407;
        h[i] = ((st >> 24) % (Q as u64)) as i64;
    }
    return h;
}

fn gen_short(seed: i64, dom: i64, amp: i64) -> i64[16] {
    var p:  i64[16] = [0; 16];
    var st: u64     = ((seed as u64) * 2862933555777941757) ^ ((dom as u64) * 0x9e3779b97f4a7c15);
    let span = 2 * amp + 1;
    for i in 0..16 {
        st = st * 6364136223846793005 + 1;
        let v = ((st >> 32) % (span as u64)) as i64 - amp;
        p[i] = mod_q(v);
    }
    return p;
}
