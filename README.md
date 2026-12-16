<h1 align="center">StayAwake</h1>

<p align="center"><em>A lightweight tray utility for managing Windows and Linux power states.</em></p>

<p align="center">
  <a href="https://en.wikipedia.org/wiki/C_(programming_language)"><img src="https://img.shields.io/badge/C-00599C?logo=c&logoColor=white" alt="C"></a>
  <img src="https://img.shields.io/badge/platform-Windows%20%2B%20Linux-0078D6?logo=windows&logoColor=white" alt="Windows and Linux">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MPL--2.0-blue" alt="MPL-2.0"></a>
</p>

StayAwake is a performance-focused, lightweight utility designed to manage system power states with surgical precision. While tools like "DontSleep" offer a wide array of complex features, StayAwake is built for users seeking an absolute minimalist approach — prioritizing a tiny memory footprint and direct system interaction.

Available for **Windows** and **Linux**.

---

## 🛠 How it Works

StayAwake interacts directly with the OS power management APIs to prevent the system from entering sleep or turning off the display.

### Operating Modes

The application features two distinct modes:

| Mode | Visual Indicator | Functionality |
| --- | --- | --- |
| **StayAwake** | **Red icon** | Keeps the system and monitor active indefinitely. |
| **Auto-Off** | **Dark icon with blue fill** | Allows the monitor to turn off after a specific idle period. Fills up in 10% steps as idle time increases. |

In **Auto-Off** mode, the application monitors user activity and once the idle time exceeds the configured limit, it powers down the displays.

### ⚡ Quick Actions

| Action | Interaction | Functionality |
| --- | --- | --- |
| **Toggle Mode** | **Right-click → Switch to ...** | Toggles between StayAwake and Auto-Off mode. |
| **Turn Off Monitor** | **Right-click → Turn Off Monitor** | Immediately blanks the display. |
| **Exit** | **Right-click → Exit** | Clean shutdown with inhibitor release. |

---

## 🖥 Platform Details

### Windows

* **Power Management**: `SetThreadExecutionState` API with `ES_CONTINUOUS`, `ES_SYSTEM_REQUIRED`, `ES_DISPLAY_REQUIRED`.
* **Idle Detection**: `GetLastInputInfo` with a 1-second timer tick.
* **Monitor Off**: `SC_MONITORPOWER` broadcast via `SendMessage`.
* **Tray Icon**: Dynamically rendered with GDI — a monitor silhouette with a blue progress bar in Auto-Off mode.
* **DPI Awareness**: Per-Monitor DPI Aware V2.
* **Autostart**: Self-manages `HKCU\...\Windows\CurrentVersion\Run` registry key.

### Linux

* **Power Management**: `org.gnome.SessionManager.Inhibit` D-Bus with `INHIBIT_IDLE` flag — prevents screen blanking on GNOME (X11 and Wayland).
* **Idle Detection**: D-Bus calls to `org.gnome.Mutter.IdleMonitor.GetIdletime` (GNOME Wayland compatible).
* **Monitor Off**: `org.gnome.ScreenSaver.SetActive(true)` D-Bus — blanks display without forced lock.
* **Tray Icon**: `libayatana-appindicator3` with 12 static PNG icons (11 auto-off fill levels + 1 awake). Auto-detects dark/light mode for correct outline color.
* **File Watching**: `GFileMonitor` for real-time config reload.
* **Autostart**: XDG `~/.config/autostart/stay-awake.desktop`.
* **Single Instance**: `flock()` on a pid file in `$XDG_RUNTIME_DIR`.

---

## ⚙️ Configuration

Settings are stored in a plain-text file:

* **Windows**: `%LOCALAPPDATA%\StayAwake\stay_awake.conf`
* **Linux**: `~/.config/stay-awake/stay_awake.conf`

**File Format**: Two space-separated integers:

1. **Mode**: `0` (StayAwake) or `1` (Auto-Off).
2. **Timeout**: Idle limit in seconds (default: `300`).

---

## 🚀 Deployment & Instance Management

### 📦 Installation via mise

StayAwake is optimized for use with **mise**:

```bash
mise use -g github:TheFranconianCoder/stay-awake
```

### 🐧 Linux runtime dependencies

The Linux binary links **GTK3** and **libayatana-appindicator** dynamically, so these shared libraries must be present on the target system:

```bash
# Ubuntu / Debian 24.04+
sudo apt install libgtk-3-0t64 libayatana-appindicator3-1

# Ubuntu / Debian <= 22.04
sudo apt install libgtk-3-0 libayatana-appindicator3-1
```

`libglib2.0-0`, `libpango`, `libcairo` and the rest of the GTK stack are pulled in automatically as dependencies.

For the tray icon to appear, a StatusNotifier/AppIndicator host is also required:

* **KDE Plasma**: built in.
* **GNOME**: install the [AppIndicator and KStatusNotifierItem Support](https://extensions.gnome.org/extension/615/appindicator-support/) extension.
* **Other DEs**: any implementation of `org.kde.StatusNotifierItem`.

### 🔄 Seamless Updates (Force Takeover)

StayAwake enforces a single instance per platform:

* **Windows**: Named Mutex + `WM_CLOSE` to the old instance.
* **Linux**: `flock()` on `/tmp/stay-awake.pid`; old process is signaled via `SIGTERM`.

### 🔑 Automated Autostart

The application manages its own persistence on every launch:

* **Windows**: Updates the `HKCU\...\Windows\CurrentVersion\Run` registry key.
* **Linux**: Writes/updates `~/.config/autostart/stay-awake.desktop`.

---

## 🏗 Build Instructions

The project is built with **xmake**.

### Prerequisites

**Windows**: mingw-w64 (or MSVC) — no additional dependencies.

**Linux** (Ubuntu/Debian):

```bash
sudo apt install libgtk-3-dev libayatana-appindicator3-dev
```

To cross-compile Windows binaries from Linux, also install the mingw-w64 toolchain:

```bash
sudo apt install gcc-mingw-w64-x86-64 g++-mingw-w64-x86-64
```

### Build

```bash
xmake
```

Or via **mise** + **Task**:

```bash
task build
task install-deps   # installs GTK3 + mingw-w64 on Linux
```

The `xmake.lua` produces stripped, LTO-optimized binaries for a minimal footprint; artifacts are written to `dist/`.

### Cross-compilation

```bash
# Build for Windows from Linux
xmake f -p windows -a x86_64 -y
xmake

# Build for Linux (native)
xmake f -p linux -a x86_64 -y
xmake
```
