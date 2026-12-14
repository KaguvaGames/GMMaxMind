package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMMaxMindBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMMaxMindInternal extends RunnerSocial {
    public double __EXT_NATIVE__maxmind_open(String path)
    {
        return __EXT_JNI__maxmind_open(path);
    }
    public double __EXT_NATIVE__maxmind_close(double db)
    {
        return __EXT_JNI__maxmind_close(db);
    }
    public double __EXT_NATIVE__maxmind_close_all()
    {
        return __EXT_JNI__maxmind_close_all();
    }
    public double __EXT_NATIVE__maxmind_is_valid(double db)
    {
        return __EXT_JNI__maxmind_is_valid(db);
    }
    public double __EXT_NATIVE__maxmind_open_count()
    {
        return __EXT_JNI__maxmind_open_count();
    }
    public double __EXT_NATIVE__maxmind_get_metadata(double db, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__maxmind_get_metadata(db, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__maxmind_lookup(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__maxmind_lookup(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public String __EXT_NATIVE__maxmind_lookup_json(double db, String ip)
    {
        return __EXT_JNI__maxmind_lookup_json(db, ip);
    }
    public String __EXT_NATIVE__maxmind_get_value(double db, String ip, String path)
    {
        return __EXT_JNI__maxmind_get_value(db, ip, path);
    }
    public String __EXT_NATIVE__maxmind_country_iso(double db, String ip)
    {
        return __EXT_JNI__maxmind_country_iso(db, ip);
    }
    public String __EXT_NATIVE__maxmind_country_name(double db, String ip, String lang)
    {
        return __EXT_JNI__maxmind_country_name(db, ip, lang);
    }
    public String __EXT_NATIVE__maxmind_country_json(double db, String ip, String lang)
    {
        return __EXT_JNI__maxmind_country_json(db, ip, lang);
    }
    public double __EXT_NATIVE__maxmind_last_error_code()
    {
        return __EXT_JNI__maxmind_last_error_code();
    }
    public String __EXT_NATIVE__maxmind_last_error()
    {
        return __EXT_JNI__maxmind_last_error();
    }
    public String __EXT_NATIVE__maxmind_get_version()
    {
        return __EXT_JNI__maxmind_get_version();
    }
}