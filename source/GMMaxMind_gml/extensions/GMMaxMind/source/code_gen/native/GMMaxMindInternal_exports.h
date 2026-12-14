// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

GMEXPORT double __EXT_NATIVE__maxmind_open(char* path);
GMEXPORT double __EXT_NATIVE__maxmind_close(double db);
GMEXPORT double __EXT_NATIVE__maxmind_close_all();
GMEXPORT double __EXT_NATIVE__maxmind_is_valid(double db);
GMEXPORT double __EXT_NATIVE__maxmind_open_count();
GMEXPORT double __EXT_NATIVE__maxmind_get_metadata(double db, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__maxmind_lookup(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT char* __EXT_NATIVE__maxmind_lookup_json(double db, char* ip);
GMEXPORT char* __EXT_NATIVE__maxmind_get_value(double db, char* ip, char* path);
GMEXPORT char* __EXT_NATIVE__maxmind_country_iso(double db, char* ip);
GMEXPORT char* __EXT_NATIVE__maxmind_country_name(double db, char* ip, char* lang);
GMEXPORT char* __EXT_NATIVE__maxmind_country_json(double db, char* ip, char* lang);
GMEXPORT double __EXT_NATIVE__maxmind_last_error_code();
GMEXPORT char* __EXT_NATIVE__maxmind_last_error();
GMEXPORT char* __EXT_NATIVE__maxmind_get_version();

