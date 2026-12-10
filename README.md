# wenmar

`wenmar` is the client for [Wenmar Pro](https://app.wenmarpro.com), the shop management system
for repair shops: the terminal client the shop works in (`wenmar tui`) and a command line
for scripts and coding agents. This repository holds **releases only**: prebuilt binaries,
their checksums, the install scripts and the documents below. The source code is private.

## Install

The owner's computers page (`https://app.wenmarpro.com/account/stations`, "Add a computer")
makes a one-time pairing code and shows one line with it in. It installs `wenmar` and pairs
this computer with the shop. The shop's computers use the desktop app (Wenmar Pro); a
computer that keeps the FoxPro view also gets a "Wenmar Pro Terminal" shortcut. Without a pairing code:

Linux and macOS:

```sh
curl -fsSL https://raw.githubusercontent.com/wenmar-pro/wenmar/main/install.sh | sh
```

Windows (PowerShell, Windows 10 1803 or later):

```powershell
irm https://raw.githubusercontent.com/wenmar-pro/wenmar/main/install.ps1 | iex
```

With [mise](https://mise.jdx.dev):

```sh
mise use -g github:wenmar-pro/wenmar
```

Then sign this computer in to the shop and open the terminal client:

```sh
wenmar setup
wenmar tui
```

Both install scripts download from this repository's
[releases](https://github.com/wenmar-pro/wenmar/releases) and refuse to install
unless the file matches the release's `SHA256SUMS`. Read them first if you like:
[install.sh](install.sh), [install.ps1](install.ps1). [install-desktop.sh](install-desktop.sh) installs the Mac desktop app.

Options (environment variables):

| Variable | Meaning | Default |
|---|---|---|
| `WENMAR_VERSION` | Install this version, e.g. `0.2.0` | the latest release |
| `WENMAR_INSTALL_DIR` | Where to put `wenmar` | `~/.local/bin`, or `%LOCALAPPDATA%\Programs\wenmar` on Windows |
| `WENMAR_PAIR` | A pairing code from the shop's owner (it works once, for one hour): also pair this computer with the shop | not set: run `wenmar setup` |
| `WENMAR_VIEW` | `foxpro` or `modern`: the view of `wenmar tui` (with `WENMAR_PAIR`) | `modern` |
| `WENMAR_SHORTCUT` | Set to add a "Wenmar Pro Terminal" shortcut to the desktop (and the Linux applications menu) | only with `WENMAR_VIEW=foxpro` |
| `WENMAR_NO_SHORTCUT` | Set to make no shortcut, even with `WENMAR_SHORTCUT` or the FoxPro view | not set |

## Update

```sh
wenmar upgrade            # install the newest release
wenmar upgrade --check    # only report whether one exists
wenmar upgrade --version 0.2.0   # install an exact version (also rolls back)
```

`wenmar upgrade` checks the SHA-256 before it replaces anything. If you installed with
mise, run `mise upgrade github:wenmar-pro/wenmar` instead.

`wenmar upgrade` asks GitHub's API for the latest release. Without a token GitHub
allows 60 requests an hour per network; if a shared office connection uses them up,
wait, or set `GITHUB_TOKEN` to any GitHub token.

## Platforms

Every release has one archive per platform plus `SHA256SUMS`:

| Platform | File |
|---|---|
| Linux x86_64 (glibc 2.17+) | `wenmar-x86_64-unknown-linux-gnu.tar.gz` |
| Linux arm64 (glibc 2.17+) | `wenmar-aarch64-unknown-linux-gnu.tar.gz` |
| macOS Apple silicon | `wenmar-aarch64-apple-darwin.tar.gz` |
| macOS Intel | `wenmar-x86_64-apple-darwin.tar.gz` |
| Windows x86_64 | `wenmar-x86_64-pc-windows-gnu.tar.gz` |

The macOS client builds run on macOS 10.12 (Intel) and macOS 11 (Apple silicon) and later.
The desktop app ([install-desktop.sh](install-desktop.sh)) is Apple silicon only and needs
macOS 12 or later.

Each archive holds a single `wenmar` (or `wenmar.exe`) at its root. To verify by hand:

```sh
sha256sum -c SHA256SUMS --ignore-missing
```

## For coding agents

- [SKILL.md](SKILL.md): how an agent uses `wenmar` (the same text `wenmar skill` prints).
- [commands.json](commands.json): every command, argument and flag (`wenmar commands --json`).
- The HTTP API: `https://app.wenmarpro.com/openapi.json`.

`wenmar setup claude` (or `codex`, `agent`) connects an agent to a shop.

## Help

Run `wenmar help`, or contact Wenmar Pro support. Issues in this repository are not
monitored.
