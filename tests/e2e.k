import std;
import pqc_fndsa from "..";

fn main() {
    // 01. Valid FN-DSA-512 and FN-DSA-1024 NTRU compact verifications
    let r512 = pqc_fndsa::make_test_case(512, 7, 4, 0);
    assert(r512.ok && r512.rc == 0 && r512.norm_sq <= r512.bound_sq && r512.sig_max_bytes == 666);
    let r1024 = pqc_fndsa::make_test_case(1024, 19, 5, 0);
    assert(r1024.ok && r1024.rc == 0 && r1024.norm_sq <= r1024.bound_sq && r1024.sig_max_bytes == 1280);

    // 02. Tampered challenge c or signature s2 blows up L2 norm and fails verification
    let tc = pqc_fndsa::make_test_case(512, 7, 4, 1);
    assert(!tc.ok && tc.rc == 2 && tc.norm_sq > tc.bound_sq);
    assert(pqc_fndsa::fndsa_diagnostic(tc.rc) == "L2 norm bound exceeded: ||s1||^2 + ||s2||^2 > beta^2");

    let ts = pqc_fndsa::make_test_case(1024, 19, 5, 2);
    assert(!ts.ok && ts.rc == 2);

    // 03. Invalid degree N rejected; isolated replay deterministic
    let bad = pqc_fndsa::make_test_case(256, 1, 2, 0);
    assert(!bad.ok && bad.rc == 1);
    assert(pqc_fndsa::fndsa_diagnostic(bad.rc) == "unsupported FN-DSA degree N (must be 512 or 1024)");
    let r512_b = pqc_fndsa::make_test_case(512, 7, 4, 0);
    assert(r512_b.ok && r512_b.norm_sq == r512.norm_sq);
    let t3 = pqc_fndsa::make_test_case(512, 7, 4, 3);
    assert(!t3.ok && t3.rc == 2);
    assert(pqc_fndsa::fndsa_diagnostic(3) == "non-canonical polynomial coefficient outside [0, 12289)");
    assert(pqc_fndsa::fndsa_diagnostic(99) == "unknown fn-dsa error");
    print("E2E OK");
}
