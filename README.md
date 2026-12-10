<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://tux-force.github.io/brand/logo-horizontal-dark-bg.png" />
    <img src="https://tux-force.github.io/brand/logo-horizontal-light-bg.png" alt="Tux-Force" width="420" />
  </picture>
</p>

<h1 align="center">xTux</h1>
<p align="center">Play the PC games you own or subscribe to on Linux — with real licenses, no cracks.</p>
<p align="center"><a href="https://tux-force.github.io">Website</a> · <a href="https://github.com/Tux-Force">Tux-Force</a> · soft fork of <a href="https://github.com/xodus-gaming/xodus">Xodus</a></p>

> [!CAUTION]
> This is an unofficial community project - use at your own risk. It is not affiliated with, endorsed by, or sponsored
> by Microsoft or Xbox; all trademarks, product names, and company names or logos mentioned herein are the property
> of their respective owners.

## What is xTux?

xTux is the core of [Tux-Force](https://github.com/Tux-Force): it signs you in with your Microsoft account, fetches
licenses from the Microsoft licensing service, downloads or reuses game packages and starts GDK games in Wine.
Only games your account is entitled to run; there is no license bypass.

xTux is a **soft fork of [Xodus](https://github.com/xodus-gaming/xodus)** by the xodus-gaming community. Everything
here builds on their work. We pull in new upstream code when it is useful; otherwise xTux develops independently
to move faster on everything a complete Linux experience needs. Tux-Force is built with AI and welcomes AI-assisted
contributions (see [CONTRIBUTING](https://github.com/Tux-Force/.github/blob/main/CONTRIBUTING.md)).

### What xTux adds on top of Xodus

- **One install format:** xTux reads and writes the layout of the Windows Xbox app (`Content/` plus the package
  header named by its content id), so `xtux-cli run` starts games straight from a Windows installation (dual boot,
  NTFS) without a second download. `xtux-cli migrate <folder>` moves an older Xodus install into that layout.
- **Bridge for GDK services:** `run` starts a loopback service with a per-run secret that answers what the game's
  xgameruntime needs from Microsoft without handing account tokens to the game:
  - store license tokens (`XStoreQueryLicenseToken`),
  - title-bound, signed Xbox Live tokens (device, title and user token, as on Windows), with relying parties from the
    title's own endpoint table.
- **Game start fixes:** software video decoders for intro videos, identity and license state for xgameruntime,
  games whose entry executable is not encrypted, the Windows package identity for games depending on the Windows App
  Runtime, and the GameInput redistributable a game ships (installed into the prefix at launch). Minecraft for
  Windows runs this way.
- **Controllers:** PlayStation controllers (DualShock 4, DualSense, DualSense Edge) reach games as Xbox gamepads by
  default, the kind XInput and GameInput games understand; per game they can stay PlayStation controllers.
- **Merged upstream pull requests** that are not in Xodus `main` yet (#216, #237, #242, #243, #217, #212, #197, #215).

The matching runtime and Wine changes live in [Tux-Force/xgameruntime](https://github.com/Tux-Force/xgameruntime)
and [Tux-Force/wine](https://github.com/Tux-Force/wine).

## Using xTux

Guides, the compatibility list and downloads are on the website, **https://tux-force.github.io**:

- [Quick start](https://tux-force.github.io/guide/quick-start/) and [installation](https://tux-force.github.io/guide/installation/)
- [Running games](https://tux-force.github.io/guide/running-games/): `xtux-cli list`, `run` by name, Windows installs, `migrate`
- [Sign-in and password prompts](https://tux-force.github.io/guide/sign-in/), [troubleshooting](https://tux-force.github.io/guide/troubleshooting/)
- [Compatibility](https://tux-force.github.io/compatibility/) and [architecture](https://tux-force.github.io/project/architecture/)

`xtux-cli --help` lists all commands. The command line tool is **xTux-cli** (`xtux-cli`), the daemon **xTux-service**
(`xtux-service`) and the graphical front end the **xTux Launcher** (`xtux-launcher`); the core library keeps its
upstream name `xodus`.

## Installing

Every [release](https://github.com/Tux-Force/xTux/releases) ships the same CI-built binaries in several forms
(`x86_64`, each with a `.sha256` checksum). Pick the one for your distribution:

| Distribution | File | Install |
| --- | --- | --- |
| Debian 13+, Ubuntu 24.04+ and derivatives | `xtux_<version>-1_amd64.deb` | `sudo apt install ./xtux_*_amd64.deb` |
| Fedora 40+ | `xtux-<version>-1.x86_64.rpm` | `sudo dnf install ./xtux-*.x86_64.rpm` |
| openSUSE Tumbleweed | `xtux-<version>-1.x86_64.rpm` | `sudo zypper install --allow-unsigned-rpm ./xtux-*.x86_64.rpm` |
| Arch Linux, Manjaro, EndeavourOS | `xtux-<version>-1-x86_64.pkg.tar.zst` | `sudo pacman -U ./xtux-*.pkg.tar.zst` |
| Any distribution (sandboxed) | `xtux-linux-x86_64.flatpak` | `flatpak install --user ./xtux-linux-x86_64.flatpak` |
| Any distribution (single file) | `xtux-<version>-x86_64.AppImage` | `chmod +x xtux-*.AppImage`, then run it |
| Any distribution (manual) | `xtux-<version>-linux-x86_64.tar.gz` | unpack anywhere and run `./xtux-launcher` |

The packages put the binaries into `/usr/lib/xtux` with `xtux-launcher`, `xtux-cli` and `xtux-service` linked
into `/usr/bin`, add the launcher to the application menu and pull in the libraries they need (WebKitGTK 4.1 for
the Microsoft sign-in, OpenSSL 3, D-Bus, fontconfig, xkbcommon, Wayland/X11 and OpenGL). They need glibc 2.39 or
newer. Keep `xtux-service` in the same folder as the other two when you use the archive: the clients start it
from there.

The AppImage brings the libraries of the launcher and the service and needs glibc 2.39 or newer like the packages.
For the Microsoft sign-in it uses the system's WebKitGTK 4.1 (`libwebkit2gtk-4.1-0` on Debian and Ubuntu,
`webkit2gtk4.1` on Fedora, `webkit2gtk-4.1` on Arch). `./xtux-*.AppImage cli <command>` runs the command line tool.
On the first start of each version it copies its programs to `~/.local/share/xtux/appimage/`, because the service
keeps running for downloads and games after the launcher is closed; copies of other versions are removed once
nothing runs from them.

**Wine is not a dependency.** The guided setup of the launcher (or `xtux-cli setup`) downloads the Tux-Force Wine
build into xTux's data folder; a distribution Wine is not used. Games need working Vulkan drivers for DXVK and
VKD3D (Mesa's Vulkan drivers, `mesa-vulkan-drivers` on Debian, Ubuntu and Fedora, `vulkan-radeon` or
`vulkan-intel` on Arch, or the NVIDIA driver), which the packages recommend but do not force. Signing in stores the
account in the desktop keyring (GNOME Keyring, KWallet or another Secret Service provider).

## Launcher features

The current source includes a searchable local library (grid or list), Play/Stop, per-game Wine/prefix/executable/
arguments/environment settings, launch logs and file-based anti-cheat indicators. The Store combines PC Game Pass
and owned-title catalogs with filters, artwork, title details and screenshot galleries.

Supported packages can be installed through a persistent service-owned download queue with pause/resume,
reordering and activity graphs. The CLI shares it via `xtux-cli downloads`. Catalog presence does not establish
an entitlement; Microsoft checks the license when the game starts.

The Updates page checks installed games and DLCs, including Windows Xbox app installs, and updates them in place;
`xtux-cli verify` checks an install against its package (see [Game and DLC updates](docs/Updates.md)). When a game
ends abnormally, the launcher names the cause and a hint, with a button to open the log.

**Cloud saves:** games that save through the GDK (`XGameSave`) keep their saves in step with the Xbox cloud, as on
Windows: saves from a Windows PC or an Xbox are brought in before the game starts, and saves made here are sent
once it has ended. When both sides changed, the newer one wins and the other one is backed up in
`~/.local/state/xtux/save-backups/`; a sync never deletes saves. Saves that differ on both sides and were never
synced are left alone until you pick a side, on the game page (**Cloud saves**) or with `xtux-cli saves resolve <game>
cloud|local`. `xtux-cli saves
list|pull|push <game>` works by hand, and **Settings → Cloud saves** (`cloud_saves = false`) turns syncing off.

**Achievements:** games unlock Xbox achievements themselves; xTux shows them on the game page and with
`xtux-cli achievements <game>`, and as a desktop notification when one is unlocked while a game runs
(**Settings → Achievement notifications**, `achievement_notifications = false` turns it off). In-game
events (`XGameEventWrite`) are uploaded and the in-game achievement page (`XGameUiShowAchievementsAsync`) is answered;
whether events unlock achievements has not been confirmed with a real game yet.

**Delete game…** removes the entire game folder after confirmation, including Windows Xbox app installs and any
saves inside that folder.

On the first start the launcher opens **Welcome to xTux**: "Set everything up" signs in, downloads the
[Tux-Force Wine](https://github.com/Tux-Force/wine/releases) (checked against its SHA-256 file), prepares the prefix
and finds the game folders. `xtux-cli` without a command shows the same state with a menu and runs the setup in
the terminal. Releases also come as a Flatpak (`xtux-linux-x86_64.flatpak`), which brings WebKitGTK for the sign-in.
See [Setup](docs/Setup.md).

Global and per-game settings share `$XDG_CONFIG_HOME/xtux/settings.toml` (normally `~/.config/xtux/settings.toml`).
Per-game overrides are keyed by game folder. `controller = "xbox"` (default) or `"native"` sets how PlayStation
controllers reach games; games of one prefix share the mode, so a change applies once they are all closed. See the [launcher guide](https://tux-force.github.io/guide/launcher/)
for pages, launch options, appearance settings and log locations.

## Launcher screenshots

The xTux Launcher brings your installed games and the Store catalog into one graphical interface.
Account details and personal paths are redacted in these screenshots.

### Library

![xTux Launcher library with installed games, Play buttons and compatibility indicators](docs/screenshots/launcher-library.png)

### Store

![xTux Launcher Store with game covers and Game Pass, Owned and Installed filters](docs/screenshots/launcher-store.png)

### Game details

![xTux Launcher game detail view with artwork, Play button and per-game settings](docs/screenshots/launcher-detail.png)

[Download branded social-media versions](docs/social-media/README.md) of all three screenshots.

## Building

The project structure is as follows.

```
.
├── msixvc / msixvc-common - MSIXVC and XSP package utilities
├── xodus - authentication, tokens and Microsoft API abstractions
├── xtux-games - game layouts, catalog, install queue, prefix setup, launch and bridge logic
├── xtux-protocol - typed requests, responses and events for service protocol v2
├── xtux-cli - command line client
├── xtux-service - daemon owning accounts, downloads and game launches
└── xtux-launcher - Slint graphical client
```

> [!NOTE]
> xtux-service is the integration point for game operations. CLI and launcher use its `XTX2` length-prefixed JSON
> protocol; the older runtime XML messages are still supported on the same socket.

### Prerequisites

- Rust version 1.98 or later
- Right now CLI relies on wry and tao to show a login page. Consult https://docs.rs/wry/latest/wry/#platform-considerations
  (the Flatpak, `packaging/flatpak`, gets WebKitGTK from the GNOME runtime)
- xtux-service relies on `protoc` to compile `proto/` definitions make sure to install it for your platform

### Running

Building all crates in release mode

```bash
cargo build --release --workspace
```

Running cli in debug

```
cargo run --bin xtux-cli -- --help
```

Running xtux-service in debug

```
cargo run --bin xtux-service
```

Running the launcher in debug

```bash
cargo run --bin xtux-launcher
```

Debug and profile `xtux-cli` or `xtux-service` with [tokio-console](https://github.com/tokio-rs/console)

```
RUSTFLAGS="--cfg tokio_unstable" cargo run --bin xtux-cli --features tokio_console
```

> [!WARNING]
> For better performance when decrypting MSIXVC files, the `aes` and `ssse3` features are enabled on `x86_64`,
> and the `aes` feature is enabled on `aarch64`. This means that the program will crash with an illegal instruction
> error when running on a CPU which doesn't support those instructions.
>
> See https://en.wikipedia.org/wiki/AES_instruction_set for a list of compatible CPUs (every processor from
> 2011 onwards should be supported).

## Releases

Work lands in `develop` through pull requests (`feature/*`, `fix/*`, `chore/*`), merged only when CI is green.
`main` is protected and holds released code. A release goes like this:

1. Set the version in `crates/xtux-cli/Cargo.toml` and add `docs/ReleaseNotes-v<version>.md` (in a PR to `develop`).
2. Merge `develop` into `main` with a pull request.
3. Tag the merge commit on `main` with `v<version>` and push the tag.

The CI builds, tests and checks licenses for the tag, then publishes the GitHub release with the CI-built archive,
Flatpak bundle, `.deb`, `.rpm` and Arch packages (installed and started in Debian, Ubuntu, Fedora, openSUSE and Arch
containers first) and their checksums. It refuses tags on commits that are not on `main` and tags that do not match the version.
Versions `0.x` and versions with a suffix (`-rc1`) are marked as pre-releases.

## License

xTux is free software under the GNU General Public License 3.0 ([LICENSE](LICENSE)); the crates taken over from
Xodus are `GPL-3.0-only`, the new xTux crates `GPL-3.0-or-later`. The licenses of all dependencies are listed in
[licenses/THIRD-PARTY-LICENSES.md](licenses/THIRD-PARTY-LICENSES.md) (generated with `scripts/third-party-licenses.sh`,
shipped with every release and shown on the launcher's About page). The CI checks with `cargo deny` (`deny.toml`)
that every dependency has a GPL-3.0 compatible license and comes from a known source. More on the website:
[Licenses](https://tux-force.github.io/project/licenses/).

## Special Thanks

- The [Xodus](https://github.com/xodus-gaming/xodus) team and contributors, on whose work xTux is built

- [XvdTool.Streaming](https://github.com/LukeFZ/XvdTool.Streaming) and [CikExtractor](https://github.com/LukeFZ/CikExtractor) by LukeFZ
