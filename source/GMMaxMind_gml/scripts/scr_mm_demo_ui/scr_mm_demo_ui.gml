// GMMaxMind demo: small immediate-mode UI (Draw GUI only) and the demo's shared helpers.

#macro MM_COL_BG       make_colour_rgb(24, 26, 32)
#macro MM_COL_PANEL    make_colour_rgb(36, 40, 50)
#macro MM_COL_BTN      make_colour_rgb(52, 58, 72)
#macro MM_COL_BTN_HOT  make_colour_rgb(70, 80, 100)
#macro MM_COL_ACCENT   make_colour_rgb(90, 200, 160)
#macro MM_COL_TEXT     make_colour_rgb(230, 232, 238)
#macro MM_COL_DIM      make_colour_rgb(140, 146, 160)
#macro MM_COL_OK       make_colour_rgb(110, 220, 120)
#macro MM_COL_BAD      make_colour_rgb(255, 100, 90)

// The Autotest build configuration starts the self-test by itself (Android has no environment variables or arguments)
#macro MM_AUTOTEST_BUILD false
#macro Autotest:MM_AUTOTEST_BUILD true

// The bundled test databases (MaxMind's own test data: tiny, few addresses, fake-looking on purpose)
#macro MM_DB_CITY    "GeoIP2-City-Test.mmdb"
#macro MM_DB_COUNTRY "GeoIP2-Country-Test.mmdb"
#macro MM_DB_ASN     "GeoLite2-ASN-Test.mmdb"
#macro MM_DB_ISP     "GeoIP2-ISP-Test.mmdb"
#macro MM_DB_ANON    "GeoIP2-Anonymous-IP-Test.mmdb"
#macro MM_DB_DECODER "MaxMind-DB-test-decoder.mmdb"
#macro MM_DB_IPV4    "MaxMind-DB-test-ipv4-24.mmdb"

/// Full path of an included database, ready for maxmind_open().
/// Desktop / iOS: included files are real files under working_directory. Linux (and macOS) builds store them with
/// lower-case names; maxmind_open() finds them by their original name anyway.
/// Android: they live inside the APK, which native code cannot open, so the file is copied to the save folder once.
function mm_demo_path(_file)
{
    if (os_type == os_android)
    {
        var _dst = game_save_id + _file;
        if (!file_exists(_dst))
        {
            var _b = buffer_load(_file);
            if (_b < 0) return working_directory + _file;
            buffer_save(_b, _dst);
            buffer_delete(_b);
        }
        return _dst;
    }
    return working_directory + _file;
}

/// The demo keeps one handle per bundled database in global.mm_dbs (file name -> handle, 0 = closed).
/// Returns the handle, opening the file first if needed (0 when it failed: see the footer).
function mm_demo_db(_file)
{
    var _h = global.mm_dbs[$ _file] ?? 0;
    if (_h > 0 && maxmind_is_valid(_h)) return _h;
    _h = maxmind_open(mm_demo_path(_file));
    if (_h < 0)
    {
        global.mm_last_message = "maxmind_open(" + _file + ") failed: " + mm_error_name(_h) + ": " + maxmind_last_error();
        _h = 0;
    }
    global.mm_dbs[$ _file] = _h;
    return _h;
}

/// Closes one demo database
function mm_demo_close(_file)
{
    var _h = global.mm_dbs[$ _file] ?? 0;
    if (_h > 0) maxmind_close(_h);
    global.mm_dbs[$ _file] = 0;
}

/// MaxMindError value -> its name
function mm_error_name(_code)
{
    switch (_code)
    {
        case MaxMindError.Ok: return "Ok";
        case MaxMindError.InvalidHandle: return "InvalidHandle";
        case MaxMindError.InvalidArgument: return "InvalidArgument";
        case MaxMindError.FileOpenError: return "FileOpenError";
        case MaxMindError.InvalidDatabase: return "InvalidDatabase";
        case MaxMindError.InvalidAddress: return "InvalidAddress";
        case MaxMindError.NotFound: return "NotFound";
        case MaxMindError.PathNotFound: return "PathNotFound";
        case MaxMindError.IpVersionMismatch: return "IpVersionMismatch";
        case MaxMindError.LookupFailed: return "LookupFailed";
        case MaxMindError.OutOfMemory: return "OutOfMemory";
        case MaxMindError.TooManyOpen: return "TooManyOpen";
    }
    return (_code > 0) ? "handle " + string(_code) : "error " + string(_code);
}

/// Text for the demo's built-in font, which only has ASCII glyphs: other characters are shown as \uXXXX.
/// (The data is UTF-8; draw it with a font of your game that has the glyphs you need.)
function mm_display(_s)
{
    _s = string(_s);
    var _n = string_length(_s);
    var _ascii = true;
    for (var _i = 1; _i <= _n; _i++) if (ord(string_char_at(_s, _i)) > 126) { _ascii = false; break; }
    if (_ascii) return _s;
    var _b = buffer_create(_n * 2, buffer_grow, 1);
    for (var _i = 1; _i <= _n; _i++)
    {
        var _c = string_char_at(_s, _i);
        var _o = ord(_c);
        if (_o > 126) _c = "\\u" + string_lower(string_copy(string(ptr(_o)), string_length(string(ptr(_o))) - 3, 4));
        buffer_write(_b, buffer_text, _c);
    }
    buffer_write(_b, buffer_u8, 0);
    var _r = buffer_peek(_b, 0, buffer_string);
    buffer_delete(_b);
    return _r;
}

/// Cuts `_s` to fit `_w` pixels, with "..."
function mm_fit(_s, _w)
{
    if (string_width(_s) <= _w) return _s;
    var _n = string_length(_s);
    while (_n > 1 && string_width(string_copy(_s, 1, _n) + "...") > _w) _n--;
    return string_copy(_s, 1, _n) + "...";
}

function mm_ui_text(_x, _y, _text, _col = MM_COL_TEXT, _halign = fa_left)
{
    draw_set_halign(_halign);
    draw_set_valign(fa_top);
    draw_set_colour(_col);
    draw_text(_x, _y, _text);
    draw_set_halign(fa_left);
}

function mm_ui_panel(_x, _y, _w, _h)
{
    draw_set_colour(MM_COL_PANEL);
    draw_set_alpha(0.92);
    draw_rectangle(_x, _y, _x + _w, _y + _h, false);
    draw_set_alpha(1);
}

/// A button; returns true on the frame it is clicked. `_on` draws it highlighted (a selected option).
function mm_ui_button(_x, _y, _w, _h, _label, _on = false)
{
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _hot = point_in_rectangle(_mx, _my, _x, _y, _x + _w, _y + _h);
    draw_set_colour(_on ? MM_COL_ACCENT : (_hot ? MM_COL_BTN_HOT : MM_COL_BTN));
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 8, 8, false);
    mm_ui_text(_x + _w / 2, _y + (_h - string_height("A")) / 2, _label, _on ? c_black : MM_COL_TEXT, fa_center);
    return _hot && mouse_check_button_pressed(mb_left);
}

/// A one-line text field fed by keyboard_string while it has the focus (click it). Returns the text.
function mm_ui_field(_x, _y, _w, _label, _text, _id)
{
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _hot = point_in_rectangle(_mx, _my, _x, _y + 22, _x + _w, _y + 54);
    if (mouse_check_button_pressed(mb_left))
    {
        if (_hot) { global.mm_focus = _id; keyboard_string = _text; }
        else if (global.mm_focus == _id) global.mm_focus = "";
    }
    var _focused = global.mm_focus == _id;
    if (_focused) _text = string_copy(keyboard_string, 1, 200);
    mm_ui_text(_x, _y, _label, MM_COL_DIM);
    draw_set_colour(_focused ? MM_COL_BTN_HOT : MM_COL_BTN);
    draw_rectangle(_x, _y + 22, _x + _w, _y + 54, false);
    if (_focused) { draw_set_colour(MM_COL_ACCENT); draw_rectangle(_x, _y + 22, _x + _w, _y + 54, true); }
    var _caret = (_focused && (current_time div 500) mod 2 == 0) ? "|" : "";
    mm_ui_text(_x + 8, _y + 28, _text + _caret, MM_COL_TEXT);
    return _text;
}

/// Label / value rows; returns the y after the last row. `_rows`: array of [label, value].
function mm_ui_rows(_x, _y, _rows, _label_w = 210, _row_h = 22, _value_w = 10000)
{
    for (var _i = 0; _i < array_length(_rows); _i++)
    {
        var _v = _rows[_i][1];
        var _s = is_string(_v) ? _v : string(_v);
        mm_ui_text(_x, _y, _rows[_i][0], MM_COL_DIM);
        mm_ui_text(_x + _label_w, _y, (_s == "") ? "-" : mm_fit(mm_display(_s), _value_w), (_s == "") ? MM_COL_DIM : MM_COL_TEXT);
        _y += _row_h;
    }
    return _y;
}

/// Title and help line, common to every demo page
function mm_draw_header(_title, _help)
{
    mm_ui_text(24, 14, _title, MM_COL_ACCENT);
    mm_ui_text(24, 38, _help, MM_COL_DIM);
    if (os_type == os_ios || os_type == os_android)   // no ESC key there: a button
    {
        var _bx = display_get_gui_width() - 190;
        draw_set_alpha(0.25);
        draw_roundrect(_bx, 4, _bx + 182, 50, false);
        draw_set_alpha(1);
        mm_ui_text(_bx + 91, 14, "Back to menu", MM_COL_DIM, fa_center);
        if (mouse_check_button_pressed(mb_left) && point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _bx, 0, _bx + 190, 54)) room_goto(rm_mm_menu);
    }
    else mm_ui_text(display_get_gui_width() - 24, 14, "ESC: back to the menu", MM_COL_DIM, fa_right);
}

/// The fields of a MaxMindResult as rows for mm_ui_rows()
function mm_result_rows(_r, _message = "")
{
    if (!_r.found) return [["error", mm_error_name(_r.error)], ["message", _message]];
    return [
        ["network", _r.network],
        ["continent", _r.continent_code + "  " + _r.continent_name],
        ["country", _r.country_iso + "  " + _r.country_name + (_r.is_in_european_union ? "  (EU)" : "")],
        ["registered", _r.registered_country_iso],
        ["subdivision", _r.subdivision_iso + "  " + _r.subdivision_name],
        ["city", _r.city_name],
        ["postal code", _r.postal_code],
        ["location", (_r.accuracy_radius > 0) ? string_format(_r.latitude, 1, 4) + ", " + string_format(_r.longitude, 1, 4) + "  (+-" + string(_r.accuracy_radius) + " km)" : ""],
        ["time zone", _r.time_zone],
        ["ASN", (_r.asn > 0) ? "AS" + string(_r.asn) + "  " + _r.asn_organization : ""],
        ["ISP / org.", _r.isp + ((_r.organization != "" && _r.organization != _r.isp) ? "  /  " + _r.organization : "")],
    ];
}
