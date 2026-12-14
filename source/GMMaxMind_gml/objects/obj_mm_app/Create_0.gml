/// GMMaxMind demo app: shared state, footer, autotest. Persistent: lives across every demo room.

global.mm_last_message = "";
global.mm_dbs = {};          // file name -> handle (see mm_demo_db)
global.mm_focus = "";        // which text field has the keyboard
global.mm_ok = (extension_exists("GMMaxMind") && maxmind_get_version() != undefined);
window_set_caption("GMMaxMind demo");
if (global.mm_ok) show_debug_message("[GMMaxMind demo] " + maxmind_get_version());
else global.mm_last_message = "GMMaxMind is not available on this platform";

// Unattended run (CI / test machines): GMMM_AUTOTEST=1, the command-line argument -autotest, or a build made with the
// Autotest configuration (the only way on Android) runs the self-test, visits every page, saves a screenshot of each to the save folder, writes autotest_log.txt there and quits.
autotest = MM_AUTOTEST_BUILD || environment_get_variable("GMMM_AUTOTEST") != "";
for (var _i = 0; _i < parameter_count(); _i++) if (parameter_string(_i) == "-autotest") autotest = true;
autotest_rooms = [rm_mm_open, rm_mm_lookup, rm_mm_json, rm_mm_errors, rm_mm_tests];
autotest_index = -1;
autotest_timer = 30;
autotest_failed = 0;

/// Appends a line to <save folder>/autotest_log.txt (show_debug_message does not reach -debugoutput)
global.mm_autotest_log = function(_line)
{
    show_debug_message("[GMMaxMind autotest] " + _line);
    var _f = file_text_open_append(game_save_id + "mm_autotest_log.txt");
    file_text_write_string(_f, _line);
    file_text_writeln(_f);
    file_text_close(_f);
};
global.mm_autotest = autotest;
if (autotest)
{
    if (file_exists(game_save_id + "mm_autotest_log.txt")) file_delete(game_save_id + "mm_autotest_log.txt");
    global.mm_autotest_log("start os=" + string(os_type) + " ok=" + string(global.mm_ok) + " " + (global.mm_ok ? maxmind_get_version() : global.mm_last_message));
    if (global.mm_ok)
    {
        var _res = mm_run_checks();
        var _pass = 0;
        for (var _i = 0; _i < array_length(_res); _i++)
        {
            var _c = _res[_i];
            if (_c.pass) _pass++;
            else autotest_failed++;
            global.mm_autotest_log((_c.pass ? "PASS " : "FAIL ") + _c.name + (_c.pass ? "" : "  (" + _c.detail + ")"));
            if (string_pos("speed", _c.name) == 1) global.mm_autotest_log("     " + _c.detail);
        }
        global.mm_autotest_log($"checks: {_pass} passed, {autotest_failed} failed, {array_length(_res)} total");
    }
    else autotest_failed++;
}
