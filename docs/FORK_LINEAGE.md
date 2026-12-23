# Fork lineage — Doom 3 Reprisal Android Port

## Downstream project
`v39192503-ux/Doom3Reprisal-Android-Port-VER40`

This is the dedicated Reprisal 1.8.0 Android adaptation project. It is maintained separately to keep the Reprisal engine/game patch set and its release process isolated.

## Base Android Doom 3 project
- Repository: https://github.com/glKarin/com.n0n3m4.diii4a
- Pinned host tag: `v1.1.0harmattan73`
- Pinned commit: `ce49510f3b0c04969eab8ebe8238416e84e4f0bb`
- SDK repository: https://github.com/glKarin/idtech4amm_doom3_sdk

## Reprisal source base
- Modding Kit: Doom 3 Reprisal 1.8.0.
- Engine lineage: dhewm3 1.5.5, with Reprisal-specific renderer, physics, gameplay, filesystem and UI changes.
- The port must selectively adapt those changes to the pinned Android runtime. A wholesale source overlay is not safe.

## Important distinction
The owner's `doom-port-V2.1.0` repository concerns DOOM (2016), not Doom 3. It is not the source project for this port.

## GitHub fork metadata
The repository's README and documentation explicitly record this downstream fork lineage. The GitHub integration exposed in this work session does not expose the REST create-fork endpoint, so the native GitHub “forked from” metadata has not been changed. Do not represent the repository as having the native fork banner until GitHub confirms that relationship.
