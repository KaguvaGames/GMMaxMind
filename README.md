# GMMaxMind

IP geolocation for GameMaker: country, city, subdivision, location, time zone, ASN and ISP lookups from MaxMind DB
files (`.mmdb`: GeoLite2 / GeoIP2 Country, City, ASN, ISP, Anonymous IP...), through
[libmaxminddb](https://github.com/maxmind/libmaxminddb) 1.14.1, MaxMind's own C reader.

- Desktop and mobile: Windows x64, macOS (arm64 + x86_64), Linux x64, Android (arm64-v8a, armeabi-v7a, x86_64), iOS.
- Typical use: a dedicated server looks up each player's address to show flags, pick a region or fill a lobby.
- Lookups take about 1-4 microseconds (country only) or 15-70 microseconds (every field), on the calling thread. Android
  adds GameMaker's own cost per extension call (about 125 microseconds on a Pixel 9, in a debuggable build).
  Opening a database is instant: the file is memory-mapped, not read.
- No database is bundled except MaxMind's tiny **test** databases used by the demo (see
  [Getting a real database](#getting-a-real-database)).

This extension is not made or endorsed by MaxMind. GeoLite2, GeoIP2 and MaxMind are trademarks of MaxMind, Inc.

## When to use it

**A good choice for:**

- Dedicated servers that show a flag or choose a region for each player from their internet address, without asking a web service.
- Fast lookups: 1 to 4 microseconds for a country, with the database file on your own machine.

**Better with something else:**

- The country of the player's own device: GameMaker's os_get_region gives it with no database.
- A real position on a map: an internet address only gives a rough area. Use GMLocation, with the player's permission.
- Projects that can't keep a data file up to date: you need a MaxMind account, and new versions come out every week.

## Status

| Platform | Built | Autotest (112 checks) |
|---|---|---|
| Windows x64 | yes (VS 2022, /W4) | **passes** (2026-12-12) |
| macOS universal | yes (Xcode clang) | **passes** on arm64 (2026-12-12) |
| iOS (xcframework: arm64, simulator arm64 + x86_64) | yes (libmaxminddb inside the .a, checked with `nm`) | **passes** on a real iPhone 13, iOS 27 (2026-12-22) |
| Android arm64-v8a, armeabi-v7a, x86_64 | yes (NDK r27, 16 KB page aligned) | **passes** on a real Pixel 9, Android 17 (2026-12-22) and an arm64 Android 15 emulator (2026-12-12); armeabi-v7a and x86_64 not run |
| Linux x64 | yes (clang 14, Ubuntu 22.04 base) | **passes** on Ubuntu 24.04 (2026-12-12) |
| HTML5 / GX / consoles | no | calls return `undefined` (the wrappers' `extension_exists` guard) |

Never tried: a real GeoLite2 / GeoIP2 database (only MaxMind's test databases), 32-bit ARM and x86_64 Android devices,
the iOS simulator, Linux on ARM.

## Quick start

```gml
// Create (an included file on desktop / iOS; see "Android" below)
db = maxmind_open(working_directory + "GeoLite2-City.mmdb");
if (db < 0) show_debug_message("GeoIP off: " + maxmind_last_error());

// Anywhere
var _r = maxmind_lookup(db, "81.2.69.142", "en");   // ports are fine too: "81.2.69.142:27015", "[2001:db8::1]:27015"
if (_r.found)
{
    show_debug_message(_r.country_iso + " " + _r.country_name + ", " + _r.city_name + " (" + _r.time_zone + ")");
}
else if (_r.error == MaxMindError.NotFound) { /* private / reserved / unknown address */ }

var _iso = maxmind_country_iso(db, ip);              // "GB", or "" (then maxmind_last_error_code() says why)

// Clean Up
maxmind_close(db);
```

## API

Handles and errors share one number: a handle is `> 0`, a failure is a negative `MaxMindError`. Text functions return
`""` when there is nothing to return; `maxmind_last_error_code()` then says why (`Ok` with `""` means the record simply
has no such field) and `maxmind_last_error()` gives a message. Structs carry their own `.error`.

| Function | Returns |
|---|---|
| `maxmind_open(path)` | handle, or `FileOpenError` / `InvalidDatabase` / `InvalidArgument` / `TooManyOpen` (64 open at once) |
| `maxmind_close(db)` | `Ok` / `InvalidHandle` |
| `maxmind_close_all()` | closes everything (also runs by itself at game end) |
| `maxmind_is_valid(db)`, `maxmind_open_count()` | bool, count |
| `maxmind_get_metadata(db)` | `MaxMindMetadata`: `database_type`, `ip_version`, `languages`, `description`, `build_epoch`, `node_count`, `record_size`, `binary_format`, `file_size`, `error` |
| `maxmind_lookup(db, ip, lang)` | `MaxMindResult`: `found`, `error`, `ip`, `network` (CIDR), `continent_code/name`, `country_iso/name`, `is_in_european_union`, `registered_country_iso`, `subdivision_iso/name`, `city_name`, `postal_code`, `latitude`, `longitude`, `accuracy_radius` (km), `time_zone`, `asn`, `asn_organization`, `isp`, `organization` |
| `maxmind_lookup_json(db, ip)` | the whole record as JSON (any database type), for `json_parse()` |
| `maxmind_get_value(db, ip, path)` | one field by path: `"country/iso_code"`, `"city/names/de"`, `"subdivisions/0/iso_code"`. Text as is, numbers as text, maps / arrays as JSON; `PathNotFound` when missing |
| `maxmind_country_iso(db, ip)`, `maxmind_country_name(db, ip, lang)`, `maxmind_country_json(db, ip, lang)` | shortcuts (and compatible with GameNetworkingSockets' earlier GMMaxMind) |
| `maxmind_last_error_code()`, `maxmind_last_error()` | the last call's `MaxMindError` and message |
| `maxmind_get_version()` | `"GMMaxMind 1.0.0 (libmaxminddb 1.14.1)"` |

`MaxMindError`: `Ok`, `InvalidHandle`, `InvalidArgument`, `FileOpenError`, `InvalidDatabase`, `InvalidAddress`,
`NotFound`, `PathNotFound`, `IpVersionMismatch` (IPv6 address, IPv4-only database), `LookupFailed` (damaged record),
`OutOfMemory`, `TooManyOpen`.

Notes:
- Addresses are IPv4 / IPv6 text only. Host names are refused (`InvalidAddress`): there is no DNS lookup.
- `lang` is one of the database's languages (`metadata.languages`: GeoLite2 has `de en es fr ja pt-BR ru zh-CN`);
  names fall back to English. Names are UTF-8: draw them with a font that has the glyphs.
- `MaxMindResult` fields a database does not have stay `""` / `0` / `false`: a Country database has no city, an ASN
  database only has `asn` / `asn_organization`. For anything else (Anonymous IP flags, confidence, metro code...),
  use `maxmind_get_value()` or `maxmind_lookup_json()`.
- Numbers above 2^53 (uint64 / uint128 fields, rare) come back as text in JSON so GML doesn't round them; `bytes`
  fields as `"0x..."` hex.

## Getting a real database

The repository ships only MaxMind's **test databases** (`datafiles/*Test*.mmdb`, from
[MaxMind-DB](https://github.com/maxmind/MaxMind-DB), MIT / Apache-2.0). They hold a few made-up records (London
`81.2.69.142`, Milton US `216.160.83.56`, Japan `2001:218::`...) and are only for testing.

For real data:

1. **GeoLite2 (free):** create a MaxMind account at <https://www.maxmind.com/en/geolite2/signup>, then in your account
   generate a **licence key**. Download `GeoLite2-Country`, `GeoLite2-City` and/or `GeoLite2-ASN` in **GeoIP2 Binary
   (.mmdb)** format from the account's download page, or automatically with MaxMind's `geoipupdate` tool
   (<https://github.com/maxmind/geoipupdate>) using your account ID and licence key.
2. **GeoIP2 (paid, more accurate):** same steps with a GeoIP2 subscription.
3. Update the file regularly: MaxMind publishes new versions every week, and the GeoLite2 licence requires using
   current data.
4. Read the GeoLite2 / GeoIP2 licence before shipping a database **inside a game build** that you give to players:
   redistributing the file has its own terms, and GeoLite2 needs an attribution line in your product. The usual
   setup keeps the database on your **server** (where `maxmind_open()` reads it from disk) and sends players only
   the results.

Where to put it:
- **Server / desktop:** anywhere on disk; pass the full path. Included files are at `working_directory + name`.
  GameMaker's Linux builds store included files with lower-case names; `maxmind_open()` falls back to the lower-case
  file name there, so the name you wrote works as is.
- **iOS:** included files are real files: `working_directory + name` works.
- **Android:** included files live inside the APK, which native code cannot open. Copy the file to the save folder
  once, then open the copy:
  ```gml
  var _dst = game_save_id + "GeoLite2-Country.mmdb";
  if (!file_exists(_dst)) { var _b = buffer_load("GeoLite2-Country.mmdb"); buffer_save(_b, _dst); buffer_delete(_b); }
  db = maxmind_open(_dst);
  ```
  (`mm_demo_path()` in the demo does this.) When a game update ships a newer database, copy it again: use a new file
  name, or compare a version you save beside it.

## Demo

`source/GMMaxMind_gml/GMMaxMind.yyp`: a menu and five pages.

1. **Open a database:** open / close each bundled database, read its metadata.
2. **Look up addresses:** type an address or pick one; City, ASN and ISP results side by side, in 8 languages.
3. **JSON and fields:** `maxmind_lookup_json()` and `maxmind_get_value()` with example paths, on any database.
4. **Errors:** every failure case with its return value, error code and message.
5. **Self-test:** the 112 checks of `scr_mm_demo_checks` (known values from MaxMind's test data, every data type,
   errors, the open limit, timing).

### Autotest

Set `GMMM_AUTOTEST=1`, pass `-autotest` on the runner's command line, or build with the `Autotest` configuration (the way
to do it on Android): the demo runs the self-test, visits every
page, saves `mm_autotest_<room>.png` screenshots and `mm_autotest_log.txt` to the save folder, then quits. The last
line is `done RESULT=PASS` or `done RESULT=FAIL (n failed)`.

- Windows: `tools/windows/mm_build.ps1` builds the DLL; `tools/windows/mm_task.ps1` builds the game with Igor and runs
  the autotest in the desktop session (a scheduled task: a game started from SSH has no window).
- macOS: `bash tools/mac/mm_run_mac.sh` builds the dylib, the game (Igor, VM) and runs the autotest with
  `open -n -a "YoYo Runner.app" --args -game ... -autotest`.
- Android: `tools/windows/mm_android.ps1` builds the libraries, `tools/windows/mm_apk.ps1 -Autotest` the APK, and
  `tools/mac/mm_run_emu.sh <apk>` runs it on an emulator and copies the log and screenshots out.

## Building the native libraries

The extension is generated with [extgen](https://github.com/YoYoGames/GM-ExtensionGenerator) from
`source/GMMaxMind_gml/extensions/GMMaxMind/source/spec.gmidl`. Only `spec.gmidl`, `src/` and `third_party/` are hand
written; `code_gen/`, the GML wrappers (`scripts/GMMaxMind_API`), `ExtensionCore_api`, the function list in
`GMMaxMind.yy`, `injections/`, `AndroidSource/Java/code_gen`, `CMakeLists.txt`, `CMakePresets.json` and `cmake/` are
regenerated by `extgen --config config.json`.

libmaxminddb is vendored in `third_party/libmaxminddb` (sources only) and compiled into our library: nothing else to
ship. From `source/GMMaxMind_gml/extensions/GMMaxMind/source`:

| Target | Command | Output |
|---|---|---|
| Windows | `cmake --preset win-x64-release` then `cmake --build --preset win-x64-release` | `GMMaxMind.dll` |
| macOS | `cmake --preset macos-release` then `cmake --build --preset macos-release` | `libGMMaxMind.dylib` (universal) |
| Linux | `cmake --preset linux-clang-x64-release` then `cmake --build --preset linux-clang-x64-release` | `libGMMaxMind.so` |
| Android | `cmake --preset android-<abi>-release` then `cmake --build --preset android-<abi>-release` (`ANDROID_NDK_HOME` set) | `AndroidSource/libs/<abi>/libGMMaxMind.so` |
| iOS | `cmake --preset ios-xcframework-native-release` then `cmake --build out/build/ios-xcframework-native-release --target package_ios_xcframework` | `iOSSourceFromMac/GMMaxMind.zip` (xcframework) |

## Support

GMMaxMind is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licences

- GMMaxMind: free to use, also in games you sell. Your game's credits must say "Uses GMMaxMind by Kaguva Games". See [LICENSE](LICENSE).
- libmaxminddb: Apache License 2.0, (c) MaxMind, Inc. (`third_party/libmaxminddb/LICENSE`, `NOTICE`).
- MaxMind test databases in `datafiles/`: (c) MaxMind, Inc., MIT or Apache-2.0
  (`datafiles/MaxMind-DB-LICENSE-MIT.txt`).
- GeoLite2 / GeoIP2 databases are **not** included and have their own licences from MaxMind.
