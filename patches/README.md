# Source patches

Apply `idtech4a-v73-reprisal.patch` from the root of the pinned idTech4A host checkout. Apply `reprisal-sdk-v73-abi.patch` from the root of the Android Reprisal game build tree after the Reprisal 1.8.0 source has been overlaid onto the SDK baseline. Both patches use `patch -p1`.

The SDK patch is intentionally large because it replaces the stale v70 engine-facing headers/idlib source with the v73 host versions required for ABI compatibility. Neither patch contains retail DOOM 3 data archives or signing credentials.
