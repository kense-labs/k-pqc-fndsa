import std;
import pqc_fndsa from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let ns: i64[4] = [256, 512, 1024, 2048];
    var idx: i64 = 0;
    for ni in 0..4 {
        let n = ns[ni];
        let valid_n = n == 512 || n == 1024;
        for amp in 1..4 {
            for tamper in 0..4 {
                let res = pqc_fndsa::make_test_case(n, idx + 3, amp, tamper);
                let exp = valid_n && tamper == 0;
                let post = if exp {
                    res.rc == 0 && res.norm_sq <= res.bound_sq
                } else if !valid_n {
                    res.rc == 1 && res.norm_sq == 0
                } else {
                    res.rc == 2 && res.norm_sq > res.bound_sq
                };
                law(idx, exp, res.ok, post);
                idx += 1;
            }
        }
    }
}
