# Android engine/game ABI compatibility

## Why this was necessary

The Android host is pinned to idTech4A patch v73, while the Android SDK checkout originally used to build the Reprisal game module was still based on patch v70. Updating the SDK's `IDTECH4AMM_ENGINE_PATCH` value alone did not update its C++ interfaces. The game module could compile while still using stale virtual-table layouts against the v73 host.

## Alignment performed

The game build tree was updated to use the v73 host versions of the engine-facing headers and the `idlib` implementation. Reprisal game sources were preserved. The common engine-facing virtual declarations were compared across `renderer`, `sound`, `ui`, `framework`, `sys`, `cm` and `idlib`; no remaining differences were found, apart from the intentional `framework/Game.h` wrapper and its derived Reprisal extension.

The game API header `game/Game.h` matches the host. The Reprisal `idGameEditExt` class remains a derived extension and does not alter the base `idGameEdit` interface used by the host.

Additional source compatibility changes:

- `framework/Game.h` now wraps the host v73 game API and retains the Reprisal-only `idGameEditExt` declaration.
- `idLangDict::GetGuiString` was restored as a non-virtual compatibility helper using the v73 `idLangDict` member layout.
- `ID__DATE__` and `ID__TIME__` uses in Reprisal game code were changed to standard `__DATE__` and `__TIME__` macros.
- The existing `idCommon::SetCallback` virtual slot is already present in v73; `idCommonLocal` now overrides it to dispatch `CB_ReloadImages`. No new base-interface slot or vtable-layout change was introduced. Optional `GetAdditionalFunction` exports remain unavailable.
- The SDK CMake patch identity is set to v73.

## Patches

- `patches/idtech4a-v73-reprisal.patch` applies to the pinned idTech4A host checkout from its repository root.
- `patches/reprisal-sdk-v73-abi.patch` applies to the Reprisal Android game build tree after the Reprisal 1.8.0 source has been overlaid onto the SDK baseline. Apply from the root of that game build tree with `patch -p1`.

The second patch is intentionally large: it carries the v73 engine-facing header/idlib updates needed to prevent a v70/v73 interface mismatch. It does not include retail game archives.

## Validation boundary

The game module rebuilt successfully against the aligned v73 headers, and its dynamic library loaded in a Termux smoke test. This is an ABI/source alignment check, not a substitute for loading the module through `libdoom3.so` in the Android app. Runtime validation remains a release gate.
