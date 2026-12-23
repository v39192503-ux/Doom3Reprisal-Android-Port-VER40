# Asset, backup and release policy

## Keep private/local
Never commit or attach these to public releases:
- Original DOOM 3 retail archives (pak000.pk4 through pak008.pk4).
- doomkey, xpkey, BFG Edition or Resurrection of Evil retail assets.
- reprisal_local.pk4 generated from those archives.
- Saves, personal configs, logs containing private paths or account data.

## Source and licenses
Before mirroring or redistributing the Reprisal source kit, verify COPYING.txt, third-party notices and licenses for art/audio/assets. Keep upstream attribution and license files intact. Do not assume every file has identical redistribution terms.

## Backups
- Preserve supplied original kit and Windows release unchanged.
- Use dated, separate working copies for generated packages and Android integration.
- Back up source patches, build scripts, metadata and checksums to Git.
- Keep binary backups local until redistribution rights and test status are confirmed.
- Never store GitHub tokens, signing keys or credentials in the repository.

## Release rule
Label a file Android-ready only after it is built against the declared host version and tested on an Android device. Until then, publish documentation and source-porting work only.
