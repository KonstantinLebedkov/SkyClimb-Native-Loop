# Build dependency source

The CommonLib source/header snapshot is under `ThirdParty/CommonLib`, with its GPL-3.0-or-later license and exceptions. The plugin does not use MinHook.

| Dependency | Installed release | Upstream source |
| --- | --- | --- |
| fmt | 12.2.0, port 1 | `ThirdParty/fmt/source` |
| spdlog | 1.17.0, port 1 | `ThirdParty/spdlog/source` |
| DirectXTK | may2026 / 2026-05-07, port 1 | `ThirdParty/directxtk/source` |
| DirectXMath | jun2026 | `ThirdParty/directxmath/source` |
| rapidcsv | 8.99 | `ThirdParty/rapidcsv/source` |

Each directory includes full upstream source, license, origin/digest, installed SPDX record and exact installed vcpkg port recipe. fmt requires `fmt-backport-4813.patch`; spdlog requires `spdlog-backport-3541.patch` followed by `spdlog-backport-3543.patch`. The exact patches are under each `vcpkg-port`, verified against the recipe's SHA-512 values. Upstream source remains pristine; apply the port patches when building dependencies, as the recipes do.

The build expects an existing `x64-windows-static` prefix, static MSVC runtime and spdlog external fmt support. Use the features represented in the installed records. Windows SDK/MSVC and Skyrim/Creation Kit tools remain external prerequisites. No proprietary executable or compiler is redistributed.
