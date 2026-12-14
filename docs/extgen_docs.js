/**
 * @function_partial maxmind_open
 * @param {String} path
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maxmind_close
 * @param {Real} db
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maxmind_close_all
 * @function_end
 */

/**
 * @function_partial maxmind_is_valid
 * @param {Real} db
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial maxmind_open_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maxmind_get_metadata
 * @param {Real} db
 * @returns {Struct.MaxMindMetadata}
 * @function_end
 */

/**
 * @function_partial maxmind_lookup
 * @param {Real} db
 * @param {String} ip
 * @param {String} lang
 * @returns {Struct.MaxMindResult}
 * @function_end
 */

/**
 * @function_partial maxmind_lookup_json
 * @param {Real} db
 * @param {String} ip
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial maxmind_get_value
 * @param {Real} db
 * @param {String} ip
 * @param {String} path
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial maxmind_country_iso
 * @param {Real} db
 * @param {String} ip
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial maxmind_country_name
 * @param {Real} db
 * @param {String} ip
 * @param {String} lang
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial maxmind_country_json
 * @param {Real} db
 * @param {String} ip
 * @param {String} lang
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial maxmind_last_error_code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maxmind_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial maxmind_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @struct_partial MaxMindMetadata
 * @member {Real} error
 * @member {String} database_type
 * @member {Real} ip_version
 * @member {String} languages
 * @member {String} description
 * @member {Real} build_epoch
 * @member {Real} node_count
 * @member {Real} record_size
 * @member {String} binary_format
 * @member {Real} file_size
 * @struct_end
 */

/**
 * @struct_partial MaxMindResult
 * @member {Real} error
 * @member {Bool} found
 * @member {String} ip
 * @member {String} network
 * @member {String} continent_code
 * @member {String} continent_name
 * @member {String} country_iso
 * @member {String} country_name
 * @member {Bool} is_in_european_union
 * @member {String} registered_country_iso
 * @member {String} subdivision_iso
 * @member {String} subdivision_name
 * @member {String} city_name
 * @member {String} postal_code
 * @member {Real} latitude
 * @member {Real} longitude
 * @member {Real} accuracy_radius
 * @member {String} time_zone
 * @member {Real} asn
 * @member {String} asn_organization
 * @member {String} isp
 * @member {String} organization
 * @struct_end
 */

/**
 * @enum_partial MaxMindError
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member FileOpenError
 * @member InvalidDatabase
 * @member InvalidAddress
 * @member NotFound
 * @member PathNotFound
 * @member IpVersionMismatch
 * @member LookupFailed
 * @member OutOfMemory
 * @member TooManyOpen
 * @enum_end
 */

