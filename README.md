# Optimization: SkyClimb - Native Loop

Source code for [SkyClimb Native Loop](https://www.nexusmods.com/skyrimspecialedition/mods/197784).

Release **2.1.1** prevents climbing while crafting, entering text or using furniture. It clears cached climb targets and checks the input state again immediately before animation activation. The native plugin retains the 50 ms idle detection loop and the quest retains initialization recovery. Thanks to **muol** for the detailed bug report.

There is no exact Skyrim version allowlist or numeric SKSE minimum in Native Loop. Required interfaces, matching SKSE/Address Library and compatible dependencies are still necessary. Use the base SkyClimb DLL appropriate for your installed game. Updating from 2.1.0 preserves saved quest variables and properties and does not require a new game; close the game fully and replace the DLL and both scripts together, using a save outside active traversal.

## Build

Windows, Visual Studio with C++23 support, CMake 3.26+ and a static x64 vcpkg dependency prefix are required. Dependency source, licenses and port recipes are included in `ThirdParty`; see [DEPENDENCIES.md](DEPENDENCIES.md).

```powershell
./Build-Native.ps1 -DependencyRoot C:/dev/vcpkg_installed/x64-windows-static
```

The default build compiles the included CommonLib source. `-PrebuiltSDK path/to/CommonLibSSE.lib` optionally uses a matching static SDK. Use a short build directory with `-BuildDir` if MSBuild encounters Windows path limits. Use the root build adapter for portable paths.

Build the two Papyrus scripts with Python 3:

```powershell
python Tools/rebuild_scripts.py
```

`Papyrus/*.pex.json` contains complete baseline/overlay instructions, symbols, properties and metadata. The builder merges the recovery overlay, then `Tools/apply_input_guard.py` inserts the 2.1.1 activation checks and native API declaration. Compared with 2.1.0, the input-guard patch preserves saved variables/properties and every quest function except `OnKeyDown`. `Papyrus/OnKeyDown-2.1.1.psc.txt` is the readable reference for that event. The builder runs 21 recovery scenarios and 37 input/activation scenarios, including the unpatched negative control. Results are written to ignored build directories.

`SkyClimbQuestScript.psc` is a recovery compilation overlay; installing a PEX compiled directly from it would omit the rest of the quest. The overlay PAS is included for use with separately obtained Creation Kit tools. No compiler binaries are redistributed.

Package a compiled DLL and the generated scripts using the included installer templates:

```powershell
python Tools/package_release.py --dll build/native/Release/SkyClimbIdleNative.dll
python Tools/verify_package.py --dll build/native/Release/SkyClimbIdleNative.dll
```

The output is `Output/Optimization-SkyClimb-Native-Loop-2.1.1.zip`. Templates include **Nexus** provenance, mod ID **197784**, the page URL and **Patches** category (84). `Tools/prepare_metadata.py` explicitly maintains these fields. The packager preserves the final December 9 repack's member timestamps; see [RELEASE-PACKAGES.md](RELEASE-PACKAGES.md) for its checksum. Supplying the final release DLL reproduces that ZIP byte for byte; a freshly compiled DLL can differ due to build inputs.

Three CTest cases check gate generations, crafting/text/furniture eligibility and the real DLL's metadata/entry point. Thirty reported Skyrim/SKSE version combinations reach capability checks using an incomplete host; this is not in-game compatibility coverage. Script tests use explicit engine mocks. Native geometry, polling cadence and recovery are unchanged; no new worker, raycast or permanent polling registration is added. CPU/FPS profiling is not claimed.

## Credits and license

SkyClimb: Loki and original contributors. Geometry source: [The-Real-John-Doe/SkyClimb-1170](https://github.com/The-Real-John-Doe/SkyClimb-1170), commit `897c8782be664242891a1aac79c228e0bcf80db7`; its original license is preserved in `Source/Upstream/LICENSE`. Native Loop: EvilCreator.

Native Loop additions are distributed under GPL-3.0-or-later. CommonLib retains its GPL-3.0-or-later license and exceptions; other dependencies retain their original licenses. See [COPYING.txt](COPYING.txt), [EXCEPTIONS.md](EXCEPTIONS.md), and the notices in `ThirdParty` and `Source/Upstream`.
