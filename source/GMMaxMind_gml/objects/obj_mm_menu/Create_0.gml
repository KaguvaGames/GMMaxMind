pages = [
    ["Open a database",   rm_mm_open,   "Open and close the bundled test databases; read their metadata (type, IP version, languages, build date)."],
    ["Look up addresses", rm_mm_lookup, "Type an IPv4 / IPv6 address or pick one: country, city, subdivision, location, time zone, ASN, ISP."],
    ["JSON and fields",   rm_mm_json,   "The whole record as JSON (maxmind_lookup_json) and one field by path (maxmind_get_value)."],
    ["Errors",            rm_mm_errors, "What every failure returns: missing file, not a database, bad address, not found, closed handle..."],
    ["Self-test",         rm_mm_tests,  "Runs every check against MaxMind's test data and times the lookups."],
];
