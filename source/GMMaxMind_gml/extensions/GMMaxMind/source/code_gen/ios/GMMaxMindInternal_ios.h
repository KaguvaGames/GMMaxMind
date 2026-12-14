// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMMaxMindInternal : NSObject
- (double)__EXT_NATIVE__maxmind_open:(char*)path;
- (double)__EXT_NATIVE__maxmind_close:(double)db;
- (double)__EXT_NATIVE__maxmind_close_all;
- (double)__EXT_NATIVE__maxmind_is_valid:(double)db;
- (double)__EXT_NATIVE__maxmind_open_count;
- (double)__EXT_NATIVE__maxmind_get_metadata:(double)db arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__maxmind_lookup:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (char*)__EXT_NATIVE__maxmind_lookup_json:(double)db arg1:(char*)ip;
- (char*)__EXT_NATIVE__maxmind_get_value:(double)db arg1:(char*)ip arg2:(char*)path;
- (char*)__EXT_NATIVE__maxmind_country_iso:(double)db arg1:(char*)ip;
- (char*)__EXT_NATIVE__maxmind_country_name:(double)db arg1:(char*)ip arg2:(char*)lang;
- (char*)__EXT_NATIVE__maxmind_country_json:(double)db arg1:(char*)ip arg2:(char*)lang;
- (double)__EXT_NATIVE__maxmind_last_error_code;
- (char*)__EXT_NATIVE__maxmind_last_error;
- (char*)__EXT_NATIVE__maxmind_get_version;
@end

