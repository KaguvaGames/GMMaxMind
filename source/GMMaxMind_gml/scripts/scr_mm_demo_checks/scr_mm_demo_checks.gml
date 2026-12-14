// GMMaxMind demo: the self-test. Every check runs against MaxMind's bundled test databases, whose contents are known
// (https://github.com/maxmind/MaxMind-DB, source-data/*.json). Used by the Self-test page and by the autotest.

/// Runs every check; returns an array of { name, pass, detail }
function mm_run_checks()
{
    var _out = [];
    var _check = method({ out: _out }, function(_name, _pass, _detail = "")
    {
        array_push(out, { name: _name, pass: _pass, detail: string(_detail) });
    });
    var _eq = method({ check: _check }, function(_name, _got, _want)
    {
        check(_name, _got == _want, "got '" + string(_got) + "', want '" + string(_want) + "'");
    });

    // --- version
    var _v = maxmind_get_version();
    _check("version", string_pos("libmaxminddb 1.14.1", _v) > 0, _v);

    // --- open + metadata
    var _city = maxmind_open(mm_demo_path(MM_DB_CITY));
    _check("open City", _city > 0, mm_error_name(_city) + " " + maxmind_last_error());
    _eq("open sets Ok", maxmind_last_error_code(), MaxMindError.Ok);
    _eq("is_valid", maxmind_is_valid(_city), true);
    var _m = maxmind_get_metadata(_city);
    _eq("metadata.error", _m.error, MaxMindError.Ok);
    _eq("metadata.database_type", _m.database_type, "GeoIP2-City");
    _eq("metadata.ip_version", _m.ip_version, 6);
    _eq("metadata.binary_format", _m.binary_format, "2.0");
    _eq("metadata.languages", _m.languages, "en,zh");
    _check("metadata.build_epoch", _m.build_epoch > 1300000000, _m.build_epoch);
    _check("metadata.node_count / record_size", _m.node_count > 0 && _m.record_size >= 24, string(_m.node_count) + " / " + string(_m.record_size));
    _check("metadata.file_size", _m.file_size > 10000, _m.file_size);

    // --- IPv4 city lookup (81.2.69.142: London, from GeoIP2-City-Test.json)
    var _r = maxmind_lookup(_city, "81.2.69.142", "en");
    _eq("lookup v4 found", _r.found, true);
    _eq("lookup v4 network", _r.network, "81.2.69.142/31");
    _eq("lookup v4 continent", _r.continent_code, "EU");
    _eq("lookup v4 country", _r.country_iso, "GB");
    _eq("lookup v4 country name", _r.country_name, "United Kingdom");
    _eq("lookup v4 registered country", _r.registered_country_iso, "US");
    _eq("lookup v4 subdivision", _r.subdivision_iso, "ENG");
    _eq("lookup v4 city", _r.city_name, "London");
    _eq("lookup v4 time zone", _r.time_zone, "Europe/London");
    _check("lookup v4 latitude", abs(_r.latitude - 51.5142) < 0.0001, _r.latitude);
    _check("lookup v4 longitude", abs(_r.longitude + 0.0931) < 0.0001, _r.longitude);
    _eq("lookup v4 accuracy", _r.accuracy_radius, 10);

    // --- languages and fallback
    _eq("lookup lang de", maxmind_lookup(_city, "81.2.69.142", "de").country_name, "Vereinigtes Königreich");
    _eq("lookup lang ja (UTF-8)", maxmind_lookup(_city, "81.2.69.142", "ja").city_name, "ロンドン");
    _eq("lookup unknown lang falls back to en", maxmind_lookup(_city, "81.2.69.142", "xx").city_name, "London");
    _eq("lookup empty lang = en", maxmind_lookup(_city, "81.2.69.142", "").city_name, "London");

    // --- US record with postal code (216.160.83.56: Milton, WA)
    _r = maxmind_lookup(_city, "216.160.83.56", "en");
    _eq("lookup US city", _r.city_name, "Milton");
    _eq("lookup US subdivision", _r.subdivision_iso, "WA");
    _eq("lookup US postal", _r.postal_code, "98354");
    _eq("lookup US not EU", _r.is_in_european_union, false);

    // --- EU flag (89.160.20.112: Linköping, Sweden)
    _r = maxmind_lookup(_city, "89.160.20.112", "en");
    _eq("lookup SE country", _r.country_iso, "SE");
    _eq("lookup SE is EU", _r.is_in_european_union, true);

    // --- IPv6 (2001:218::/32: Japan)
    _r = maxmind_lookup(_city, "2001:218::1", "en");
    _eq("lookup v6 country", _r.country_iso, "JP");
    _eq("lookup v6 network", _r.network, "2001:218::/32");
    _eq("lookup v6 time zone", _r.time_zone, "Asia/Tokyo");

    // --- address forms used by game networking: port and brackets
    _eq("ip with port", maxmind_country_iso(_city, "81.2.69.142:27015"), "GB");
    _eq("[ipv6]:port", maxmind_country_iso(_city, "[2001:218::1]:27015"), "JP");
    _eq("ip with spaces", maxmind_country_iso(_city, "  81.2.69.142 "), "GB");

    // --- compatibility functions (GameNetworkingSockets demos)
    _eq("country_iso", maxmind_country_iso(_city, "81.2.69.142"), "GB");
    _eq("country_name es", maxmind_country_name(_city, "81.2.69.142", "es"), "Reino Unido");
    _eq("country_json", maxmind_country_json(_city, "81.2.69.142", "en"), "{\"ip\":\"81.2.69.142\",\"country\":{\"iso_code\":\"GB\",\"name\":\"United Kingdom\"}}");
    _eq("country_json not found", maxmind_country_json(_city, "10.0.0.1", "en"), "{\"ip\":\"10.0.0.1\"}");

    // --- whole record as JSON, and one value by path
    var _json = maxmind_lookup_json(_city, "81.2.69.142");
    var _parsed = undefined;
    try { _parsed = json_parse(_json); } catch (_e) { _parsed = undefined; }
    _check("lookup_json parses", is_struct(_parsed), string_copy(_json, 1, 60));
    if (is_struct(_parsed))
    {
        _eq("lookup_json city.names.fr", _parsed.city.names.fr, "Londres");
        _eq("lookup_json subdivisions[0].iso_code", _parsed.subdivisions[0].iso_code, "ENG");
        _eq("lookup_json location.accuracy_radius", _parsed.location.accuracy_radius, 10);
    }
    _eq("get_value string", maxmind_get_value(_city, "81.2.69.142", "country/iso_code"), "GB");
    _eq("get_value array index", maxmind_get_value(_city, "81.2.69.142", "subdivisions/0/names/en"), "England");
    _eq("get_value number", maxmind_get_value(_city, "81.2.69.142", "location/latitude"), "51.5142");
    _eq("get_value integer", maxmind_get_value(_city, "81.2.69.142", "city/geoname_id"), "2643743");
    _eq("get_value bool", maxmind_get_value(_city, "89.160.20.112", "country/is_in_european_union"), "true");
    var _names = maxmind_get_value(_city, "81.2.69.142", "country/names");
    _check("get_value map is JSON", string_char_at(_names, 1) == "{" && string_pos("\"en\":\"United Kingdom\"", _names) > 0, string_copy(_names, 1, 60));
    _eq("get_value missing path", maxmind_get_value(_city, "81.2.69.142", "country/nothing_here"), "");
    _eq("get_value missing path code", maxmind_last_error_code(), MaxMindError.PathNotFound);
    _eq("get_value empty path code", (maxmind_get_value(_city, "81.2.69.142", "") == "") ? maxmind_last_error_code() : 1, MaxMindError.InvalidArgument);

    // --- not found / bad addresses
    _r = maxmind_lookup(_city, "10.0.0.1", "en");
    _eq("private ip not found", _r.found, false);
    _eq("private ip error", _r.error, MaxMindError.NotFound);
    _r = maxmind_lookup(_city, "not-an-ip", "en");
    _eq("bad ip error", _r.error, MaxMindError.InvalidAddress);
    _eq("bad ip last code", maxmind_last_error_code(), MaxMindError.InvalidAddress);
    _eq("host name refused (no DNS)", maxmind_lookup(_city, "localhost", "en").error, MaxMindError.InvalidAddress);
    _eq("empty ip", maxmind_lookup(_city, "", "en").error, MaxMindError.InvalidArgument);
    _eq("country_iso not found = \"\"", maxmind_country_iso(_city, "10.0.0.1"), "");
    _eq("country_iso not found code", maxmind_last_error_code(), MaxMindError.NotFound);
    _eq("lookup_json not found = \"\"", maxmind_lookup_json(_city, "10.0.0.1"), "");

    // --- other database types
    var _asn = maxmind_open(mm_demo_path(MM_DB_ASN));
    _check("open ASN", _asn > 0, mm_error_name(_asn));
    _r = maxmind_lookup(_asn, "1.128.0.1", "en");
    _eq("ASN v4 number", _r.asn, 1221);
    _eq("ASN v4 organization", _r.asn_organization, "Telstra Pty Ltd");
    _eq("ASN v4 network", _r.network, "1.128.0.0/11");
    _eq("ASN has no country", _r.country_iso, "");
    _eq("ASN v6", maxmind_lookup(_asn, "2600:6000::1", "en").asn, 237);
    _eq("ASN metadata type", maxmind_get_metadata(_asn).database_type, "GeoLite2-ASN");

    var _country = maxmind_open(mm_demo_path(MM_DB_COUNTRY));
    _check("open Country", _country > 0, mm_error_name(_country));
    _r = maxmind_lookup(_country, "81.2.69.142", "en");
    _eq("Country db country", _r.country_iso, "GB");
    _eq("Country db has no city", _r.city_name, "");

    var _isp = maxmind_open(mm_demo_path(MM_DB_ISP));
    _check("open ISP", _isp > 0, mm_error_name(_isp));
    _r = maxmind_lookup(_isp, "1.128.0.1", "en");
    _eq("ISP isp", _r.isp, "Telstra Internet");
    _eq("ISP asn", _r.asn, 1221);

    // --- IPv4-only database: IPv6 lookups are refused
    var _v4 = maxmind_open(mm_demo_path(MM_DB_IPV4));
    _check("open IPv4-only", _v4 > 0, mm_error_name(_v4));
    _eq("IPv4-only metadata", maxmind_get_metadata(_v4).ip_version, 4);
    _eq("IPv6 in IPv4 db", maxmind_lookup(_v4, "2001:218::1", "en").error, MaxMindError.IpVersionMismatch);
    _eq("IPv4 in IPv4 db", maxmind_get_value(_v4, "1.1.1.1", "ip"), "1.1.1.1");

    // --- decoder test database: every MaxMind DB data type through JSON
    var _dec = maxmind_open(mm_demo_path(MM_DB_DECODER));
    _check("open decoder test", _dec > 0, mm_error_name(_dec));
    var _dj = maxmind_lookup_json(_dec, "1.1.1.1");
    var _dp = undefined;
    try { _dp = json_parse(_dj); } catch (_e) { _dp = undefined; }
    _check("decoder json parses", is_struct(_dp), string_copy(_dj, 1, 80));
    if (is_struct(_dp))
    {
        _eq("decoder utf8_string", _dp[$ "utf8_string"], "unicode! ☯ - ♫");
        _eq("decoder uint16", _dp[$ "uint16"], 100);
        _eq("decoder int32", _dp[$ "int32"], -268435456);
        _eq("decoder boolean", _dp[$ "boolean"], true);
        _check("decoder double (json_parse)", abs(_dp[$ "double"] - 42.123456) < 0.0001, string_format(_dp[$ "double"], 1, 10));
        _eq("decoder array", array_length(_dp[$ "array"]), 3);
        _eq("decoder map", _dp[$ "map"][$ "mapX"][$ "utf8_stringX"], "hello");
    }

    _eq("decoder double (exact text)", maxmind_get_value(_dec, "1.1.1.1", "double"), "42.123456");
    _eq("decoder uint64 > 2^53 kept exact", maxmind_get_value(_dec, "1.1.1.1", "uint64"), "1152921504606846976");
    _eq("decoder uint128 as hex", maxmind_get_value(_dec, "1.1.1.1", "uint128"), "0x01000000000000000000000000000000");
    _eq("decoder bytes as hex", maxmind_get_value(_dec, "1.1.1.1", "bytes"), "0x0000002a");

    // --- errors
    _eq("open missing file", maxmind_open(working_directory + "no-such-file.mmdb"), MaxMindError.FileOpenError);
    _check("open missing file message", string_length(maxmind_last_error()) > 0, maxmind_last_error());
    _eq("open not a database", maxmind_open(mm_demo_path("not-a-database.mmdb")), MaxMindError.InvalidDatabase);
    _eq("open empty path", maxmind_open(""), MaxMindError.InvalidArgument);
    _eq("lookup bad handle", maxmind_lookup(987654, "81.2.69.142", "en").error, MaxMindError.InvalidHandle);
    _eq("metadata bad handle", maxmind_get_metadata(987654).error, MaxMindError.InvalidHandle);
    _eq("close bad handle", maxmind_close(987654), MaxMindError.InvalidHandle);
    _eq("country_iso bad handle", maxmind_country_iso(0, "81.2.69.142"), "");

    // --- close
    var _count = maxmind_open_count();
    _eq("close", maxmind_close(_city), MaxMindError.Ok);
    _eq("open_count after close", maxmind_open_count(), _count - 1);
    _eq("closed handle invalid", maxmind_is_valid(_city), false);
    _eq("lookup closed handle", maxmind_lookup(_city, "81.2.69.142", "en").error, MaxMindError.InvalidHandle);
    _eq("double close", maxmind_close(_city), MaxMindError.InvalidHandle);
    maxmind_close(_asn); maxmind_close(_country); maxmind_close(_isp); maxmind_close(_v4); maxmind_close(_dec);

    // --- many opens of the same file, and the 64 limit
    var _hs = [];
    var _limit_hit = false;
    for (var _i = 0; _i < 80; _i++)
    {
        var _h = maxmind_open(mm_demo_path(MM_DB_COUNTRY));
        if (_h < 0) { _limit_hit = (_h == MaxMindError.TooManyOpen); break; }
        array_push(_hs, _h);
    }
    _check("open limit returns TooManyOpen", _limit_hit, string(array_length(_hs)) + " opened");
    for (var _i = 0; _i < array_length(_hs); _i++) maxmind_close(_hs[_i]);

    // --- speed: lookups per second (City database)
    _city = maxmind_open(mm_demo_path(MM_DB_CITY));
    // The fastest of 40 short batches: on a busy machine the average measures the other programs, not the library
    // First the cost of the call alone (an invalid handle: same arguments, no lookup). It is under 2 us on desktop, but
    // Android goes through Java for every extension call. The limits are for the library's own work on top of it,
    // and loose on purpose: they catch a real mistake, not a busy machine (a lookup is 15-70 us; read the log).
    var _call = infinity;
    repeat (40)
    {
        var _t0 = get_timer();
        for (var _i = 0; _i < 50; _i++) maxmind_country_iso(-1, "81.2.69.142");
        _call = min(_call, (get_timer() - _t0) / 50);
    }
    var _call_text = " us per call, " + string_format(_call, 1, 2) + " us of it the call itself";
    var _us = infinity;
    repeat (40)
    {
        var _t0 = get_timer();
        for (var _i = 0; _i < 50; _i++) maxmind_country_iso(_city, "81.2.69.142");
        _us = min(_us, (get_timer() - _t0) / 50);
    }
    _check("speed: country_iso under 100 us", _us - _call < 100, string_format(_us, 1, 2) + _call_text);
    _us = infinity;
    repeat (40)
    {
        var _t0 = get_timer();
        for (var _i = 0; _i < 12; _i++) maxmind_lookup(_city, "81.2.69.142", "en");
        _us = min(_us, (get_timer() - _t0) / 12);
    }
    _check("speed: lookup under 2 ms", _us - _call < 2000, string_format(_us, 1, 2) + _call_text);
    maxmind_close(_city);

    return _out;
}
