# WinDirStat-Okabe

An **unofficial** build of [WinDirStat](https://github.com/windirstat/windirstat), made from one pinned upstream
commit (the 2.9.3 release, `SHA` in `.github/workflows/okabe-build.yml`). This repo holds no WinDirStat source, only
the patch, a start test and the build recipe. WinDirStat is GPL; its licence is in the zip, and the source of every
build here is upstream at that commit plus `okabe/windirstat.patch` and `okabe/look.py`.

Not affiliated with or endorsed by the WinDirStat team. The exe is **not signed**, so Windows SmartScreen may warn.

## What is different

- **No download during the build.** Upstream's project file fetches the newest xxHash release without checking it.
  Here xxHash 0.8.3 comes from a pinned commit and its sha256 is checked.
- **Portable.** Settings are in `WinDirStat.ini` beside the exe and not in the registry. The zip holds an empty
  `WinDirStat-first-start.ini`, which becomes that file at the first start. An existing `WinDirStat.ini` is kept, so a
  new version can be unzipped over an old one.
- **Own name and icon colour**, so it can't be mistaken for the official program: the exe is `WinDirStat-Okabe.exe`
  and its icon is teal (#33D5CA) instead of lime. Colours inside the program are unchanged. Builds before `look1` had
  `WinDirStat.exe`; it can be deleted after unzipping a newer build over it.
- **The About window says "Okabe build".**

WinDirStat 2.9.3 has no update check, no telemetry and no network code, so nothing had to be removed for that. The
workflow checks that the exe imports no network library.

## What it does not change

Everything else, including the clean-up actions: they delete files, and some start Windows tools such as DISM or
Disk Clean-up. x64 only; no installer.

## Build

Run the `okabe-build` workflow.
