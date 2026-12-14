// GMMaxMind: the GML API (generated declarations in code_gen/native/GMMaxMindInternal_native.h), on libmaxminddb.
//
// Databases are opened memory-mapped and kept in a handle table (int32 handles > 0). A lookup takes a shared_ptr to
// the database under the table lock and reads it outside the lock, so closing a database while another thread reads
// it is safe (the file is unmapped when the last reader is done). libmaxminddb lookups are read-only and thread-safe.
// The last error (code + message) is per thread: GML calls come from the runner thread.
#include "GMMaxMind_native.h"

#include <maxminddb.h>

#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <memory>
#include <mutex>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

#ifdef _WIN32
    #include <winsock2.h>
    #include <ws2tcpip.h>
#else
    #include <arpa/inet.h>
    #include <netinet/in.h>
    #include <sys/socket.h>
#endif

using namespace gm::wire;
using namespace gm_structs;
using namespace gm_enums;

#define GMMAXMIND_VERSION "1.0.0"

namespace
{
    // Same values as the MaxMindError enum of spec.gmidl
    enum Err : std::int32_t
    {
        kOk = 0,
        kInvalidHandle = -1,
        kInvalidArgument = -2,
        kFileOpenError = -3,
        kInvalidDatabase = -4,
        kInvalidAddress = -5,
        kNotFound = -6,
        kPathNotFound = -7,
        kIpVersionMismatch = -8,
        kLookupFailed = -9,
        kOutOfMemory = -10,
        kTooManyOpen = -11,
    };

    constexpr std::size_t kMaxOpen = 64;
    constexpr int kMaxJsonDepth = 64;

    // ------------------------------------------------------------------------------------------------------------
    // Last error (per thread)
    // ------------------------------------------------------------------------------------------------------------
    thread_local std::int32_t tl_err_code = kOk;
    thread_local std::string tl_err_msg;

    void ok()
    {
        tl_err_code = kOk;
        tl_err_msg.clear();
    }

    std::int32_t fail(std::int32_t code, std::string msg)
    {
        tl_err_code = code;
        tl_err_msg = std::move(msg);
        return code;
    }

    // ------------------------------------------------------------------------------------------------------------
    // Handle table
    // ------------------------------------------------------------------------------------------------------------
    struct Database
    {
        MMDB_s mmdb{};
        std::string path;
        ~Database() { MMDB_close(&mmdb); }
    };

    std::mutex g_mtx;
    std::unordered_map<std::int32_t, std::shared_ptr<Database>> g_dbs;
    std::int32_t g_next_id = 1;

    std::shared_ptr<Database> find_db(std::int32_t id)
    {
        std::lock_guard<std::mutex> lk(g_mtx);
        auto it = g_dbs.find(id);
        return it == g_dbs.end() ? nullptr : it->second;
    }

    std::shared_ptr<Database> get_db(std::int32_t id, const char* fn)
    {
        auto db = find_db(id);
        if (!db) fail(kInvalidHandle, std::string(fn) + ": invalid database handle " + std::to_string(id));
        return db;
    }

    std::int32_t map_mmdb_error(int status, bool opening)
    {
        switch (status)
        {
            case MMDB_SUCCESS: return kOk;
            case MMDB_FILE_OPEN_ERROR:
            case MMDB_IO_ERROR: return kFileOpenError;
            case MMDB_OUT_OF_MEMORY_ERROR: return kOutOfMemory;
            case MMDB_IPV6_LOOKUP_IN_IPV4_DATABASE_ERROR: return kIpVersionMismatch;
            case MMDB_INVALID_NETWORK_ADDRESS_ERROR: return kInvalidAddress;
            case MMDB_INVALID_LOOKUP_PATH_ERROR:
            case MMDB_LOOKUP_PATH_DOES_NOT_MATCH_DATA_ERROR: return kPathNotFound;
            default: return opening ? kInvalidDatabase : kLookupFailed;
        }
    }

    // ------------------------------------------------------------------------------------------------------------
    // Addresses
    // ------------------------------------------------------------------------------------------------------------

    // Accepts "1.2.3.4", "2001:db8::1", and also the forms game networking hands out: "1.2.3.4:27015",
    // "[2001:db8::1]:27015" (the port is dropped). Surrounding spaces are ignored.
    std::string clean_ip(std::string_view s)
    {
        while (!s.empty() && (s.front() == ' ' || s.front() == '\t')) s.remove_prefix(1);
        while (!s.empty() && (s.back() == ' ' || s.back() == '\t' || s.back() == '\r' || s.back() == '\n')) s.remove_suffix(1);
        if (!s.empty() && s.front() == '[')
        {
            auto end = s.find(']');
            if (end != std::string_view::npos) s = s.substr(1, end - 1);
        }
        else
        {
            auto colon = s.find(':');
            if (colon != std::string_view::npos && s.find(':', colon + 1) == std::string_view::npos &&
                s.find('.') != std::string_view::npos)
                s = s.substr(0, colon); // IPv4 with a port
        }
        return std::string(s);
    }

    struct Lookup
    {
        std::shared_ptr<Database> db;
        MMDB_lookup_result_s res{};
        std::string ip;
    };

    // Runs the lookup. Returns kOk (found), kNotFound or an error (already stored as the last error).
    std::int32_t do_lookup(std::int32_t id, std::string_view ip_in, const char* fn, Lookup& out)
    {
        out.db = get_db(id, fn);
        if (!out.db) return kInvalidHandle;
        out.ip = clean_ip(ip_in);
        if (out.ip.empty()) return fail(kInvalidArgument, std::string(fn) + ": the address is empty");

        int gai_error = 0, mmdb_error = MMDB_SUCCESS;
        out.res = MMDB_lookup_string(&out.db->mmdb, out.ip.c_str(), &gai_error, &mmdb_error);
        if (gai_error != 0) return fail(kInvalidAddress, std::string(fn) + ": not an IPv4 / IPv6 address: '" + out.ip + "'");
        if (mmdb_error != MMDB_SUCCESS)
            return fail(map_mmdb_error(mmdb_error, false), std::string(fn) + ": " + MMDB_strerror(mmdb_error));
        if (!out.res.found_entry) return fail(kNotFound, std::string(fn) + ": " + out.ip + " is not in the database");
        ok();
        return kOk;
    }

    // ------------------------------------------------------------------------------------------------------------
    // Values
    // ------------------------------------------------------------------------------------------------------------

    // Reads one value by path (NULL-terminated key list). has_data false when missing.
    MMDB_entry_data_s value_at(MMDB_entry_s& entry, const char* const* path)
    {
        MMDB_entry_data_s data{};
        if (MMDB_aget_value(&entry, &data, path) != MMDB_SUCCESS) data.has_data = false;
        return data;
    }

    std::string str_at(MMDB_entry_s& entry, std::initializer_list<const char*> keys)
    {
        std::vector<const char*> p(keys);
        p.push_back(nullptr);
        auto d = value_at(entry, p.data());
        if (!d.has_data || d.type != MMDB_DATA_TYPE_UTF8_STRING) return {};
        return std::string(d.utf8_string, d.data_size);
    }

    double num_at(MMDB_entry_s& entry, std::initializer_list<const char*> keys)
    {
        std::vector<const char*> p(keys);
        p.push_back(nullptr);
        auto d = value_at(entry, p.data());
        if (!d.has_data) return 0;
        switch (d.type)
        {
            case MMDB_DATA_TYPE_DOUBLE: return d.double_value;
            case MMDB_DATA_TYPE_FLOAT: return d.float_value;
            case MMDB_DATA_TYPE_UINT16: return d.uint16;
            case MMDB_DATA_TYPE_UINT32: return d.uint32;
            case MMDB_DATA_TYPE_INT32: return d.int32;
            case MMDB_DATA_TYPE_UINT64: return (double)d.uint64;
            case MMDB_DATA_TYPE_BOOLEAN: return d.boolean ? 1 : 0;
            default: return 0;
        }
    }

    bool bool_at(MMDB_entry_s& entry, std::initializer_list<const char*> keys)
    {
        std::vector<const char*> p(keys);
        p.push_back(nullptr);
        auto d = value_at(entry, p.data());
        return d.has_data && d.type == MMDB_DATA_TYPE_BOOLEAN && d.boolean;
    }

    // names/<lang>, falling back to names/en
    std::string name_at(MMDB_entry_s& entry, const char* a, const char* b, const char* lang)
    {
        std::string r;
        if (b) r = str_at(entry, {a, b, "names", lang});
        else r = str_at(entry, {a, "names", lang});
        if (r.empty() && std::strcmp(lang, "en") != 0)
        {
            if (b) r = str_at(entry, {a, b, "names", "en"});
            else r = str_at(entry, {a, "names", "en"});
        }
        return r;
    }

    // The network a lookup result covers, as CIDR text
    std::string network_of(const Lookup& lk)
    {
        unsigned char addr[16] = {};
        int prefix = lk.res.netmask;
        bool v4 = lk.ip.find(':') == std::string::npos;
        if (v4)
        {
            if (inet_pton(AF_INET, lk.ip.c_str(), addr) != 1) return {};
            if (lk.db->mmdb.metadata.ip_version == 6) prefix -= 96;
            if (prefix < 0) prefix = 0;
            if (prefix > 32) prefix = 32;
        }
        else
        {
            if (inet_pton(AF_INET6, lk.ip.c_str(), addr) != 1) return {};
            if (prefix > 128) prefix = 128;
        }
        int bytes = v4 ? 4 : 16;
        for (int i = 0; i < bytes; i++)
        {
            int bits = prefix - i * 8;
            unsigned char mask = bits >= 8 ? 0xFF : bits <= 0 ? 0 : (unsigned char)(0xFF << (8 - bits));
            addr[i] &= mask;
        }
        char text[64] = {};
        if (!inet_ntop(v4 ? AF_INET : AF_INET6, addr, text, sizeof(text))) return {};
        return std::string(text) + "/" + std::to_string(prefix);
    }

    // ------------------------------------------------------------------------------------------------------------
    // JSON
    // ------------------------------------------------------------------------------------------------------------
    void json_escape(std::string& out, const char* s, std::size_t n)
    {
        out.push_back('"');
        for (std::size_t i = 0; i < n; i++)
        {
            unsigned char c = (unsigned char)s[i];
            switch (c)
            {
                case '"': out += "\\\""; break;
                case '\\': out += "\\\\"; break;
                case '\b': out += "\\b"; break;
                case '\f': out += "\\f"; break;
                case '\n': out += "\\n"; break;
                case '\r': out += "\\r"; break;
                case '\t': out += "\\t"; break;
                default:
                    if (c < 0x20)
                    {
                        char buf[8];
                        std::snprintf(buf, sizeof(buf), "\\u%04x", (unsigned)c);
                        out += buf;
                    }
                    else out.push_back((char)c);
            }
        }
        out.push_back('"');
    }

    void json_escape(std::string& out, std::string_view s) { json_escape(out, s.data(), s.size()); }

    // Shortest text that reads back as the same double
    std::string fmt_double(double v)
    {
        if (!std::isfinite(v)) return "null";
        char buf[40];
        for (int prec = 15; prec <= 17; prec++)
        {
            std::snprintf(buf, sizeof(buf), "%.*g", prec, v);
            if (std::strtod(buf, nullptr) == v) break;
        }
        return buf;
    }

    std::string hex_bytes(const std::uint8_t* p, std::size_t n)
    {
        static const char* d = "0123456789abcdef";
        std::string s = "0x";
        for (std::size_t i = 0; i < n; i++)
        {
            s.push_back(d[p[i] >> 4]);
            s.push_back(d[p[i] & 15]);
        }
        return s;
    }

    // A scalar as JSON (quoted = true) or as plain text (quoted = false: strings unquoted)
    void scalar(std::string& out, const MMDB_entry_data_s& d, bool quoted)
    {
        switch (d.type)
        {
            case MMDB_DATA_TYPE_UTF8_STRING:
                if (quoted) json_escape(out, d.utf8_string, d.data_size);
                else out.append(d.utf8_string, d.data_size);
                break;
            case MMDB_DATA_TYPE_DOUBLE: out += fmt_double(d.double_value); break;
            case MMDB_DATA_TYPE_FLOAT: out += fmt_double((double)d.float_value); break;
            case MMDB_DATA_TYPE_UINT16: out += std::to_string(d.uint16); break;
            case MMDB_DATA_TYPE_UINT32: out += std::to_string(d.uint32); break;
            case MMDB_DATA_TYPE_INT32: out += std::to_string(d.int32); break;
            case MMDB_DATA_TYPE_UINT64:
                // GML numbers are doubles: above 2^53 the value would change, so it is given as text
                if (d.uint64 > (1ULL << 53) && quoted) out += "\"" + std::to_string(d.uint64) + "\"";
                else out += std::to_string(d.uint64);
                break;
            case MMDB_DATA_TYPE_UINT128:
            {
                std::uint8_t b[16];
#if MMDB_UINT128_IS_BYTE_ARRAY
                std::memcpy(b, d.uint128, 16);
#else
                for (int i = 0; i < 16; i++) b[i] = (std::uint8_t)(d.uint128 >> (8 * (15 - i)));
#endif
                std::string h = hex_bytes(b, 16);
                if (quoted) json_escape(out, h);
                else out += h;
                break;
            }
            case MMDB_DATA_TYPE_BYTES:
            {
                std::string h = hex_bytes(d.bytes, d.data_size);
                if (quoted) json_escape(out, h);
                else out += h;
                break;
            }
            case MMDB_DATA_TYPE_BOOLEAN: out += d.boolean ? "true" : "false"; break;
            default: out += "null"; break;
        }
    }

    // Writes the value at `node` (maps and arrays recursively); returns the node after it.
    MMDB_entry_data_list_s* to_json(MMDB_entry_data_list_s* node, std::string& out, int depth, bool& ok_out)
    {
        if (!node) { ok_out = false; return nullptr; }
        if (depth > kMaxJsonDepth) { ok_out = false; return nullptr; }
        const auto& d = node->entry_data;
        if (d.type == MMDB_DATA_TYPE_MAP)
        {
            std::uint32_t n = d.data_size;
            out.push_back('{');
            node = node->next;
            for (std::uint32_t i = 0; i < n && node && ok_out; i++)
            {
                if (i) out.push_back(',');
                if (node->entry_data.type != MMDB_DATA_TYPE_UTF8_STRING) { ok_out = false; return nullptr; }
                json_escape(out, node->entry_data.utf8_string, node->entry_data.data_size);
                out.push_back(':');
                node = to_json(node->next, out, depth + 1, ok_out);
            }
            out.push_back('}');
            return node;
        }
        if (d.type == MMDB_DATA_TYPE_ARRAY)
        {
            std::uint32_t n = d.data_size;
            out.push_back('[');
            node = node->next;
            for (std::uint32_t i = 0; i < n && node && ok_out; i++)
            {
                if (i) out.push_back(',');
                node = to_json(node, out, depth + 1, ok_out);
            }
            out.push_back(']');
            return node;
        }
        scalar(out, d, true);
        return node->next;
    }

    // The value at `entry` as JSON, or as plain text for a scalar when `plain_scalars`. false on a damaged record.
    bool entry_text(MMDB_entry_s& entry, std::string& out, bool plain_scalars)
    {
        MMDB_entry_data_list_s* list = nullptr;
        int status = MMDB_get_entry_data_list(&entry, &list);
        if (status != MMDB_SUCCESS || !list)
        {
            if (list) MMDB_free_entry_data_list(list);
            fail(map_mmdb_error(status, false), std::string("record: ") + MMDB_strerror(status));
            return false;
        }
        bool good = true;
        const auto t = list->entry_data.type;
        if (plain_scalars && t != MMDB_DATA_TYPE_MAP && t != MMDB_DATA_TYPE_ARRAY) scalar(out, list->entry_data, false);
        else to_json(list, out, 0, good);
        MMDB_free_entry_data_list(list);
        if (!good)
        {
            fail(kLookupFailed, "record: damaged data");
            out.clear();
        }
        return good;
    }

    std::string lang_or_en(std::string_view lang)
    {
        return lang.empty() ? std::string("en") : std::string(lang);
    }
} // namespace

// =====================================================================================================================
// Databases
// =====================================================================================================================

std::int32_t maxmind_open(std::string_view path)
{
    if (path.empty()) return fail(kInvalidArgument, "maxmind_open: the path is empty");
    {
        std::lock_guard<std::mutex> lk(g_mtx);
        if (g_dbs.size() >= kMaxOpen) return fail(kTooManyOpen, "maxmind_open: too many databases open (64)");
    }
    auto db = std::make_shared<Database>();
    db->path.assign(path.data(), path.size());
    int status = MMDB_open(db->path.c_str(), MMDB_MODE_MMAP, &db->mmdb);
#if (defined(__linux__) && !defined(__ANDROID__)) || defined(__APPLE__)
    // GameMaker's Linux and iPhone builds store included files with lower-case names, so working_directory + "GeoLite2-City.mmdb"
    // does not exist as written: try the file name (not the folders) in lower case before giving up.
    if (status == MMDB_FILE_OPEN_ERROR)
    {
        std::string lower = db->path;
        std::size_t slash = lower.find_last_of('/');
        for (std::size_t i = slash == std::string::npos ? 0 : slash + 1; i < lower.size(); i++)
            if (lower[i] >= 'A' && lower[i] <= 'Z') lower[i] = (char)(lower[i] - 'A' + 'a');
        if (lower != db->path)
        {
            std::memset(&db->mmdb, 0, sizeof(db->mmdb));
            int retry = MMDB_open(lower.c_str(), MMDB_MODE_MMAP, &db->mmdb);
            if (retry != MMDB_FILE_OPEN_ERROR) // found under that name: report what that file gave
            {
                status = retry;
                db->path = lower;
            }
        }
    }
#endif
    if (status != MMDB_SUCCESS)
    {
        std::int32_t code = map_mmdb_error(status, true);
        // MMDB_open cleans up after itself on failure; the destructor must not close twice
        std::memset(&db->mmdb, 0, sizeof(db->mmdb));
        return fail(code, "maxmind_open: " + db->path + ": " + MMDB_strerror(status));
    }
    std::lock_guard<std::mutex> lk(g_mtx);
    std::int32_t id = g_next_id++;
    if (g_next_id <= 0) g_next_id = 1; // wraps after 2^31 opens
    g_dbs.emplace(id, std::move(db));
    ok();
    return id;
}

std::int32_t maxmind_close(std::int32_t db)
{
    std::shared_ptr<Database> keep;
    {
        std::lock_guard<std::mutex> lk(g_mtx);
        auto it = g_dbs.find(db);
        if (it == g_dbs.end()) return fail(kInvalidHandle, "maxmind_close: invalid database handle " + std::to_string(db));
        keep = std::move(it->second);
        g_dbs.erase(it);
    }
    ok();
    return kOk; // `keep` unmaps the file here, or when the last reader is done
}

void maxmind_close_all()
{
    std::unordered_map<std::int32_t, std::shared_ptr<Database>> all;
    {
        std::lock_guard<std::mutex> lk(g_mtx);
        all.swap(g_dbs);
    }
    ok();
}

bool maxmind_is_valid(std::int32_t db)
{
    return find_db(db) != nullptr;
}

std::int32_t maxmind_open_count()
{
    std::lock_guard<std::mutex> lk(g_mtx);
    return (std::int32_t)g_dbs.size();
}

gm_structs::MaxMindMetadata maxmind_get_metadata(std::int32_t db)
{
    MaxMindMetadata r{};
    auto d = get_db(db, "maxmind_get_metadata");
    if (!d)
    {
        r.error = kInvalidHandle;
        return r;
    }
    const auto& m = d->mmdb.metadata;
    r.error = kOk;
    r.database_type = m.database_type ? m.database_type : "";
    r.ip_version = m.ip_version;
    for (std::size_t i = 0; i < m.languages.count; i++)
    {
        if (i) r.languages += ",";
        r.languages += m.languages.names[i] ? m.languages.names[i] : "";
    }
    for (std::size_t i = 0; i < m.description.count; i++)
    {
        const MMDB_description_s* desc = m.description.descriptions[i];
        if (!desc || !desc->description) continue;
        if (r.description.empty() || (desc->language && std::strcmp(desc->language, "en") == 0)) r.description = desc->description;
    }
    r.build_epoch = (double)m.build_epoch;
    r.node_count = (double)m.node_count;
    r.record_size = m.record_size;
    r.binary_format = std::to_string(m.binary_format_major_version) + "." + std::to_string(m.binary_format_minor_version);
    r.file_size = (double)d->mmdb.file_size;
    ok();
    return r;
}

// =====================================================================================================================
// Lookups
// =====================================================================================================================

gm_structs::MaxMindResult maxmind_lookup(std::int32_t db, std::string_view ip, std::string_view lang)
{
    MaxMindResult r{};
    Lookup lk;
    r.error = do_lookup(db, ip, "maxmind_lookup", lk);
    r.ip = lk.ip.empty() ? std::string(ip) : lk.ip;
    r.found = r.error == kOk;
    if (!r.found) return r;

    std::string l = lang_or_en(lang);
    const char* L = l.c_str();
    MMDB_entry_s& e = lk.res.entry;

    r.network = network_of(lk);
    r.continent_code = str_at(e, {"continent", "code"});
    r.continent_name = name_at(e, "continent", nullptr, L);
    r.country_iso = str_at(e, {"country", "iso_code"});
    r.country_name = name_at(e, "country", nullptr, L);
    r.is_in_european_union = bool_at(e, {"country", "is_in_european_union"});
    r.registered_country_iso = str_at(e, {"registered_country", "iso_code"});
    r.subdivision_iso = str_at(e, {"subdivisions", "0", "iso_code"});
    r.subdivision_name = name_at(e, "subdivisions", "0", L);
    r.city_name = name_at(e, "city", nullptr, L);
    r.postal_code = str_at(e, {"postal", "code"});
    r.latitude = num_at(e, {"location", "latitude"});
    r.longitude = num_at(e, {"location", "longitude"});
    r.accuracy_radius = (std::int32_t)num_at(e, {"location", "accuracy_radius"});
    r.time_zone = str_at(e, {"location", "time_zone"});
    r.asn = num_at(e, {"autonomous_system_number"});
    r.asn_organization = str_at(e, {"autonomous_system_organization"});
    r.isp = str_at(e, {"isp"});
    r.organization = str_at(e, {"organization"});
    ok();
    return r;
}

std::string maxmind_lookup_json(std::int32_t db, std::string_view ip)
{
    Lookup lk;
    if (do_lookup(db, ip, "maxmind_lookup_json", lk) != kOk) return {};
    std::string out;
    if (!entry_text(lk.res.entry, out, false)) return {};
    ok();
    return out;
}

std::string maxmind_get_value(std::int32_t db, std::string_view ip, std::string_view path)
{
    // Split the path first so a bad path is reported even when the address is not found
    std::vector<std::string> keys;
    std::size_t start = 0;
    while (start <= path.size())
    {
        std::size_t end = path.find('/', start);
        if (end == std::string_view::npos) end = path.size();
        if (end > start) keys.emplace_back(path.substr(start, end - start));
        start = end + 1;
    }
    if (keys.empty()) { fail(kInvalidArgument, "maxmind_get_value: the path is empty"); return {}; }

    Lookup lk;
    if (do_lookup(db, ip, "maxmind_get_value", lk) != kOk) return {};

    std::vector<const char*> p;
    for (auto& k : keys) p.push_back(k.c_str());
    p.push_back(nullptr);
    MMDB_entry_data_s data{};
    int status = MMDB_aget_value(&lk.res.entry, &data, p.data());
    if (status == MMDB_INVALID_LOOKUP_PATH_ERROR || status == MMDB_LOOKUP_PATH_DOES_NOT_MATCH_DATA_ERROR ||
        (status == MMDB_SUCCESS && !data.has_data))
    {
        fail(kPathNotFound, "maxmind_get_value: no '" + std::string(path) + "' in the record of " + lk.ip);
        return {};
    }
    if (status != MMDB_SUCCESS)
    {
        fail(map_mmdb_error(status, false), std::string("maxmind_get_value: ") + MMDB_strerror(status));
        return {};
    }
    std::string out;
    if (data.type == MMDB_DATA_TYPE_MAP || data.type == MMDB_DATA_TYPE_ARRAY)
    {
        MMDB_entry_s at{&lk.db->mmdb, data.offset};
        if (!entry_text(at, out, false)) return {};
    }
    else scalar(out, data, false);
    ok();
    return out;
}

std::string maxmind_country_iso(std::int32_t db, std::string_view ip)
{
    Lookup lk;
    if (do_lookup(db, ip, "maxmind_country_iso", lk) != kOk) return {};
    return str_at(lk.res.entry, {"country", "iso_code"});
}

std::string maxmind_country_name(std::int32_t db, std::string_view ip, std::string_view lang)
{
    Lookup lk;
    if (do_lookup(db, ip, "maxmind_country_name", lk) != kOk) return {};
    std::string l = lang_or_en(lang);
    return name_at(lk.res.entry, "country", nullptr, l.c_str());
}

std::string maxmind_country_json(std::int32_t db, std::string_view ip, std::string_view lang)
{
    Lookup lk;
    std::int32_t err = do_lookup(db, ip, "maxmind_country_json", lk);
    if (err != kOk && err != kNotFound) return {};
    std::string iso, name;
    if (err == kOk)
    {
        std::string l = lang_or_en(lang);
        iso = str_at(lk.res.entry, {"country", "iso_code"});
        name = name_at(lk.res.entry, "country", nullptr, l.c_str());
    }
    std::string json = "{\"ip\":";
    json_escape(json, lk.ip);
    if (!iso.empty() || !name.empty())
    {
        json += ",\"country\":{";
        if (!iso.empty())
        {
            json += "\"iso_code\":";
            json_escape(json, iso);
        }
        if (!name.empty())
        {
            if (!iso.empty()) json += ",";
            json += "\"name\":";
            json_escape(json, name);
        }
        json += "}";
    }
    json += "}";
    return json;
}

// =====================================================================================================================
// Errors and version
// =====================================================================================================================

std::int32_t maxmind_last_error_code()
{
    return tl_err_code;
}

std::string maxmind_last_error()
{
    return tl_err_msg;
}

std::string maxmind_get_version()
{
    return std::string("GMMaxMind " GMMAXMIND_VERSION " (libmaxminddb ") + MMDB_lib_version() + ")";
}
