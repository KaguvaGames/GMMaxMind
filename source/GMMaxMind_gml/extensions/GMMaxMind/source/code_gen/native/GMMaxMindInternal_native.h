// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class MaxMindError : std::int32_t
    {
        Ok = 0,
        InvalidHandle = -1,
        InvalidArgument = -2,
        FileOpenError = -3,
        InvalidDatabase = -4,
        InvalidAddress = -5,
        NotFound = -6,
        PathNotFound = -7,
        IpVersionMismatch = -8,
        LookupFailed = -9,
        OutOfMemory = -10,
        TooManyOpen = -11
    };

}


namespace gm_structs
{
    struct MaxMindMetadata;
    struct MaxMindResult;

    struct MaxMindMetadata
    {
        std::int32_t error;
        std::string database_type;
        std::int32_t ip_version;
        std::string languages;
        std::string description;
        double build_epoch;
        double node_count;
        std::int32_t record_size;
        std::string binary_format;
        double file_size;
    };

    struct MaxMindResult
    {
        std::int32_t error;
        bool found;
        std::string ip;
        std::string network;
        std::string continent_code;
        std::string continent_name;
        std::string country_iso;
        std::string country_name;
        bool is_in_european_union;
        std::string registered_country_iso;
        std::string subdivision_iso;
        std::string subdivision_name;
        std::string city_name;
        std::string postal_code;
        double latitude;
        double longitude;
        std::int32_t accuracy_radius;
        std::string time_zone;
        double asn;
        std::string asn_organization;
        std::string isp;
        std::string organization;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::MaxMindMetadata>(gm::byteio::IByteWriter& _buf, const gm_structs::MaxMindMetadata& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.database_type);
        gm::wire::codec::writeValue(_buf, obj.ip_version);
        gm::wire::codec::writeValue(_buf, obj.languages);
        gm::wire::codec::writeValue(_buf, obj.description);
        gm::wire::codec::writeValue(_buf, obj.build_epoch);
        gm::wire::codec::writeValue(_buf, obj.node_count);
        gm::wire::codec::writeValue(_buf, obj.record_size);
        gm::wire::codec::writeValue(_buf, obj.binary_format);
        gm::wire::codec::writeValue(_buf, obj.file_size);
    }

    template<>
    inline gm_structs::MaxMindMetadata readValue<gm_structs::MaxMindMetadata>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::MaxMindMetadata obj;
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.database_type = gm::wire::codec::readValue<std::string>(_buf);
        obj.ip_version = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.languages = gm::wire::codec::readValue<std::string>(_buf);
        obj.description = gm::wire::codec::readValue<std::string>(_buf);
        obj.build_epoch = gm::wire::codec::readValue<double>(_buf);
        obj.node_count = gm::wire::codec::readValue<double>(_buf);
        obj.record_size = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.binary_format = gm::wire::codec::readValue<std::string>(_buf);
        obj.file_size = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::MaxMindResult>(gm::byteio::IByteWriter& _buf, const gm_structs::MaxMindResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.found);
        gm::wire::codec::writeValue(_buf, obj.ip);
        gm::wire::codec::writeValue(_buf, obj.network);
        gm::wire::codec::writeValue(_buf, obj.continent_code);
        gm::wire::codec::writeValue(_buf, obj.continent_name);
        gm::wire::codec::writeValue(_buf, obj.country_iso);
        gm::wire::codec::writeValue(_buf, obj.country_name);
        gm::wire::codec::writeValue(_buf, obj.is_in_european_union);
        gm::wire::codec::writeValue(_buf, obj.registered_country_iso);
        gm::wire::codec::writeValue(_buf, obj.subdivision_iso);
        gm::wire::codec::writeValue(_buf, obj.subdivision_name);
        gm::wire::codec::writeValue(_buf, obj.city_name);
        gm::wire::codec::writeValue(_buf, obj.postal_code);
        gm::wire::codec::writeValue(_buf, obj.latitude);
        gm::wire::codec::writeValue(_buf, obj.longitude);
        gm::wire::codec::writeValue(_buf, obj.accuracy_radius);
        gm::wire::codec::writeValue(_buf, obj.time_zone);
        gm::wire::codec::writeValue(_buf, obj.asn);
        gm::wire::codec::writeValue(_buf, obj.asn_organization);
        gm::wire::codec::writeValue(_buf, obj.isp);
        gm::wire::codec::writeValue(_buf, obj.organization);
    }

    template<>
    inline gm_structs::MaxMindResult readValue<gm_structs::MaxMindResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::MaxMindResult obj;
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.found = gm::wire::codec::readValue<bool>(_buf);
        obj.ip = gm::wire::codec::readValue<std::string>(_buf);
        obj.network = gm::wire::codec::readValue<std::string>(_buf);
        obj.continent_code = gm::wire::codec::readValue<std::string>(_buf);
        obj.continent_name = gm::wire::codec::readValue<std::string>(_buf);
        obj.country_iso = gm::wire::codec::readValue<std::string>(_buf);
        obj.country_name = gm::wire::codec::readValue<std::string>(_buf);
        obj.is_in_european_union = gm::wire::codec::readValue<bool>(_buf);
        obj.registered_country_iso = gm::wire::codec::readValue<std::string>(_buf);
        obj.subdivision_iso = gm::wire::codec::readValue<std::string>(_buf);
        obj.subdivision_name = gm::wire::codec::readValue<std::string>(_buf);
        obj.city_name = gm::wire::codec::readValue<std::string>(_buf);
        obj.postal_code = gm::wire::codec::readValue<std::string>(_buf);
        obj.latitude = gm::wire::codec::readValue<double>(_buf);
        obj.longitude = gm::wire::codec::readValue<double>(_buf);
        obj.accuracy_radius = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.time_zone = gm::wire::codec::readValue<std::string>(_buf);
        obj.asn = gm::wire::codec::readValue<double>(_buf);
        obj.asn_organization = gm::wire::codec::readValue<std::string>(_buf);
        obj.isp = gm::wire::codec::readValue<std::string>(_buf);
        obj.organization = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::MaxMindMetadata>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::MaxMindResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

}

std::int32_t maxmind_open(std::string_view path);
std::int32_t maxmind_close(std::int32_t db);
void maxmind_close_all();
bool maxmind_is_valid(std::int32_t db);
std::int32_t maxmind_open_count();
gm_structs::MaxMindMetadata maxmind_get_metadata(std::int32_t db);
gm_structs::MaxMindResult maxmind_lookup(std::int32_t db, std::string_view ip, std::string_view lang);
std::string maxmind_lookup_json(std::int32_t db, std::string_view ip);
std::string maxmind_get_value(std::int32_t db, std::string_view ip, std::string_view path);
std::string maxmind_country_iso(std::int32_t db, std::string_view ip);
std::string maxmind_country_name(std::int32_t db, std::string_view ip, std::string_view lang);
std::string maxmind_country_json(std::int32_t db, std::string_view ip, std::string_view lang);
std::int32_t maxmind_last_error_code();
std::string maxmind_last_error();
std::string maxmind_get_version();
