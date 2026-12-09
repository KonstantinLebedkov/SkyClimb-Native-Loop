# Release package 2.1.1

One common installer: `Optimization-SkyClimb-Native-Loop-2.1.1.zip`.

Final repack: **December 9, 2026**, version unchanged at **2.1.1**.
Size: **418739 bytes**.
SHA-256: `444f093abdc1413d9e3aa822b37007ec746441af52fb5ca2342e5c664a5763d2`.

Repository/source: **Nexus**. Mod ID: **197784**.
Website: [SkyClimb Native Loop](https://www.nexusmods.com/skyrimspecialedition/mods/197784).
Category: **Patches** (84). A Nexus file ID is separate and is not fabricated.

The repack preserves all six member payloads from the earlier 2.1.1 archive,
including the DLL and both PEX files; ZIP member timestamps use December 9.
`Tools/package_release.py` reproduces this exact archive with the final release
DLL and scripts generated from these sources. No binary ZIP, DLL or PEX is
tracked in the source repository.

Native Vortex 2.10.1 FOMOD parsing and isolated InstallManager metadata checks
verified Nexus provenance, ID, version and the three-file install plan. An actual
installation in a separate portable MO2 2.5.2 profile saved `repository=Nexus`,
`modid=197784`, `version=2.1.1.0` and the correct URL; all three files matched the ZIP.
This does not assert live Vortex import or migration of existing manager rules.
