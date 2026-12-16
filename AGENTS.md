# Commands

| Command | Description |
|---------|-------------|
| `task check` | Format + lint (clang-format, clang-tidy) |
| `task build` | Check + compile (xmake, ReleaseSmall) |
| `task build-linux` | Build for Linux |
| `task build-windows` | Cross-compile for Windows (mingw-w64) |
| `task run` | Build + launch binary |
| `task run-linux` | Build + launch on Linux |
| `task install-deps` | Install build dependencies (GTK3 + mingw-w64) |
| `task release VERSION=x.y.z` | Generate notes, tag, build, publish to GitHub |

# Conventions

- **Language:** C23, UNICODE (Windows), Win32 API (Windows), GTK3/GIO (Linux)
- **Naming:** `camelBack` functions/vars, `PascalCase` types, `UPPER_CASE` constants
- **Format:** LLVM style, 4-space indent, 120 col, Attach braces, left-aligned pointers
- **Lint:** clang-tidy with warnings-as-errors
- **Build:** xmake (xmake.lua); artifacts are written to `dist/`
- **Tools:** mise manages xmake, gh

# Stack

C → xmake → Win32 (Windows) / GTK3 + GIO + AppIndicator (Linux) → Task/mise

# Platform

- **Windows:** Win32 API, GDI icons, system tray via Shell_NotifyIcon
- **Linux:** GTK3, AppIndicator (libayatana-appindicator-glib), D-Bus (GNOME Session Manager, Mutter IdleMonitor, ScreenSaver), GFileMonitor
- **Cross-platform:** `#ifdef _WIN32` / `#ifdef __linux__` guards in shared source files
