// Look an address up in three databases at once
ip = "81.2.69.142";
lang = "en";
presets = [
    ["London (IPv4)",        "81.2.69.142"],
    ["Milton, US",           "216.160.83.56"],
    ["Linkoping, SE (EU)",   "89.160.20.112"],
    ["Japan (IPv6)",         "2001:218::1"],
    ["Telstra ASN",          "1.128.0.1"],
    ["Merit ASN (IPv6)",     "2600:6000::1"],
    ["with a port",          "81.2.69.142:27015"],
    ["private: not found",   "192.168.1.10"],
];
langs = ["en", "de", "es", "fr", "ja", "pt-BR", "ru", "zh-CN"];
results = [];
last_query = "";

refresh = function()
{
    // [title, MaxMindResult, maxmind_last_error() right after the lookup]
    results = [];
    var _dbs = [["City", MM_DB_CITY], ["ASN", MM_DB_ASN], ["ISP", MM_DB_ISP]];
    for (var _i = 0; _i < array_length(_dbs); _i++)
    {
        var _r = maxmind_lookup(mm_demo_db(_dbs[_i][1]), ip, lang);
        array_push(results, [_dbs[_i][0] + " (" + _dbs[_i][1] + ")", _r, maxmind_last_error()]);
    }
    last_query = ip + "|" + lang;
};
refresh();
