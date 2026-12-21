namespace web_form;
import std;
import .internal.web_form_core;

struct FormResult {
    ok:           bool = false,
    rc:           i64  = 0,
    field_count:  i64  = 0,
    found_target: bool = false,
}

inline fn form_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_max_fields"; }
    if rc == 2 { return "form_field_limit_exceeded"; }
    if rc == 3 { return "invalid_urlencoded_escape"; }
    if rc == 4 { return "empty_form_key"; }
    return "unknown_form_error";
}

fn parse_form(
    body:       const u8[:],
    max_fields: i64,
    lookup_key: const u8[:],
    val_out:    u8[>..]&,
) -> FormResult {
    if max_fields < 1 || max_fields > 64 {
        return FormResult { ok: false, rc: 1, .. };
    }
    if body.len == 0 {
        val_out.clear();
        return FormResult { ok: true, rc: 0, field_count: 0, found_target: false };
    }
    var fields: i64 = 0;
    var found = false;
    var target_val: u8[>..] = [];
    var start:      i64     = 0;

    for i in 0..body.len + 1 {
        if i == body.len || body[i] == 38 {
            let seg = web_form_core::_k_sub(body[..], start, i);
            if seg.len > 0 {
                if fields >= max_fields {
                    return FormResult { ok: false, rc: 2, .. };
                }
                var eq: i64 = -1;
                for j in seg.len { if seg[j] == 61 { eq = j; break; } }
                let rk = if eq >= 0 { seg[..eq] } else { seg };
                let rv = if eq >= 0 { seg[eq + 1..] } else { "" };
                if rk.len == 0 {
                    return FormResult { ok: false, rc: 4, .. };
                }
                var dk: u8[>..] = [];
                var dv: u8[>..] = [];
                if !web_form_core::url_decode(rk, dk) || !web_form_core::url_decode(rv, dv) {
                    return FormResult { ok: false, rc: 3, .. };
                }
                if lookup_key.len > 0 && dk[..] == lookup_key {
                    target_val.clear();
                    target_val.append(dv[..]);
                    found = true;
                }
                fields += 1;
            }
            start = i + 1;
        }
    }
    val_out.clear();
    if found { val_out.append(target_val[..]); }
    return FormResult { ok: true, rc: 0, field_count: fields, found_target: found };
}
