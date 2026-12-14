mm_draw_header("Open a database", "maxmind_open(path) maps the file and returns a handle (> 0) or a negative MaxMindError. Click a file to open it and see its metadata.");

var _x = 24, _y = 80;
mm_ui_panel(_x, _y, 560, 44 + array_length(files) * 50);
mm_ui_text(_x + 12, _y + 10, "Bundled databases (datafiles/)", MM_COL_DIM);
_y += 40;
for (var _i = 0; _i < array_length(files); _i++)
{
    var _f = files[_i];
    var _h = global.mm_dbs[$ _f] ?? 0;
    var _open = _h > 0 && maxmind_is_valid(_h);
    if (mm_ui_button(_x + 12, _y, 330, 40, _f, _f == selected))
    {
        selected = _f;
        if (!_open) mm_demo_db(_f);
    }
    if (_open)
    {
        mm_ui_text(_x + 356, _y + 10, "handle " + string(_h), MM_COL_OK);
        if (mm_ui_button(_x + 460, _y, 88, 40, "Close")) { mm_demo_close(_f); global.mm_last_message = ""; }
    }
    else
    {
        mm_ui_text(_x + 356, _y + 10, "closed", MM_COL_DIM);
        if (mm_ui_button(_x + 460, _y, 88, 40, "Open")) { selected = _f; mm_demo_db(_f); }
    }
    _y += 50;
}

// metadata of the selected database
var _px = 610, _py = 80;
mm_ui_panel(_px, _py, 646, 400);
var _h = global.mm_dbs[$ selected] ?? 0;
mm_ui_text(_px + 12, _py + 10, "maxmind_get_metadata(" + string(_h) + ")", MM_COL_DIM);
if (_h > 0 && maxmind_is_valid(_h))
{
    var _m = maxmind_get_metadata(_h);
    var _built = date_inc_second(date_create_datetime(1970, 1, 1, 0, 0, 0), _m.build_epoch);
    mm_ui_rows(_px + 12, _py + 44, [
        ["database_type", _m.database_type],
        ["ip_version", _m.ip_version],
        ["languages", _m.languages],
        ["description", _m.description],
        ["build_epoch", string(_m.build_epoch) + "  (" + date_datetime_string(_built) + " UTC)"],
        ["node_count", _m.node_count],
        ["record_size", string(_m.record_size) + " bits"],
        ["binary_format", _m.binary_format],
        ["file_size", string(_m.file_size) + " bytes"],
        ["path", mm_demo_path(selected)],
    ], 160, 30, 466);
}
else mm_ui_text(_px + 12, _py + 44, "Closed: maxmind_get_metadata() returns .error = InvalidHandle", MM_COL_DIM);

mm_ui_text(24, 560, "Real databases are bigger (GeoLite2-City ~60 MB) but open just as fast: the file is memory-mapped, not read.", MM_COL_DIM);
mm_ui_text(24, 584, "On Android, included files are inside the APK: mm_demo_path() copies them to game_save_id first (see the README).", MM_COL_DIM);
