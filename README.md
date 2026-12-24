# WinDirStat-Okabe

An **unofficial** build of [WinDirStat](https://github.com/windirstat/windirstat), made from one pinned upstream
commit (the 2.9.3 release, `SHA` in `.github/workflows/okabe-build.yml`). This repo holds no WinDirStat source, only
the patch, a start test and the build recipe. WinDirStat is GPL; its licence is in the zip, and the source of every
build here is upstream at that commit plus `okabe/windirstat.patch`.

Not affiliated with or endorsed by the WinDirStat team. The exe is **not signed**, so Windows SmartScreen may warn.

## What is different

- **No download during the build.** Upstream's project file fetches the newest xxHash release without checking it.
  Here xxHash 0.8.3 comes from a pinned commit and its sha256 is checked.
- **Portable.** The zip has an empty `WinDirStat.ini` beside the exe, so settings stay there and not in the registry.
- **The About window says "Okabe build".**

WinDirStat 2.9.3 has no update check, no telemetry and no network code, so nothing had to be removed for that. The
workflow checks that the exe imports no network library.

## What it does not change

Everything else, including the clean-up actions: they delete files, and some start Windows tools such as DISM or
Disk Clean-up. x64 only; no installer.

## Build

Run the `okabe-build` workflow.
