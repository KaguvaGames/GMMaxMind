package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMMaxMindBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMMaxMind");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__maxmind_open(String path);
    public static native double __EXT_JNI__maxmind_close(double db);
    public static native double __EXT_JNI__maxmind_close_all();
    public static native double __EXT_JNI__maxmind_is_valid(double db);
    public static native double __EXT_JNI__maxmind_open_count();
    public static native double __EXT_JNI__maxmind_get_metadata(double db, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__maxmind_lookup(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native String __EXT_JNI__maxmind_lookup_json(double db, String ip);
    public static native String __EXT_JNI__maxmind_get_value(double db, String ip, String path);
    public static native String __EXT_JNI__maxmind_country_iso(double db, String ip);
    public static native String __EXT_JNI__maxmind_country_name(double db, String ip, String lang);
    public static native String __EXT_JNI__maxmind_country_json(double db, String ip, String lang);
    public static native double __EXT_JNI__maxmind_last_error_code();
    public static native String __EXT_JNI__maxmind_last_error();
    public static native String __EXT_JNI__maxmind_get_version();
}