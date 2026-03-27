# PXView — Project Context for Claude

## Build (Windows / MSYS2)

```bat
:: Open isolated MinGW64 shell
env-activate.bat

:: Inside shell
bash build.sh
```

Or in one shot:
```bat
env-activate.bat bash build.sh
```

Output: `build.dir/PXView.exe`

**Incremental rebuild** (skip cmake configure):
```bash
cd build.dir && ninja -j$(nproc 2>/dev/null || echo 4)
```

**Clean rebuild**:
```bash
rm -rf build.dir && bash build.sh
```

**Package** (after build):
```bash
bash package.sh
```

## Build Environment

- MSYS2 root: `D:\workspace\build-env\msys2` (isolated, not on system PATH)
- Toolchain: MinGW64 GCC 15.x, CMake 4.x, Ninja
- C++ standard: C++11 / C99
- Qt version: Qt5 (auto-detected; force Qt6 with `-DQT_VERSION_FORCE=6`)
- Windows: static linking auto-enabled (`STATIC_PKGDEPS_LIBS=TRUE`)
- **No MSVC support** — GCC/MinGW only

## Directory Structure

```
PXView/src/         # Qt application (appcore, view, dialogs, data, decode, dock)
libsigrok/          # Hardware driver backend (C)
  hardware/DSL/     # DreamSourceLab devices
  hardware/pxlogic/ # PX Logic 16 series
libsigrokdecode/    # Protocol decoders (Python-based)
common/             # Shared: minizip, xlog, alloc
CMake/              # Custom FindFFTW.cmake, FindLibUSB.cmake
lang/               # i18n resources
```

## Key Files

| File | Purpose |
|------|---------|
| `CMakeLists.txt` | Root build config — version, deps, platform flags |
| `PXView/src/config.h` | **Hardcoded** version (takes precedence over cmake-generated); must update manually |
| `PXView/src/config.h.in` | Version template for cmake-generated config.h (shadowed by above on Windows) |
| `build.sh` | Full configure + build script |
| `env-activate.bat` | MSYS2 environment activator |
| `package.sh` | Packaging script — produces `dist/PXView-<ver>/` portable folder |

## CMake Options

| Option | Default | Notes |
|--------|---------|-------|
| `CMAKE_BUILD_TYPE` | `Release` | Also: `Debug`, `RelWithDebInfo` |
| `QT_VERSION_FORCE` | auto | Set `"6"` to force Qt6 |
| `DISABLE_WERROR` | `FALSE` | Set `TRUE` to suppress `-Werror` |
| `CMAKE_PREFIX_PATH` | `/mingw64` | Qt/Boost lookup path on Windows |

## Gotchas

- `env-activate.bat` requires `MSYSTEM=MINGW64` before calling `bash --login`; without it cmake/ninja are not on PATH
- Testing `.bat` → MSYS2 bash via `cmd.exe /c` inside Claude Code Bash tool swallows stdout; invoke bash directly: `MSYSTEM=MINGW64 /path/to/bash.exe --login -c "cd '/posix/path' && cmd"`
- `pkg-config` is provided by `pkgconf` in MSYS2 — do not install `mingw-w64-x86_64-pkg-config` (conflicts with cmake dependency on `pkgconf`)
- `build.sh` auto-detects CMake generator mismatch and wipes `build.dir` if needed
- Protocol decoders require Python 3 dev headers — `libsigrokdecode` links against `libpython3`
- Qt resource/MOC files are generated into `build.dir` at configure time — always run cmake before ninja on a fresh checkout
- DPI handling was overhauled in v1.4.9 — avoid reverting `appcore/` window drag logic
- **Version update**: change version in BOTH `CMakeLists.txt` AND `PXView/src/config.h` — the static `config.h` shadows cmake-generated and is what the About dialog reads
- **Packaging DLLs**: `build.dir` has no DLLs after a clean build; `package.sh` sources all runtime DLLs from `/mingw64/bin/` explicitly
- **Windows resource paths**: `AppConfig::GetAppDataDir()` returns exe dir on Windows — `lang/`, `decoders/`, `res/`, `demo/` must sit alongside the exe, not under `share/PXView/`
- **SVG icons require `iconengines/qsvgicon.dll`** and `Qt5Svg.dll` — without them all toolbar icons are blank
- **`windeployqt-qt5.exe`** exits non-zero in this MSYS2 env; do not rely on it — copy Qt plugins manually (see `package.sh`)

## No Automated Tests

No unit test suite exists. Validation is manual (UI + hardware integration).
