-- StayAwake — xmake build script
--
-- Platforms:
--   linux   -> GTK3 tray + libayatana-appindicator (system packages via pkg-config)
--   windows -> native Win32 tray (Shell_NotifyIcon) + embedded resources
--
-- Build:
--   xmake                              build for the host (release is the default)
--   xmake f -m debug && xmake          debug build
--   xmake f -p windows -a x86_64 && xmake
--                                      cross-compile for Windows (needs mingw-w64)
--
-- Artifacts are written to ./dist (binary + runtime assets).

add_rules("mode.debug", "mode.release")

set_languages("c23")
set_warnings("all", "extra")

-- Linux system dependencies (resolved through pkg-config on the host)
if is_plat("linux") then
    add_requires("gtk3", { system = true })
    add_requires("pkgconfig::ayatana-appindicator3-0.1")
end

-- Cross-compiling to Windows from a non-Windows host uses the mingw-w64 toolchain
-- (on Linux: `gcc-mingw-w64-x86-64`). To use a self-contained toolchain instead,
-- swap the line below for:
--     add_requires("llvm-mingw")
--     set_toolchains("mingw@llvm-mingw")
if is_plat("windows") and not is_host("windows") then
    set_toolchains("mingw")
end

local plat = get_config("plat") or os.host()
local arch = get_config("arch") or os.arch()

target("StayAwake")
    set_kind("binary")
    set_basename("StayAwake-" .. plat .. "-" .. arch)
    set_targetdir("dist")

    add_files("src/*.c")
    add_includedirs("src")

    -- ReleaseSmall equivalent: -Os, dead-strip and link-time optimization
    if is_mode("release") then
        set_optimize("smallest")
        set_strip("all")
        -- gcc/clang support -flto; native MSVC builds are skipped
        if not (is_plat("windows") and is_host("windows")) then
            add_cflags("-flto")
            add_ldflags("-flto")
        end
    end

    if is_plat("linux") then
        add_defines("_GNU_SOURCE")
        add_packages("gtk3", "pkgconfig::ayatana-appindicator3-0.1")

        -- Icons are loaded relative to the executable, light variants live in light/
        after_build(function(target)
            local dir = target:targetdir()
            local light = path.join(dir, "light")
            os.mkdir(light)
            os.cp("src/icons/*.png", dir)
            os.cp("src/icons/light/*.png", light)
        end)

    elseif is_plat("windows") then
        add_defines("UNICODE", "_UNICODE")
        add_files("resource.rc")
        -- uuid provides the FOLDERID_* known-folder GUIDs (FOLDERID_LocalAppData)
        add_syslinks("user32", "shell32", "kernel32", "gdi32", "ole32", "advapi32", "uuid")
        add_ldflags("-mwindows")
        -- mingw does not translate set_strip("all") into a linker flag
        if not is_host("windows") then
            add_ldflags("-s")
        end

        after_build(function(target)
            os.cp("app_icon.ico", target:targetdir())
        end)
    end
