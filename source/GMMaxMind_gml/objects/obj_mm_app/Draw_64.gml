// Footer: version, open databases, the last error
var _w = display_get_gui_width(), _h = display_get_gui_height();
draw_set_colour(c_black);
draw_set_alpha(0.6);
draw_rectangle(0, _h - 30, _w, _h, false);
draw_set_alpha(1);
if (global.mm_ok) mm_ui_text(12, _h - 25, maxmind_get_version() + "  |  open databases: " + string(maxmind_open_count()), MM_COL_DIM);
if (global.mm_last_message != "") mm_ui_text(_w - 12, _h - 25, global.mm_last_message, MM_COL_BAD, fa_right);
