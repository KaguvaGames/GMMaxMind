// The whole record as JSON, and single fields by path
ip = "81.2.69.142";
path = "subdivisions/0/names/en";
db_file = MM_DB_CITY;
json = "";
value = "";
value_code = 0;
value_message = "";
last_query = "";
paths = ["country/iso_code", "city/names/de", "subdivisions/0/iso_code", "location/latitude", "location", "country/is_in_european_union", "postal/code", "autonomous_system_number"];
dbs = [MM_DB_CITY, MM_DB_ASN, MM_DB_ISP, MM_DB_ANON, MM_DB_DECODER];

refresh = function()
{
    var _db = mm_demo_db(db_file);
    json = maxmind_lookup_json(_db, ip);
    if (json == "") json = "(\"\": " + mm_error_name(maxmind_last_error_code()) + ", " + maxmind_last_error() + ")";
    value = maxmind_get_value(_db, ip, path);
    value_code = maxmind_last_error_code();
    value_message = maxmind_last_error();
    last_query = db_file + "|" + ip + "|" + path;
};
refresh();
