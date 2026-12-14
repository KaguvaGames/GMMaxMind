// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum MaxMindError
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
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.MaxMindMetadata}
 */
function MaxMindMetadata() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3426245936;

    self.error = undefined;
    self.database_type = undefined;
    self.ip_version = undefined;
    self.languages = undefined;
    self.description = undefined;
    self.build_epoch = undefined;
    self.node_count = undefined;
    self.record_size = undefined;
    self.binary_format = undefined;
    self.file_size = undefined;

}

/**
 * @returns {Struct.MaxMindResult}
 */
function MaxMindResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 660812308;

    self.error = undefined;
    self.found = undefined;
    self.ip = undefined;
    self.network = undefined;
    self.continent_code = undefined;
    self.continent_name = undefined;
    self.country_iso = undefined;
    self.country_name = undefined;
    self.is_in_european_union = undefined;
    self.registered_country_iso = undefined;
    self.subdivision_iso = undefined;
    self.subdivision_name = undefined;
    self.city_name = undefined;
    self.postal_code = undefined;
    self.latitude = undefined;
    self.longitude = undefined;
    self.accuracy_radius = undefined;
    self.time_zone = undefined;
    self.asn = undefined;
    self.asn_organization = undefined;
    self.isp = undefined;
    self.organization = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __MaxMindMetadata_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.MaxMindMetadata} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __MaxMindMetadata_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: database_type, type: String
        if (!is_string(self.database_type)) show_error($"{_where} :: self.database_type expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.database_type));
        buffer_write(_buffer, buffer_string, self.database_type);

        // field: ip_version, type: Int32
        if (!is_numeric(self.ip_version)) show_error($"{_where} :: self.ip_version expected number", true);
        buffer_write(_buffer, buffer_s32, self.ip_version);

        // field: languages, type: String
        if (!is_string(self.languages)) show_error($"{_where} :: self.languages expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.languages));
        buffer_write(_buffer, buffer_string, self.languages);

        // field: description, type: String
        if (!is_string(self.description)) show_error($"{_where} :: self.description expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.description));
        buffer_write(_buffer, buffer_string, self.description);

        // field: build_epoch, type: Float64
        if (!is_numeric(self.build_epoch)) show_error($"{_where} :: self.build_epoch expected number", true);
        buffer_write(_buffer, buffer_f64, self.build_epoch);

        // field: node_count, type: Float64
        if (!is_numeric(self.node_count)) show_error($"{_where} :: self.node_count expected number", true);
        buffer_write(_buffer, buffer_f64, self.node_count);

        // field: record_size, type: Int32
        if (!is_numeric(self.record_size)) show_error($"{_where} :: self.record_size expected number", true);
        buffer_write(_buffer, buffer_s32, self.record_size);

        // field: binary_format, type: String
        if (!is_string(self.binary_format)) show_error($"{_where} :: self.binary_format expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.binary_format));
        buffer_write(_buffer, buffer_string, self.binary_format);

        // field: file_size, type: Float64
        if (!is_numeric(self.file_size)) show_error($"{_where} :: self.file_size expected number", true);
        buffer_write(_buffer, buffer_f64, self.file_size);

    }
}

/**
 * @func __MaxMindMetadata_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.MaxMindMetadata}
 * @ignore
 */
function __MaxMindMetadata_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new MaxMindMetadata();
    with (_inst)
    {
        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: database_type, type: String
        buffer_read(_buffer, buffer_u32);
        self.database_type = buffer_read(_buffer, buffer_string);

        // field: ip_version, type: Int32
        self.ip_version = buffer_read(_buffer, buffer_s32);

        // field: languages, type: String
        buffer_read(_buffer, buffer_u32);
        self.languages = buffer_read(_buffer, buffer_string);

        // field: description, type: String
        buffer_read(_buffer, buffer_u32);
        self.description = buffer_read(_buffer, buffer_string);

        // field: build_epoch, type: Float64
        self.build_epoch = buffer_read(_buffer, buffer_f64);

        // field: node_count, type: Float64
        self.node_count = buffer_read(_buffer, buffer_f64);

        // field: record_size, type: Int32
        self.record_size = buffer_read(_buffer, buffer_s32);

        // field: binary_format, type: String
        buffer_read(_buffer, buffer_u32);
        self.binary_format = buffer_read(_buffer, buffer_string);

        // field: file_size, type: Float64
        self.file_size = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __MaxMindResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.MaxMindResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __MaxMindResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: found, type: Bool
        if (!is_bool(self.found)) show_error($"{_where} :: self.found expected bool", true);
        buffer_write(_buffer, buffer_bool, self.found);

        // field: ip, type: String
        if (!is_string(self.ip)) show_error($"{_where} :: self.ip expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.ip));
        buffer_write(_buffer, buffer_string, self.ip);

        // field: network, type: String
        if (!is_string(self.network)) show_error($"{_where} :: self.network expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.network));
        buffer_write(_buffer, buffer_string, self.network);

        // field: continent_code, type: String
        if (!is_string(self.continent_code)) show_error($"{_where} :: self.continent_code expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.continent_code));
        buffer_write(_buffer, buffer_string, self.continent_code);

        // field: continent_name, type: String
        if (!is_string(self.continent_name)) show_error($"{_where} :: self.continent_name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.continent_name));
        buffer_write(_buffer, buffer_string, self.continent_name);

        // field: country_iso, type: String
        if (!is_string(self.country_iso)) show_error($"{_where} :: self.country_iso expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.country_iso));
        buffer_write(_buffer, buffer_string, self.country_iso);

        // field: country_name, type: String
        if (!is_string(self.country_name)) show_error($"{_where} :: self.country_name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.country_name));
        buffer_write(_buffer, buffer_string, self.country_name);

        // field: is_in_european_union, type: Bool
        if (!is_bool(self.is_in_european_union)) show_error($"{_where} :: self.is_in_european_union expected bool", true);
        buffer_write(_buffer, buffer_bool, self.is_in_european_union);

        // field: registered_country_iso, type: String
        if (!is_string(self.registered_country_iso)) show_error($"{_where} :: self.registered_country_iso expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.registered_country_iso));
        buffer_write(_buffer, buffer_string, self.registered_country_iso);

        // field: subdivision_iso, type: String
        if (!is_string(self.subdivision_iso)) show_error($"{_where} :: self.subdivision_iso expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.subdivision_iso));
        buffer_write(_buffer, buffer_string, self.subdivision_iso);

        // field: subdivision_name, type: String
        if (!is_string(self.subdivision_name)) show_error($"{_where} :: self.subdivision_name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.subdivision_name));
        buffer_write(_buffer, buffer_string, self.subdivision_name);

        // field: city_name, type: String
        if (!is_string(self.city_name)) show_error($"{_where} :: self.city_name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.city_name));
        buffer_write(_buffer, buffer_string, self.city_name);

        // field: postal_code, type: String
        if (!is_string(self.postal_code)) show_error($"{_where} :: self.postal_code expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.postal_code));
        buffer_write(_buffer, buffer_string, self.postal_code);

        // field: latitude, type: Float64
        if (!is_numeric(self.latitude)) show_error($"{_where} :: self.latitude expected number", true);
        buffer_write(_buffer, buffer_f64, self.latitude);

        // field: longitude, type: Float64
        if (!is_numeric(self.longitude)) show_error($"{_where} :: self.longitude expected number", true);
        buffer_write(_buffer, buffer_f64, self.longitude);

        // field: accuracy_radius, type: Int32
        if (!is_numeric(self.accuracy_radius)) show_error($"{_where} :: self.accuracy_radius expected number", true);
        buffer_write(_buffer, buffer_s32, self.accuracy_radius);

        // field: time_zone, type: String
        if (!is_string(self.time_zone)) show_error($"{_where} :: self.time_zone expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.time_zone));
        buffer_write(_buffer, buffer_string, self.time_zone);

        // field: asn, type: Float64
        if (!is_numeric(self.asn)) show_error($"{_where} :: self.asn expected number", true);
        buffer_write(_buffer, buffer_f64, self.asn);

        // field: asn_organization, type: String
        if (!is_string(self.asn_organization)) show_error($"{_where} :: self.asn_organization expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.asn_organization));
        buffer_write(_buffer, buffer_string, self.asn_organization);

        // field: isp, type: String
        if (!is_string(self.isp)) show_error($"{_where} :: self.isp expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.isp));
        buffer_write(_buffer, buffer_string, self.isp);

        // field: organization, type: String
        if (!is_string(self.organization)) show_error($"{_where} :: self.organization expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.organization));
        buffer_write(_buffer, buffer_string, self.organization);

    }
}

/**
 * @func __MaxMindResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.MaxMindResult}
 * @ignore
 */
function __MaxMindResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new MaxMindResult();
    with (_inst)
    {
        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: found, type: Bool
        self.found = bool(buffer_read(_buffer, buffer_bool));

        // field: ip, type: String
        buffer_read(_buffer, buffer_u32);
        self.ip = buffer_read(_buffer, buffer_string);

        // field: network, type: String
        buffer_read(_buffer, buffer_u32);
        self.network = buffer_read(_buffer, buffer_string);

        // field: continent_code, type: String
        buffer_read(_buffer, buffer_u32);
        self.continent_code = buffer_read(_buffer, buffer_string);

        // field: continent_name, type: String
        buffer_read(_buffer, buffer_u32);
        self.continent_name = buffer_read(_buffer, buffer_string);

        // field: country_iso, type: String
        buffer_read(_buffer, buffer_u32);
        self.country_iso = buffer_read(_buffer, buffer_string);

        // field: country_name, type: String
        buffer_read(_buffer, buffer_u32);
        self.country_name = buffer_read(_buffer, buffer_string);

        // field: is_in_european_union, type: Bool
        self.is_in_european_union = bool(buffer_read(_buffer, buffer_bool));

        // field: registered_country_iso, type: String
        buffer_read(_buffer, buffer_u32);
        self.registered_country_iso = buffer_read(_buffer, buffer_string);

        // field: subdivision_iso, type: String
        buffer_read(_buffer, buffer_u32);
        self.subdivision_iso = buffer_read(_buffer, buffer_string);

        // field: subdivision_name, type: String
        buffer_read(_buffer, buffer_u32);
        self.subdivision_name = buffer_read(_buffer, buffer_string);

        // field: city_name, type: String
        buffer_read(_buffer, buffer_u32);
        self.city_name = buffer_read(_buffer, buffer_string);

        // field: postal_code, type: String
        buffer_read(_buffer, buffer_u32);
        self.postal_code = buffer_read(_buffer, buffer_string);

        // field: latitude, type: Float64
        self.latitude = buffer_read(_buffer, buffer_f64);

        // field: longitude, type: Float64
        self.longitude = buffer_read(_buffer, buffer_f64);

        // field: accuracy_radius, type: Int32
        self.accuracy_radius = buffer_read(_buffer, buffer_s32);

        // field: time_zone, type: String
        buffer_read(_buffer, buffer_u32);
        self.time_zone = buffer_read(_buffer, buffer_string);

        // field: asn, type: Float64
        self.asn = buffer_read(_buffer, buffer_f64);

        // field: asn_organization, type: String
        buffer_read(_buffer, buffer_u32);
        self.asn_organization = buffer_read(_buffer, buffer_string);

        // field: isp, type: String
        buffer_read(_buffer, buffer_u32);
        self.isp = buffer_read(_buffer, buffer_string);

        // field: organization, type: String
        buffer_read(_buffer, buffer_u32);
        self.organization = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function maxmind_open (no wrapper is required)


// Skipping function maxmind_close (no wrapper is required)


// Skipping function maxmind_close_all (no wrapper is required)


// Skipping function maxmind_is_valid (no wrapper is required)


// Skipping function maxmind_open_count (no wrapper is required)


/**
 * @param {Real} _db
 * @returns {Struct.MaxMindMetadata}
 */
function maxmind_get_metadata(_db)
{
    var __available__ = __GMMaxMind_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __maxmind_get_metadata(_db, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __MaxMindMetadata_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _db
 * @param {String} _ip
 * @param {String} _lang
 * @returns {Struct.MaxMindResult}
 */
function maxmind_lookup(_db, _ip, _lang)
{
    var __available__ = __GMMaxMind_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _db, type: Int32
    if (!is_numeric(_db)) show_error($"{_GMFUNCTION_} :: _db expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _db);

    // param: _ip, type: String
    if (!is_string(_ip)) show_error($"{_GMFUNCTION_} :: _ip expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_ip));
    buffer_write(__args_buffer__, buffer_string, _ip);

    // param: _lang, type: String
    if (!is_string(_lang)) show_error($"{_GMFUNCTION_} :: _lang expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_lang));
    buffer_write(__args_buffer__, buffer_string, _lang);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __maxmind_lookup(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __MaxMindResult_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function maxmind_lookup_json (no wrapper is required)


// Skipping function maxmind_get_value (no wrapper is required)


// Skipping function maxmind_country_iso (no wrapper is required)


// Skipping function maxmind_country_name (no wrapper is required)


// Skipping function maxmind_country_json (no wrapper is required)


// Skipping function maxmind_last_error_code (no wrapper is required)


// Skipping function maxmind_last_error (no wrapper is required)


// Skipping function maxmind_get_version (no wrapper is required)


/// @ignore
function __GMMaxMind_get_decoders()
{
    static __decoders__ = [
        __MaxMindMetadata_decode,
        __MaxMindResult_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMMaxMind_is_available()
{
    static __available__ = extension_exists("GMMaxMind");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export MaxMindError, MaxMindMetadata, MaxMindResult, maxmind_get_metadata, maxmind_lookup
