# Android DOOM 3 / Reprisal data layout

The Android app uses the DOOM 3 data root below. The root must contain the original `base/` folder and the separate Reprisal mod folder:

```text
/storage/emulated/0/diii4a/doom3/
├── base/
│   ├── pak000.pk4
│   ├── pak001.pk4
│   ├── ...
│   └── pak008.pk4
└── Doom3Reprisal/
    ├── reprisal.pk4
    └── reprisal_local.pk4
```

## Runtime paths

- `fs_basepath`: `/storage/emulated/0/diii4a/doom3`
- `fs_game`: `Doom3Reprisal`
- `fs_devpath`: `/storage/emulated/0/diii4a/doom3`

The launcher sets `fs_game` to the exact case-sensitive directory name `Doom3Reprisal` and sets `fs_devpath` to the parent data root. The Reprisal filesystem then looks for the local pack under `fs_devpath/Doom3Reprisal/`.

## File ownership and redistribution

- `base/pak000.pk4` through `pak008.pk4` are original commercial DOOM 3 data. The user must supply their own legally obtained copy.
- `Doom3Reprisal/reprisal.pk4` is generated from the Reprisal 1.8.0 source kit. The generated archive's entry payloads match the Windows 1.8.0 release pack.
- `Doom3Reprisal/reprisal_local.pk4` is generated using the user's local base data. It is retail-derived and must remain local/private.
- None of these game-data archives are embedded in the APK or committed to this repository.

Do not put the Reprisal packs in `base/` or in a lowercase `reprisal/` directory. The launcher and filesystem integration expect `Doom3Reprisal/` exactly.
