var _w = display_get_gui_width();
mm_ui_text(_w / 2, 60, "GMMaxMind", MM_COL_ACCENT, fa_center);
mm_ui_text(_w / 2, 88, global.mm_ok ? maxmind_get_version() : "GMMaxMind is not running: see the message below", MM_COL_DIM, fa_center);
mm_ui_text(_w / 2, 112, "IP geolocation from MaxMind DB files (GeoLite2 / GeoIP2). This demo uses MaxMind's small test databases.", MM_COL_TEXT, fa_center);

var _y = 170;
for (var _i = 0; _i < array_length(pages); _i++)
{
    var _p = pages[_i];
    if (mm_ui_button(_w / 2 - 330, _y, 280, 52, string(_i + 1) + ".  " + _p[0]) && global.mm_ok) room_goto(_p[1]);
    draw_set_colour(MM_COL_DIM);
    draw_text_ext(_w / 2 - 30, _y + 4, _p[2], 20, 600);
    _y += 72;
}
mm_ui_text(_w / 2, _y + 20, "ESC quits.  libmaxminddb (c) MaxMind, Inc., Apache-2.0. Test databases (c) MaxMind, Inc., MIT / Apache-2.0.", MM_COL_DIM, fa_center);
mm_ui_text(_w / 2, _y + 44, "This extension is not made or endorsed by MaxMind. Real databases: see the README (GeoLite2 needs a free licence key).", MM_COL_DIM, fa_center);
