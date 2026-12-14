mm_draw_header("Errors", "> 0 is a handle, < 0 a MaxMindError. Text functions return \"\" and set maxmind_last_error_code(); structs carry .error.");
mm_ui_panel(24, 70, 1232, 36 + array_length(rows) * 40);
mm_ui_text(36, 78, "call", MM_COL_DIM);
mm_ui_text(450, 78, "returns", MM_COL_DIM);
mm_ui_text(610, 78, "last_error_code", MM_COL_DIM);
mm_ui_text(790, 78, "last_error", MM_COL_DIM);
var _y = 104;
for (var _i = 0; _i < array_length(rows); _i++)
{
    var _r = rows[_i];
    mm_ui_text(36, _y, _r[0], MM_COL_TEXT);
    mm_ui_text(450, _y, _r[1], MM_COL_ACCENT);
    mm_ui_text(610, _y, _r[2], _r[2] == "Ok" ? MM_COL_OK : MM_COL_BAD);
    draw_set_colour(MM_COL_DIM);
    draw_text_ext(790, _y, _r[3], 16, 456);
    _y += 40;
}
