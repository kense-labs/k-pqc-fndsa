namespace pqc_fndsa_core;

import std;

let Q: i64 = 12289;

// Lazy Barrett reduction for Q = 12289 (0 branches, 0 divs)
inline fn red_q(x: i64) -> i64 {
    return x - ((x * 5591947) >> 36) * 12289;
}

// Exact Barrett reduction for Q = 12289: floor(2^36 / 12289) = 5591947
inline fn mod_q(x_in: i64) -> i64 {
    var r = x_in - ((x_in * 5591947) >> 36) * 12289;
    r -= if r >= 12289 { 12289 } else { 0 };
    r += if r < 0 { 12289 } else { 0 };
    return r;
}

inline fn center_q(x: i64) -> i64 {
    let r = mod_q(x);
    return if r > 6144 { r - 12289 } else { r };
}

// Fully unrolled lazy-Barrett 16-point negacyclic NTT over Z_12289[X]/(X^16 + 1)
inline fn ntt_fwd(src: i64[16]) -> i64[16] {
    var f = src;
    for j in 0..8 {
        let t = red_q(1479 * f[j + 8]); let u = f[j];
        f[j + 8] = u - t; f[j] = u + t;
    }
    for j in 0..4 {
        let t0 = red_q(8246 * f[j + 4]);  let u0 = f[j];     f[j + 4] = u0 - t0; f[j] = u0 + t0;
        let t1 = red_q(5146 * f[j + 12]); let u1 = f[j + 8]; f[j + 12] = u1 - t1; f[j + 8] = u1 + t1;
    }
    for j in 0..2 {
        let t0 = red_q(4134 * f[j + 2]);   let u0 = f[j];      f[j + 2] = u0 - t0; f[j] = u0 + t0;
        let t1 = red_q(6553 * f[j + 6]);   let u1 = f[j + 4];  f[j + 6] = u1 - t1; f[j + 4] = u1 + t1;
        let t2 = red_q(11567 * f[j + 10]); let u2 = f[j + 8];  f[j + 10] = u2 - t2; f[j + 8] = u2 + t2;
        let t3 = red_q(1305 * f[j + 14]); let u3 = f[j + 12]; f[j + 14] = u3 - t3; f[j + 12] = u3 + t3;
    }
    var t: i64 = 0; var u: i64 = 0;
    t = red_q(5860 * f[1]);   u = f[0];  f[1] = u - t; f[0] = u + t;
    t = red_q(3195 * f[3]);   u = f[2];  f[3] = u - t; f[2] = u + t;
    t = red_q(1212 * f[5]);   u = f[4];  f[5] = u - t; f[4] = u + t;
    t = red_q(10643 * f[7]);  u = f[6];  f[7] = u - t; f[6] = u + t;
    t = red_q(3621 * f[9]);   u = f[8];  f[9] = u - t; f[8] = u + t;
    t = red_q(9744 * f[11]); u = f[10]; f[11] = u - t; f[10] = u + t;
    t = red_q(8785 * f[13]); u = f[12]; f[13] = u - t; f[12] = u + t;
    t = red_q(3542 * f[15]); u = f[14]; f[15] = u - t; f[14] = u + t;
    return f;
}

inline fn ntt_inv(src: i64[16]) -> i64[16] {
    var f = src;
    var u: i64 = 0; var v: i64 = 0;
    u = f[0];  v = f[1];  f[0] = u + v; f[1] = red_q(8747 * (u - v));
    u = f[2];  v = f[3];  f[2] = u + v; f[3] = red_q(3504 * (u - v));
    u = f[4];  v = f[5];  f[4] = u + v; f[5] = red_q(2545 * (u - v));
    u = f[6];  v = f[7];  f[6] = u + v; f[7] = red_q(8668 * (u - v));
    u = f[8];  v = f[9];  f[8] = u + v; f[9] = red_q(1646 * (u - v));
    u = f[10]; v = f[11]; f[10] = u + v; f[11] = red_q(11077 * (u - v));
    u = f[12]; v = f[13]; f[12] = u + v; f[13] = red_q(9094 * (u - v));
    u = f[14]; v = f[15]; f[14] = u + v; f[15] = red_q(6429 * (u - v));
    for j in 0..2 {
        let u0 = f[j];      let v0 = f[j + 2];  f[j] = u0 + v0; f[j + 2] = red_q(10984 * (u0 - v0));
        let u1 = f[j + 4];  let v1 = f[j + 6];  f[j + 4] = u1 + v1; f[j + 6] = red_q(722 * (u1 - v1));
        let u2 = f[j + 8];  let v2 = f[j + 10]; f[j + 8] = u2 + v2; f[j + 10] = red_q(5736 * (u2 - v2));
        let u3 = f[j + 12]; let v3 = f[j + 14]; f[j + 12] = u3 + v3; f[j + 14] = red_q(8155 * (u3 - v3));
    }
    for j in 0..4 {
        let u0 = f[j];     let v0 = f[j + 4];  f[j] = u0 + v0; f[j + 4] = red_q(7143 * (u0 - v0));
        let u1 = f[j + 8]; let v1 = f[j + 12]; f[j + 8] = u1 + v1; f[j + 12] = red_q(4043 * (u1 - v1));
    }
    for j in 0..8 {
        let u0 = f[j]; let v0 = f[j + 8];
        f[j] = mod_q((u0 + v0) * 11521);
        f[j + 8] = mod_q((u0 - v0) * 5284);
    }
    return f;
}

inline fn poly_mul_ntru(a: i64[16], b: i64[16]) -> i64[16] {
    let fa = ntt_fwd(a);
    let fb = ntt_fwd(b);
    var fc: i64[16] = [0; 16];
    for i in 0..16 { fc[i] = red_q(fa[i] * fb[i]); }
    return ntt_inv(fc);
}

inline fn poly_add_ntru(a: i64[16], b: i64[16]) -> i64[16] {
    var r: i64[16] = [0; 16];
    for i in 0..16 {
        let s = a[i] + b[i];
        r[i] = if s >= 12289 { s - 12289 } else { s };
    }
    return r;
}

inline fn poly_sub_ntru(a: i64[16], b: i64[16]) -> i64[16] {
    var r: i64[16] = [0; 16];
    for i in 0..16 {
        let d = a[i] - b[i];
        r[i] = if d < 0 { d + 12289 } else { d };
    }
    return r;
}

inline fn l2_norm_sq(a: i64[16], b: i64[16]) -> i64 {
    var sum: i64 = 0;
    for i in 0..16 {
        let ca = if a[i] > 6144 { a[i] - 12289 } else { a[i] };
        let cb = center_q(b[i]);
        sum += ca * ca + cb * cb;
    }
    return sum;
}

inline fn gen_pub_h(seed: i64) -> i64[16] {
    var h:  i64[16] = [0; 16];
    var st: u64     = ((seed as u64) + 1) * 6364136223846793005;
    for i in 0..16 {
        st = st * 6364136223846793005 + 1442695040888963407;
        let x = st >> 24;
        // 40-bit x mod 12289: 2^20 mod 12289 = 4011
        let t = ((x >> 20) * 4011 + (x & 1048575)) as i64;
        h[i] = mod_q(t);
    }
    return h;
}

inline fn gen_short(seed: i64, dom: i64, amp: i64) -> i64[16] {
    var p:  i64[16] = [0; 16];
    var st: u64     = ((seed as u64) * 2862933555777941757) ^ ((dom as u64) * 0x9e3779b97f4a7c15);
    let span: u64 = (2 * amp + 1) as u64;
    for i in 0..16 {
        st = st * 6364136223846793005 + 1;
        let v = ((st >> 32) % span) as i64 - amp;
        p[i] = if v < 0 { v + 12289 } else { v };
    }
    return p;
}
