// Every failure case, run once: what the call returns, maxmind_last_error_code() and maxmind_last_error()
var _city = mm_demo_db(MM_DB_CITY);
var _v4 = mm_demo_db(MM_DB_IPV4);
rows = [];
var _add = method(self, function(_call, _ret)
{
    var _msg = string_replace_all(string_replace_all(maxmind_last_error(), working_directory, ""), game_save_id, "");
    array_push(rows, [_call, is_struct(_ret) ? "MaxMindResult" : (is_string(_ret) ? "\"" + _ret + "\"" : mm_error_name(_ret)), mm_error_name(maxmind_last_error_code()), _msg]);
});
_add("maxmind_open(\"no-such-file.mmdb\")", maxmind_open(working_directory + "no-such-file.mmdb"));
_add("maxmind_open(\"not-a-database.mmdb\")", maxmind_open(mm_demo_path("not-a-database.mmdb")));
_add("maxmind_open(\"\")", maxmind_open(""));
_add("maxmind_lookup(city, \"10.0.0.1\")", maxmind_lookup(_city, "10.0.0.1", "en"));
_add("maxmind_lookup(city, \"999.1.1.1\")", maxmind_lookup(_city, "999.1.1.1", "en"));
_add("maxmind_lookup(city, \"example.com\")", maxmind_lookup(_city, "example.com", "en"));
_add("maxmind_lookup(ipv4 db, \"2001:218::1\")", maxmind_lookup(_v4, "2001:218::1", "en"));
_add("maxmind_country_iso(city, \"10.0.0.1\")", maxmind_country_iso(_city, "10.0.0.1"));
_add("maxmind_get_value(city, ip, \"city/nope\")", maxmind_get_value(_city, "81.2.69.142", "city/nope"));
_add("maxmind_get_value(city, ip, \"subdivisions/9\")", maxmind_get_value(_city, "81.2.69.142", "subdivisions/9"));
_add("maxmind_lookup(12345, ip)", maxmind_lookup(12345, "81.2.69.142", "en"));
_add("maxmind_close(12345)", maxmind_close(12345));
var _tmp = maxmind_open(mm_demo_path(MM_DB_COUNTRY));
maxmind_close(_tmp);
_add("maxmind_lookup(<closed handle>, ip)", maxmind_lookup(_tmp, "81.2.69.142", "en"));
_add("maxmind_country_iso(city, \"81.2.69.142\")", maxmind_country_iso(_city, "81.2.69.142"));
