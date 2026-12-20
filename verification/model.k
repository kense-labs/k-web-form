import std;
import web_form from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let bodies = ["", "a=1", "a=1&b=2", "a=1&b=2&c=3", "a=%ZZ", "=x"];
    let cnts = [0, 1, 2, 3, -1, -1];
    for bi in 6 {
        for mf in 1..5 {
            var out = str("keep");
            let r = web_form::parse_form(bodies[bi], mf, "a", out);
            let exp = cnts[bi] >= 0 && cnts[bi] <= mf;
            let post = if exp {
                r.rc == 0 && r.field_count == cnts[bi]
            } else {
                r.rc != 0 && out[..] == "keep"
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
