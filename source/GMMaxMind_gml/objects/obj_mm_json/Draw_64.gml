mm_draw_header("JSON and fields", "maxmind_lookup_json() gives every field of a record (any database type); maxmind_get_value() reads one by path.");

for (var _i = 0; _i < array_length(dbs); _i++)
{
    if (mm_ui_button(24 + _i * 248, 64, 240, 30, string_replace(dbs[_i], ".mmdb", ""), db_file == dbs[_i])) db_file = dbs[_i];
}
ip = mm_ui_field(24, 100, 300, "Address", ip, "json_ip");
path = mm_ui_field(340, 100, 520, "Path (keys and array indexes, separated by /)", path, "json_path");
for (var _i = 0; _i < array_length(paths); _i++)
{
    var _bx = 24 + (_i mod 4) * 310, _by = 164 + (_i div 4) * 30;
    if (mm_ui_button(_bx, _by, 300, 26, paths[_i], path == paths[_i])) { path = paths[_i]; global.mm_focus = ""; }
}

mm_ui_panel(24, 230, 1232, 60);
mm_ui_text(36, 238, "maxmind_get_value(db, \"" + ip + "\", \"" + path + "\")  ->  last_error_code " + mm_error_name(value_code), MM_COL_DIM);
draw_set_colour(value == "" ? MM_COL_BAD : MM_COL_OK);
draw_text_ext(36, 260, mm_fit(value == "" ? "\"\"  (" + value_message + ")" : mm_display(value), 1200), 18, 1200);

mm_ui_panel(24, 300, 1232, 380);
mm_ui_text(36, 308, "maxmind_lookup_json(db, \"" + ip + "\")  (" + string(string_length(json)) + " characters)", MM_COL_DIM);
draw_set_colour(MM_COL_TEXT);
// (spaces after the commas only so draw_text_ext can wrap it; non-ASCII shown as \uXXXX for the built-in font)
var _shown = string_replace_all(mm_display(json), ",", ", ");
if (string_length(_shown) > 2100) _shown = string_copy(_shown, 1, 2100) + " ...";
draw_text_ext(36, 332, _shown, 18, 1206);
