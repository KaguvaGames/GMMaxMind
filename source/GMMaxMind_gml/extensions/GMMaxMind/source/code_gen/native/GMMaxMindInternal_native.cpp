// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMMaxMindInternal_native.h"
#include "GMMaxMindInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

GMEXPORT double __EXT_NATIVE__maxmind_open(char* path)
{
    auto&& __result = maxmind_open(path);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maxmind_close(double db)
{
    auto&& __result = maxmind_close(static_cast<std::int32_t>(db));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maxmind_close_all()
{
    maxmind_close_all();
    return 0;
}

GMEXPORT double __EXT_NATIVE__maxmind_is_valid(double db)
{
    auto&& __result = maxmind_is_valid(static_cast<std::int32_t>(db));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maxmind_open_count()
{
    auto&& __result = maxmind_open_count();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maxmind_get_metadata(double db, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = maxmind_get_metadata(static_cast<std::int32_t>(db));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct MaxMindMetadata
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__maxmind_lookup(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: db, type: Int32
    std::int32_t db = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: ip, type: String
    std::string_view ip = gm::wire::codec::readValue<std::string_view>(__br);

    // field: lang, type: String
    std::string_view lang = gm::wire::codec::readValue<std::string_view>(__br);

    auto&& __result = maxmind_lookup(db, ip, lang);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct MaxMindResult
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT char* __EXT_NATIVE__maxmind_lookup_json(double db, char* ip)
{
    static std::string __result;
    __result = maxmind_lookup_json(static_cast<std::int32_t>(db), ip);
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__maxmind_get_value(double db, char* ip, char* path)
{
    static std::string __result;
    __result = maxmind_get_value(static_cast<std::int32_t>(db), ip, path);
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__maxmind_country_iso(double db, char* ip)
{
    static std::string __result;
    __result = maxmind_country_iso(static_cast<std::int32_t>(db), ip);
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__maxmind_country_name(double db, char* ip, char* lang)
{
    static std::string __result;
    __result = maxmind_country_name(static_cast<std::int32_t>(db), ip, lang);
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__maxmind_country_json(double db, char* ip, char* lang)
{
    static std::string __result;
    __result = maxmind_country_json(static_cast<std::int32_t>(db), ip, lang);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__maxmind_last_error_code()
{
    auto&& __result = maxmind_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__maxmind_last_error()
{
    static std::string __result;
    __result = maxmind_last_error();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__maxmind_get_version()
{
    static std::string __result;
    __result = maxmind_get_version();
    return (char*)__result.c_str();
}

