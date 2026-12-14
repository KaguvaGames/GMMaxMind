mm_draw_header("Look up addresses", "maxmind_lookup(db, ip, lang) returns a MaxMindResult struct. The test databases only know a few addresses: try the buttons.");

ip = mm_ui_field(24, 70, 360, "Address (click and type)", ip, "lookup_ip");
var _bx = 400, _by = 92;
for (var _i = 0; _i < array_length(presets); _i++)
{
    if (mm_ui_button(_bx, _by, 200, 32, presets[_i][0], ip == presets[_i][1])) { ip = presets[_i][1]; global.mm_focus = ""; }
    _bx += 210;
    if (_bx > 1100) { _bx = 400; _by += 40; }
}
mm_ui_text(24, 136, "Language:", MM_COL_DIM);
mm_ui_text(24, 690 - 24, "Names in other languages are UTF-8; this demo's built-in font is ASCII only, so it shows them as \\uXXXX.", MM_COL_DIM);
for (var _i = 0; _i < array_length(langs); _i++)
{
    if (mm_ui_button(24 + 100 + _i * 34, 132, 30, 26, string_copy(langs[_i], 1, 2), lang == langs[_i])) lang = langs[_i];
}

var _x = 24;
for (var _i = 0; _i < array_length(results); _i++)
{
    var _r = results[_i][1];
    mm_ui_panel(_x, 180, 404, 474);
    mm_ui_text(_x + 12, 190, results[_i][0], MM_COL_ACCENT);
    mm_ui_text(_x + 12, 212, _r.found ? "found" : mm_error_name(_r.error), _r.found ? MM_COL_OK : MM_COL_BAD);
    var _rows = mm_result_rows(_r, results[_i][2]);
    var _y = 244;
    for (var _j = 0; _j < array_length(_rows); _j++)
    {
        mm_ui_text(_x + 12, _y, _rows[_j][0], MM_COL_DIM);
        var _v = mm_display(_rows[_j][1]);
        if (_v == "") _v = "-";
        draw_set_colour(_v == "-" ? MM_COL_DIM : MM_COL_TEXT);
        draw_text_ext(_x + 120, _y, _v, 18, 272);
        _y += max(18, string_height_ext(_v, 18, 272)) + 12;
    }
    _x += 416;
}
