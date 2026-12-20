import std;
import web_form from "..";

fn main() {
    // 01: decode form and extract target key
    var val: u8[>..] = [];
    let r1 = web_form::parse_form("user=roy+lin&role=admin%2B1", 4, "user", val);
    assert(r1.ok && r1.field_count == 2 && r1.found_target && val[..] == "roy lin");

    // 02: diagnostics for field cap, invalid % escape, empty key
    var keep = str("old");
    let e1 = web_form::parse_form("a=1&b=2&c=3", 2, "a", keep);
    assert(!e1.ok && e1.rc == 2 && web_form::form_diagnostic(e1.rc) == "form_field_limit_exceeded" && keep[..] == "old");
    let e2 = web_form::parse_form("a=%2", 4, "a", keep);
    assert(!e2.ok && e2.rc == 3 && web_form::form_diagnostic(e2.rc) == "invalid_urlencoded_escape");
    let e3 = web_form::parse_form("=1", 4, "a", keep);
    assert(!e3.ok && e3.rc == 4 && web_form::form_diagnostic(e3.rc) == "empty_form_key");

    // 03: isolated replay
    let r2 = web_form::parse_form("user=roy+lin&role=admin%2B1", 4, "role", val);
    assert(r2.ok && r2.found_target && val[..] == "admin+1");
    print("E2E OK");
}
