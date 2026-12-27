<p align="center"><img src="extras/vlz/brand/vlz-icon-256.png" width="128" height="128" alt="VLZ icon"></p>

<h1 align="center">VLZ</h1>

**VLZ is a personal, open source fork of [VLC media player](https://www.videolan.org/vlc/)**
with a more modern, fluid UI and tuned defaults. Everything that makes VLC great (the engine,
the codecs, "plays everything") is VLC's work. VLZ only reskins and tunes it.

> VLZ is **not** affiliated with or endorsed by VideoLAN. "VLC" and the cone logo are
> trademarks of VideoLAN. VLZ uses its own name and icon for that reason.

## Goals

1. **UI first.** A calmer, more modern Qt/QML interface: consistent spacing, softer surfaces,
   smooth transitions, a refreshed player view and media library.
2. **Performance second.** Faster startup and snappier UI through build flags and defaults
   (LTO, lazy-loaded views) and by not building rarely used modules (see `extras/vlz/vlz.ini`).
3. **Low upkeep.** Small, contained diffs, so a new VLC release merges in with little work.

Features beyond that come later.

## Status

Early. The design is locked in [`DESIGN.md`](DESIGN.md): the Lean direction, the Ripple echo icon and a fully customizable player. The interface
isn't built yet, so the screenshots below are design previews (HTML mock-ups), not the running app.

## Screenshots (design previews)

| Video | Audio |
|---|---|
| ![Player with a video: floating control island and the up-next queue](extras/vlz/screenshots/player-video.png) | ![Player with an audio file: cover art, track details, waveform seek bar and track list](extras/vlz/screenshots/player-audio.png) |
| **Library** | **Settings search** |
| ![Library: resume card and a sortable table](extras/vlz/screenshots/library.png) | ![Settings: searching "gpu" jumps to Hardware decoding](extras/vlz/screenshots/settings-search.png) |

Themes and accents are user-chosen. Here's the library in the Paper theme with the Emerald accent:

![Library in the Paper theme with an emerald accent](extras/vlz/screenshots/library-paper-emerald.png)

Icon files (SVG, PNG from 16 to 512 px, and a Windows `.ico`) are in [`extras/vlz/brand/`](extras/vlz/brand/).

## Download

> [!IMPORTANT]
> **VLZ is not malware.** Windows Defender, SmartScreen or another antivirus may warn about or block the download. For files from our [Releases page](https://github.com/TriptoAfsin/vlz/releases), that is a false positive: they aren't code-signed yet, and security tools often distrust new, unsigned apps.
>
> VLZ is open source, and its downloads are built from this repository's code by GitHub Actions. To be sure you have the real file, compare its SHA-256 with `sha256-<version>.txt` in the same release. [Why aren't the downloads signed?](#why-arent-the-downloads-signed)

Windows x64 and ARM64 builds come from GitHub Actions: see [Releases](https://github.com/TriptoAfsin/vlz/releases) for the setup
and the portable `.7z`. There are no Linux or macOS builds; VLZ is made for Windows.

## Building

VLZ builds the same way VLC does. On Windows that means a mingw-w64 toolchain inside WSL, msys2
or Docker. Start with [`doc/BUILD-win32.md`](doc/BUILD-win32.md). [`VERIFY.md`](VERIFY.md) lists
the exact commands used to check a change.

```sh
# WSL / Linux, cross-compiling for Windows x64, with prebuilt contribs
./extras/package/win32/build.sh -a x86_64 -p -m
# ARM64: needs an LLVM/UCRT toolchain, as in VideoLAN's vlc-debian-llvm-ucrt image
./extras/package/win32/build.sh -a aarch64 -p -m -u -S 0x0A000006
```

## Branches and remotes

| Ref | What it is |
|---|---|
| `main` | VLZ: upstream VLC plus the VLZ changes |
| `master` | Untouched mirror of `upstream/master` |
| `upstream` remote | `https://github.com/videolan/vlc.git` |
| `origin` remote | `https://github.com/TriptoAfsin/vlz.git` |

To take a newer VLC, follow [`UPSTREAM.md`](UPSTREAM.md). VLZ follows pinned 4.0-dev commits until VLC 4.0 ships, then release tags.

## Why aren't the downloads signed?

Code signing costs money every year: Apple charges $99 a year, and Windows certificates usually cost more. VLZ is free, so the downloads on GitHub aren't signed yet. If you'd rather be careful:

Check any download against the SHA-256 checksums published with each release, or build it from source.

Signed downloads on every platform are the plan. [Supporting the project](#support) helps pay for the certificates.

## Support

This project is free and open source. If it saves you time, you can support [Team 21](https://t21.dev) on [Patreon](https://www.patreon.com/triptex). It pays for code signing, app store fees and servers. In Bangladesh? You can support in taka on [SupportKori](https://www.supportkori.com/triptex).

## Credits and license

All credit for the media engine, the codecs and the original interface goes to the
[VideoLAN](https://www.videolan.org) team and VLC's contributors (see [`AUTHORS`](AUTHORS) and
[`THANKS`](THANKS)). The original VLC README is kept at [`README.VLC.md`](README.VLC.md).

VLZ keeps VLC's licensing: the application is **GPLv2 or later** ([`COPYING`](COPYING)), and libVLC is
**LGPLv2.1 or later** ([`COPYING.LIB`](COPYING.LIB)). Every VLZ change is released under the same terms.
The built downloads include LGPLv3 libraries, so as a whole they are under **GPLv3**
([`LICENSE-VLZ.txt`](extras/vlz/licenses/LICENSE-VLZ.txt)). Each release has the complete source as `VLZ-<version>-source.tar`.

VLZ doesn't include libdvdcss, so it plays DVDs without copy protection only.
