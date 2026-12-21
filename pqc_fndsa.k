namespace pqc_fndsa;

import std;
import .internal.pqc_fndsa_core;

struct FnDsaParams {
    n:             i64  = 0,
    q:             i64  = 12289,
    beta_sq_full:  i64  = 0,
    beta_sq_ring:  i64  = 0,
    sig_max_bytes: i64  = 0,
    valid:         bool = false,
}

struct FnVerifyResult {
    ok:            bool = false,
    rc:            i64  = 0,
    norm_sq:       i64  = 0,
    bound_sq:      i64  = 0,
    sig_max_bytes: i64  = 0,
}

fn fndsa_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "unsupported FN-DSA degree N (must be 512 or 1024)"; }
    if rc == 2 { return "L2 norm bound exceeded: ||s1||^2 + ||s2||^2 > beta^2"; }
    if rc == 3 { return "non-canonical polynomial coefficient outside [0, 12289)"; }
    return "unknown fn-dsa error";
}

inline fn params_for(n: i64) -> FnDsaParams {
    if n == 512 {
        return FnDsaParams { n: 512, q: 12289, beta_sq_full: 34034726, beta_sq_ring: 1600, sig_max_bytes: 666, valid: true };
    }
    if n == 1024 {
        return FnDsaParams { n: 1024, q: 12289, beta_sq_full: 70265242, beta_sq_ring: 2400, sig_max_bytes: 1280, valid: true };
    }
    return FnDsaParams { .. };
}

// Verify NTRU compact signature: compute s1 = c - s2*h mod 12289 and check ||s1||^2 + ||s2||^2 <= bound
inline fn verify_compact(n: i64, h: i64[16], c: i64[16], s2: i64[16]) -> FnVerifyResult {
    let prm = params_for(n);
    if !prm.valid {
        return FnVerifyResult { ok: false, rc: 1, .. };
    }
    for i in 0..16 {
        if h[i] < 0 || h[i] >= pqc_fndsa_core::Q || c[i] < 0 || c[i] >= pqc_fndsa_core::Q {
            return FnVerifyResult { ok: false, rc: 3, bound_sq: prm.beta_sq_ring, sig_max_bytes: prm.sig_max_bytes, .. };
        }
    }
    let s2h = pqc_fndsa_core::poly_mul_ntru(s2, h);
    let s1 = pqc_fndsa_core::poly_sub_ntru(c, s2h);
    let norm_sq = pqc_fndsa_core::l2_norm_sq(s1, s2);
    let max_norm_sq = prm.beta_sq_ring;
    if norm_sq > max_norm_sq {
        return FnVerifyResult { ok: false, rc: 2, norm_sq: norm_sq, bound_sq: max_norm_sq, sig_max_bytes: prm.sig_max_bytes };
    }
    return FnVerifyResult { ok: true, rc: 0, norm_sq: norm_sq, bound_sq: max_norm_sq, sig_max_bytes: prm.sig_max_bytes };
}

// Helper to construct a valid short NTRU trapdoor signature pair (h, c, s2) where s1 + s2*h = c mod 12289
inline fn make_test_case(n: i64, seed: i64, amp: i64, tamper_mode: i64) -> FnVerifyResult {
    let h = pqc_fndsa_core::gen_pub_h(seed);
    let s1 = pqc_fndsa_core::gen_short(seed, 17, amp);
    var s2 = pqc_fndsa_core::gen_short(seed, 31, amp);
    var c = pqc_fndsa_core::poly_add_ntru(s1, pqc_fndsa_core::poly_mul_ntru(s2, h));
    if tamper_mode == 1 {
        c[0] = pqc_fndsa_core::mod_q(c[0] + 500);
    } else if tamper_mode == 2 {
        s2[1] = pqc_fndsa_core::mod_q(s2[1] + 200);
    } else if tamper_mode == 3 {
        // Inflate s1 via c so ||s1||^2 exceeds bound deterministically
        c[2] = pqc_fndsa_core::mod_q(c[2] + 80);
    }
    return verify_compact(n, h, c, s2);
}
