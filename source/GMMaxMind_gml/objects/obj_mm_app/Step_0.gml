if (keyboard_check_pressed(vk_escape))
{
    global.mm_focus = "";
    if (room != rm_mm_menu) room_goto(rm_mm_menu);
    else game_end();
}

if (autotest && --autotest_timer <= 0)
{
    if (autotest_index >= 0)
    {
        var _name = room_get_name(room);
        screen_save(game_save_id + "mm_autotest_" + _name + ".png");
        global.mm_autotest_log($"page {_name}: open databases={maxmind_open_count()} footer='{global.mm_last_message}'");
    }
    autotest_index++;
    if (autotest_index < array_length(autotest_rooms))
    {
        room_goto(autotest_rooms[autotest_index]);
        autotest_timer = 45;
    }
    else
    {
        global.mm_autotest_log(autotest_failed == 0 ? "done RESULT=PASS" : $"done RESULT=FAIL ({autotest_failed} failed)");
        autotest = false;   // game_end() does not close the app on iOS (and not at once on Android): never log the end twice
        game_end();
    }
}
