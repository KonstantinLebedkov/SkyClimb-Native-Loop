# Optimization: SkyClimb - Native Loop

Source code for [SkyClimb Native Loop](https://www.nexusmods.com/skyrimspecialedition/mods/197784).

Release **2.1.0** provides separate packages for Skyrim **1.6.1170** / SKSE **2.2.8** and Skyrim **1.7.104** / SKSE **2.3.1**. The native plugin moves the idle detection loop out of Papyrus. The quest script handles marker initialization and recovery.

## Build

Windows, Visual Studio with C++23 support, CMake 3.26+ and a static x64 vcpkg dependency prefix are required. Dependency source, licenses and port recipes are included in `ThirdParty`; see [DEPENDENCIES.md](DEPENDENCIES.md).

```powershell
./Build-Native.ps1 -Runtime 1.6.1170 -DependencyRoot C:/dev/vcpkg_installed/x64-windows-static
./Build-Native.ps1 -Runtime 1.7.104 -DependencyRoot C:/dev/vcpkg_installed/x64-windows-static
```

The default build compiles the included CommonLib source. `-PrebuiltSDK path/to/CommonLibSSE.lib` optionally uses a matching static SDK. Use a short build directory with `-BuildDir` if MSBuild encounters Windows path limits. The original native CMake files are retained under `Native`; use the root build adapter for portable paths.

Build the two Papyrus scripts with Python 3:

```powershell
python Tools/rebuild_scripts.py
```

`Papyrus/*.pex.json` contains complete typed instructions, symbols, properties and metadata. The builder emits the baseline and overlay, merges the selected quest functions, preserves the other functions and executes the recovery tests. `SkyClimbQuestScript.psc` is a compilation overlay; installing a PEX compiled directly from that overlay would omit the rest of the quest. The overlay PAS is included for use with separately obtained Creation Kit tools. No compiler binaries are redistributed.

Package a compiled DLL and the generated scripts using the included installer templates:

```powershell
python Tools/package_release.py --runtime 1.7.104 --dll build/1.7.104/Release/SkyClimbIdleNative.dll
```

Use `--runtime 1.6.1170` with the corresponding DLL for the other package.

## Credits and license

SkyClimb: Loki and original contributors. Geometry source: [The-Real-John-Doe/SkyClimb-1170](https://github.com/The-Real-John-Doe/SkyClimb-1170), commit `897c8782be664242891a1aac79c228e0bcf80db7`; its original license is preserved in `Source/Upstream/LICENSE`. Native Loop: EvilCreator.

Native Loop additions are distributed under GPL-3.0-or-later. CommonLib retains its GPL-3.0-or-later license and exceptions; other dependencies retain their original licenses. See [COPYING.txt](COPYING.txt), [EXCEPTIONS.md](EXCEPTIONS.md), and the notices in `ThirdParty` and `Source/Upstream`.
