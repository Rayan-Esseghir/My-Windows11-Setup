# My Windows 11 Setup

A complete guide to my Windows 11 customization: a tiling window manager, a custom status bar, a pastel **Catppuccin Mocha** terminal, a set of terminal games and tools, and all the little tweaks that make it clean and productive.

<div align="center">
<img src="images/desktop.jpg" width="100%" alt="My Windows 11 desktop"/>
</div>

## Table of Contents

- [Gallery](#gallery)
- [What's in this setup](#whats-in-this-setup)
- [Quick install (recommended)](#quick-install-recommended)
- [Manual installation](#manual-installation)
- [YASB 3.0 (dev build)](#yasb-30-dev-build-manual-install)
- [Keybindings](#keybindings)
- [Terminal scripts and games](#terminal-scripts-and-games)
- [Windows tweaks](#windows-tweaks)
- [Startup automation](#startup-automation)
- [Color palette](#color-palette)
- [Repo structure](#repo-structure)
- [Updating this repo](#updating-this-repo)
- [Troubleshooting](#troubleshooting)
- [Credits](#credits--helpful-resources)
- [License](#license)

---

## Gallery

<div align="center">
<img src="images/yasb.png" width="100%" alt="YASB status bar"/>
<br><sub>YASB 2 status bar (set up by <code>install.ps1</code>)</sub>
<br><br>
<img src="images/yasb3_bar.png" width="100%" alt="YASB 3.0 status bar with the Felidbar theme"/>
<br><sub>YASB 3.0 status bar (Felidbar theme, <a href="#yasb-30-dev-build-manual-install">manual install</a>)</sub>
</div>

### Tiling layouts (Komorebi)

<div align="center">
<img src="images/bsp.jpg" width="32%" alt="BSP layout"/>
<img src="images/Grid.jpg" width="32%" alt="Grid layout"/>
<img src="images/wstack.jpg" width="32%" alt="Ultrawide stack layout"/>
<br><sub>BSP &nbsp;·&nbsp; Grid &nbsp;·&nbsp; Ultrawide stack (W-STACK)</sub>
</div>

### YASB popups

<div align="center">
<img src="images/weather.png" width="32%" alt="Weather card"/>
<img src="images/calendar.png" width="32%" alt="Calendar"/>
<img src="images/power_menu.png" width="32%" alt="Power menu"/>
<br><sub>Weather &nbsp;·&nbsp; Calendar &nbsp;·&nbsp; Power menu</sub>
</div>

### Wallpapers, launcher and terminal

<div align="center">
<img src="images/wallpapers.jpg" width="49%" alt="Wallpaper gallery"/>
<img src="images/flow_luncher.jpg" width="49%" alt="Flow Launcher"/>
<br><sub>Wallpaper gallery (<code>Alt + W</code>) &nbsp;·&nbsp; Flow Launcher (<code>Alt + Space</code>)</sub>
<br><br>
<img src="images/terminal.jpg" width="100%" alt="Windows Terminal with Fastfetch and the Minimal prompt"/>
<br><sub>Windows Terminal with Fastfetch and the Minimal prompt</sub>
<br><br>
<img src="images/cava_clock_kotofetch.jpg" width="100%" alt="Cava, the terminal clock and kotofetch"/>
<br><sub>Cava, the terminal clock and kotofetch</sub>
</div>

### Scripts and games showcase

<div align="center">
<img src="images/terminal-games.jpg" width="100%" alt="Nine terminals in a Komorebi Grid layout running the launcher and terminal games"/>
<br><sub>Nine terminals in the Grid layout: the launcher, games, animations and tools, all running at once</sub>
<br><br>
<img src="images/life_rain_weather_stars.jpg" width="49%" alt="Life, Rain, Weather and Stars scripts"/>
<img src="images/aquarium_cmatrix_donut_pipes_lavat_fire.png" width="49%" alt="Aquarium, CMatrix, Donut, Pipes, Lavat and Fire scripts"/>
<br><sub>Life, Rain, Weather &amp; Stars &nbsp;·&nbsp; Aquarium, CMatrix, Donut, Pipes, Lavat &amp; Fire</sub>
<br><br>
<img src="images/trees.png" width="49%" alt="Garden script growing trees"/>
<img src="images/flowers_planets.png" width="49%" alt="Garden script with flowers and house plants"/>
<br><sub>Garden: trees &nbsp;·&nbsp; flowers &amp; house plants</sub>
</div>

---

## What's in this setup

| Name | Source | Installed with |
| :--- | :--- | :--- |
| Status Bar | [YASB](https://github.com/amnweb/yasb) | Scoop (`extras`) |
| Taskbar Hider | [THide](https://github.com/amnweb/thide) | MSI (GitHub release) |
| Window Manager | [Komorebi](https://github.com/LGUG2Z/komorebi) | Scoop (`extras`) |
| Hotkey Daemon | [whkd](https://github.com/LGUG2Z/whkd) | Scoop (`extras`) |
| Focus Follows Mouse | [Masir](https://github.com/LGUG2Z/masir) | winget |
| App Launcher | [Flow Launcher](https://github.com/Flow-Launcher/Flow.Launcher) | winget |
| Terminal | [Windows Terminal](https://github.com/microsoft/terminal) | winget |
| Prompt | [Oh My Posh](https://ohmyposh.dev/) | winget |
| System Info | [Fastfetch](https://github.com/fastfetch-cli/fastfetch) | winget |
| Japanese Quotes | [kotofetch](https://github.com/hxpe-dev/kotofetch) | Built from source with Cargo (Rust) |
| File Manager (TUI) | [Yazi](https://github.com/sxyazi/yazi) | winget |
| System Monitor (TUI) | [btop4win](https://github.com/aristocratos/btop4win) | Manual (GitHub release) |
| Audio Visualizer | [Cava](https://github.com/karlstav/cava) | winget |
| Fuzzy Finder | [fzf](https://github.com/junegunn/fzf) | winget |
| File Finder | [fd](https://github.com/sharkdp/fd) | winget |
| Smarter `cd` | [zoxide](https://github.com/ajeetdsouza/zoxide) | winget |
| Fast grep | [ripgrep](https://github.com/BurntSushi/ripgrep) | winget |
| Text Editor | [VSCode](https://code.visualstudio.com/) | winget |
| Font | [JetBrainsMono Nerd Font](https://www.nerdfonts.com/) | Oh My Posh / manual |
| Mouse Cursors | [Windows 11 Cursors Concept](https://vsthemes.org/en/cursors/black/36701-windows-11-cursors-concept.html) | Manual |
| Theme | [Catppuccin Mocha](https://github.com/catppuccin/catppuccin) | Config files |

Yazi's optional helpers (`7zip`, `ffmpeg`, `jq`, `fd`, `ripgrep`, `fzf`, `zoxide`, `ImageMagick`) are installed too, so previews and search work properly.

**Optional extras** I also use: [TranslucentTB](https://github.com/TranslucentTB/TranslucentTB) and [Win11 Toggle Rounded Corners](https://github.com/rich-ayr/win11-toggle-rounded-corners).

---

## Quick install (recommended)

> [!WARNING]
> Read the scripts before running them, and back up your own configs first. The installer makes a `.bak` copy of every config file it replaces.

**1. Install Git** (skip if you have it), then open Windows Terminal once:

```powershell
winget install --id Git.Git -e
```

**2. Clone the repo and run the installer** in a **normal** (non-admin) PowerShell window:

```powershell
git clone https://github.com/Rayan-Esseghir/My-Windows11-Setup.git
cd My-Windows11-Setup
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

With no switches you get an interactive menu: toggle one or more items at a time (e.g. `4 5 T`, or `A` for all), cycle the install mode (`M`), prompt style (`S`), PowerShell profile target (`P`), or dry-run preview (`D`), then press **Enter**.

> [!IMPORTANT]
> The installer sets up **YASB 2** only. **YASB 3.0 is not included** because it is still a dev build. To try it, follow the [manual YASB 3.0 steps](#yasb-30-dev-build-manual-install).

### Components

| Component | Apps | Configs |
| :--- | :--- | :--- |
| `Core` | Komorebi, whkd, YASB, Masir, Oh My Posh, Nerd Font | YASB, Komorebi, whkd, app rules |
| `Terminal` | Windows Terminal, Oh My Posh, Fastfetch, Cava, Nerd Font | Terminal, profile, prompt theme, Fastfetch, Cava |
| `Tools` | Yazi, fzf, fd, zoxide, ripgrep, jq, FFmpeg, ImageMagick, 7zip | none |
| `Launcher` | Flow Launcher | Themes |
| `Editor` | VSCode | none |
| `Scripts` | none | Games and tools in `~\Scripts`, plus the `launcher` command |

`Core` and `Tools` use **Scoop** (installed if missing, along with `git` if not already in `PATH`). The other apps come from **winget**.

### Options

| Switch | What it does |
| :--- | :--- |
| `-All` | Installs every component without showing the menu |
| `-Menu` | Opens the interactive menu (even when other switches like `-DryRun` or `-Only` are passed) |
| `-List` | Prints every component and its packages, then exits |
| `-Only A,B` | Installs only these components |
| `-Skip A,B` | Installs everything except these |
| `-DryRun` | Previews every action and file status without changing anything |
| `-Extras` | Also installs TranslucentTB |
| `-HideTaskbar` | Also installs [THide](#hide-the-windows-taskbar-thide) (asks for admin permission; works with `-SkipApps`) |
| `-Style Minimal` / `-Style Classic` | Picks the [prompt style](#step-9-powershell-profile-oh-my-posh-and-fastfetch). **Minimal** is the default |
| `-Shell PS5` / `PS7` / `Both` | Picks which PowerShell profile to update. **PS5** (Windows PowerShell 5.1) is the default |
| `-StartupTask` | Creates the `StartKomorebiYASB` [login task](#startup-automation) |
| `-SkipApps` | Only copies configs |
| `-SkipConfigs` | Only installs apps |

```powershell
.\install.ps1 -List                                            # list components and packages
.\install.ps1 -All -DryRun                                     # preview full install
.\install.ps1 -Menu -DryRun                                    # pick options in menu, preview only
.\install.ps1 -Only Terminal,Scripts                           # just the terminal setup and games
.\install.ps1 -Skip Editor,Launcher -HideTaskbar               # everything else, no taskbar
.\install.ps1 -Only Terminal -SkipApps -Style Classic          # switch prompt style
.\install.ps1 -Only Terminal -SkipApps -Shell Both             # update both PS 5.1 and PS 7 profiles
.\install.ps1 -SkipApps -SkipConfigs -StartupTask              # only create the login task
```

> If PowerShell blocks the script, prefix the command with `powershell -ExecutionPolicy Bypass -File`.

### Safe to run again

- A config is backed up (`.bak-<date>`) and replaced only if its content differs (or if a Windows PowerShell 5.1 profile is missing its UTF-8 BOM). Re-running with `Terminal` and `Scripts` keeps the `launcher` command intact without creating redundant backups. Files in `~\Scripts` are overwritten without a backup.
- `C:\Users\PC` inside configs is replaced with **your** user folder.
- Already-installed Scoop and winget packages are skipped cleanly.
- Windows Terminal settings are detected across Store, Preview, and unpackaged installs.
- A failed step doesn't stop the run. All failures are listed at the end (returning exit code `1`), along with next steps for what you picked.

### Then do these manual steps

1. Open `%USERPROFILE%\.config\yasb\config.yaml` and set your **weather API key** and **wallpapers folder**
2. Install [btop4win](#step-5-btop4win) by hand
3. In Flow Launcher: Settings → Theme → select **Catppuccin_Mocha** (or **Tokyo Night Dark**)
4. Install the [mouse cursors](#step-12-mouse-cursors) (optional)
5. Optional: build [kotofetch](#step-13-kotofetch-optional) for random Japanese quotes in the terminal (it is not part of `install.ps1`)
6. Restart your terminal, then run `.\start-wm.ps1`
7. Create the login task so everything starts at login: `powershell -ExecutionPolicy Bypass -File .\install.ps1 -SkipApps -SkipConfigs -StartupTask` (or add `-StartupTask` to your first run). See [Startup automation](#startup-automation)
8. Type `launcher` to open the scripts menu

---

## Manual installation

Prefer to do it step by step? Here is everything the script does.

### Step 1: Scoop

[Scoop](https://scoop.sh/) is a command-line installer. Run in a normal PowerShell window:

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression

scoop install git 7zip
scoop bucket add extras
```

### Step 2: Komorebi + whkd + YASB (Scoop)

```powershell
scoop install extras/komorebi extras/whkd extras/yasb
```

### Step 3: Everything else (winget)

```powershell
winget install --id LGUG2Z.masir -e
winget install --id Flow-Launcher.Flow-Launcher -e
winget install --id Microsoft.WindowsTerminal -e
winget install --id JanDeDobbeleer.OhMyPosh -e
winget install --id Fastfetch-cli.Fastfetch -e
winget install --id karlstav.cava -e
winget install --id sxyazi.yazi -e
winget install --id junegunn.fzf -e
winget install --id sharkdp.fd -e
winget install --id ajeetdsouza.zoxide -e
winget install --id BurntSushi.ripgrep.MSVC -e
winget install --id jqlang.jq -e
winget install --id Gyan.FFmpeg -e
winget install --id ImageMagick.ImageMagick -e
winget install --id Microsoft.VisualStudioCode -e
```

Close and reopen the terminal after installing so the new commands are found.

### Step 4: Nerd Font

The terminal uses **JetBrainsMono Nerd Font Mono** and YASB uses **JetBrainsMono NFP**. Both come from the same font package.

```powershell
oh-my-posh font install JetBrainsMono
```

Or download `JetBrainsMono.zip` from [nerdfonts.com](https://www.nerdfonts.com/font-downloads), select all the `.ttf` files, right-click → **Install**.

### Step 5: btop4win

Download the latest release from [btop4win releases](https://github.com/aristocratos/btop4win/releases), extract it to `%LOCALAPPDATA%\Programs\btop4win`, and add that folder to your user `PATH`. Then run `btop`.

### Step 6: Komorebi + whkd + Masir

> [!NOTE]
> Masir enables "focus follows mouse" so it works smoothly with Komorebi's tiling.

```powershell
# Komorebi config -> your user folder
Copy-Item .\Komorebi\komorebi.json "$env:USERPROFILE\komorebi.json"

# whkd shortcuts -> .config
New-Item -ItemType Directory -Force "$env:USERPROFILE\.config" | Out-Null
Copy-Item .\Komorebi\whkdrc "$env:USERPROFILE\.config\whkdrc"

# Download Komorebi's per-app rules (applications.json)
komorebic fetch-asc

# Tell Komorebi where its config lives, so it loads on its own after every reboot
setx KOMOREBI_CONFIG_HOME "$env:USERPROFILE"
```

Close and reopen PowerShell after `setx`.

`komorebi.json` points to `C:/Users/PC/applications.json`. **Change `PC` to your own username** (the quick installer does this for you).

Start everything:

```powershell
komorebic start --whkd
masir
```

Stop with `komorebic stop --whkd`. To apply changes to `komorebi.json` without restarting:

```powershell
komorebic replace-configuration "$env:USERPROFILE\komorebi.json"
```

**Floating layer:** `komorebi.json` has `"floating_layer_behaviour": "Float"`, so new windows open floating whenever the current workspace is on the floating layer. Press `Alt + Shift + ;` to switch a workspace between tiling and floating.

#### Updating and comparing community app rules

`komorebic fetch-app-specific-configuration` (alias: `komorebic fetch-asc`) downloads the latest `applications.json` and overwrites your existing file right away. Back it up first if you want to see what changed before applying it:

```powershell
# 1. Back up your current community rules
Copy-Item "$env:USERPROFILE\applications.json" "$env:USERPROFILE\applications.old.json"

# 2. Download the latest community rules
komorebic fetch-app-specific-configuration

# 3. Compare old vs. new (pick one)
code --diff "$env:USERPROFILE\applications.old.json" "$env:USERPROFILE\applications.json"
git diff --no-index "$env:USERPROFILE\applications.old.json" "$env:USERPROFILE\applications.json"
```

Changes to `applications.json` are **not** hot-reloaded, so press `Alt + Shift + O` (or run `komorebic reload-configuration`) to apply them. If an app still acts up, restart Komorebi with `komorebic stop --whkd; komorebic start --whkd`. Once everything looks right, delete the backup:

```powershell
Remove-Item "$env:USERPROFILE\applications.old.json"
```

**Custom rules vs. community rules:**

- Never edit `applications.json` directly—the next `fetch-asc` overwrites it.
- Keep your own overrides and rules for unlisted apps in `komorebi.json`. Fetching community rules never touches `komorebi.json`, and your rules take priority (for example, a `manage_rules` entry overrides a community `floating` rule).
- Available v2 rule categories in `applications.json`: `ignore`, `manage`, `floating`, `transparency_ignore`, `tray_and_multi_window`, `layered`, `object_name_change`, and `slow_application`.
- Once community rules add support for an app you manually configured (such as Claude's `layered` rule), you can remove your manual entry from `komorebi.json` and reload.

### Step 7: YASB (status bar)

> [!NOTE]
> Some stuff in my config might not work if you just copy and paste it. Be sure to add your own API key for the weather widget to work, and update your folder paths.

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.config\yasb" | Out-Null
Copy-Item .\YASB\config.yaml "$env:USERPROFILE\.config\yasb\config.yaml"
Copy-Item .\YASB\styles.css  "$env:USERPROFILE\.config\yasb\styles.css"
```

Then edit `config.yaml`:

| Setting | What to change |
| :--- | :--- |
| `weather` → `api_key` | Your free key from [weatherapi.com](https://www.weatherapi.com/) |
| `weather` → `location` | Your city |
| `wallpapers` → `image_path` | Your wallpapers folder |

Start the bar with `yasbc start`, or reload it with `yasbc reload` (it also watches the config and stylesheet for changes).

**Bar layout:**

| Left | Center | Right |
| :--- | :--- | :--- |
| Komorebi workspaces, active layout, active window | Clock | Cava, weather, RAM, wallpapers, battery, power menu |

Press `Alt + W` to open the wallpaper gallery.

### YASB 3.0 (dev build, manual install)

> [!WARNING]
> YASB 3.0 is **not part of `install.ps1`** because it is still a dev build, so expect bugs and changes. It can't read a YASB 2 `config.yaml`, and not every YASB 2 widget is available yet.

**1. Stop YASB 2 and back up your config** (run from any PowerShell window):

```powershell
yasbc stop
if (Test-Path "$env:USERPROFILE\.config\yasb") {
    Copy-Item "$env:USERPROFILE\.config\yasb" "$env:USERPROFILE\.config\yasb-v2-backup" -Recurse
}
```

If you installed YASB 2 with Scoop, I suggest removing it so the two versions don't clash: `scoop uninstall yasb`.

**2. Install the dev build.** Download `yasb-dev-x64.msi` (or `yasb-dev-aarch64.msi` for ARM) from the [YASB dev release](https://github.com/amnweb/yasb/releases/tag/dev) and run it. WinGet, Scoop and Chocolatey still install YASB 2.

**3. Copy my config** from the repo folder:

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.config\yasb" | Out-Null
Copy-Item ".\YASB 3.0\config\*" "$env:USERPROFILE\.config\yasb" -Recurse -Force
```

**4. Install the addons.** [`YASB 3.0/addons.txt`](YASB%203.0/addons.txt) lists the ones I use. Install each by its ID:

```powershell
yasbc addons install <id>
```

**5. Start the bar** with `yasbc start`.

More help: [YASB 3 docs](https://docs.yasb.dev/dev).

### Hide the Windows taskbar (THide)

[THide](https://github.com/amnweb/thide) is a tiny tool that hides the Windows taskbar, so only the YASB bar is visible. (`install.ps1 -HideTaskbar` does this for you.)

1. Go to the [THide releases page](https://github.com/amnweb/thide/releases/latest).
2. Download the file ending in `x64.msi` and double-click it. It adds `thide` to your `PATH`.
3. Open a **new** PowerShell window and run:

```powershell
thide start              # hide the taskbar
thide enable-autostart   # start THide with Windows
```

Other commands:

| Command | What it does |
| :--- | :--- |
| `thide show` | Show the taskbar |
| `thide hide` | Hide the taskbar |
| `thide toggle` | Switch between shown and hidden |
| `thide stop` | Quit THide and bring the taskbar back |
| `thide disable-autostart` | Stop it starting with Windows |

You can also right-click its tray icon. If your taskbar ever stays hidden by mistake, run `thide stop`.

### Step 8: Windows Terminal

Back up your current file, then copy mine:

```powershell
$dest = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState"
Copy-Item "$dest\settings.json" "$dest\settings.json.bak"
Copy-Item .\Terminal\settings.json "$dest\settings.json"
```

Highlights: Catppuccin Mocha color scheme, acrylic background at 65% opacity, JetBrainsMono Nerd Font Mono at 10pt, Windows PowerShell as the default profile. New windows open at 160 columns × 42 rows, so they look right both full screen and in a Komorebi split.

### Step 9: PowerShell profile, Oh My Posh and Fastfetch

This repo keeps **two prompt styles**, and `install.ps1` can set up either one:

| | **Minimal** (default, what I use now) | **Classic** (my earlier look) |
| :--- | :--- | :--- |
| Prompt | Plain text: folder, `on  branch`, `took 2s` | Rounded colored capsules: OS icon, folder, git, timer |
| Right side | Dim clock | Clock capsule |
| Input line | `❯` (mauve, red after an error) | `╰─❯` (mauve, red after an error) |
| Old prompts | Shrink to `[HH:MM:SS] ❯` (transient prompt) | Stay as they are |
| Fastfetch | **Not** run at startup. Type `fastfetch` when you want it | Runs at startup, after a 150 ms pause so Komorebi can finish tiling the window |
| Theme file | `OhMyPosh/catppuccin_mocha.omp.json` | `OhMyPosh/classic.omp.json` |
| Profile file | `PowerShell/Microsoft.PowerShell_profile.ps1` | `PowerShell/Microsoft.PowerShell_profile.classic.ps1` |

Install a style with the script (both styles are installed to the same live file names, so nothing else changes):

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 -All             # Minimal
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Style Classic   # Classic
```

To **switch style later** without reinstalling any apps, use `-Only Terminal -SkipApps` (add `-Shell PS7` or `-Shell Both` if you use PowerShell 7), then open a new terminal:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Only Terminal -SkipApps -Style Classic
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Only Terminal -SkipApps -Shell Both
```

In both styles the `fastfetch` command in the profile is **width-aware**, so it still looks good in a narrow split window:

| Terminal width | What you get |
| :--- | :--- |
| 152 columns or more | Full layout, logo on the left |
| 98 to 151 columns | Logo on top, info below |
| Less than 98 columns | No logo, info only |
| You pass arguments (e.g. `fastfetch --help`) | Runs the normal Fastfetch with your arguments |

To copy the files by hand (Minimal; for Classic use the two `classic` files, but keep the destination names):

```powershell
$docs = [Environment]::GetFolderPath('MyDocuments')
New-Item -ItemType Directory -Force "$docs\WindowsPowerShell" | Out-Null
Copy-Item .\PowerShell\Microsoft.PowerShell_profile.ps1 "$docs\WindowsPowerShell\Microsoft.PowerShell_profile.ps1"

New-Item -ItemType Directory -Force "$env:USERPROFILE\.config\oh-my-posh","$env:USERPROFILE\.config\fastfetch" | Out-Null
Copy-Item .\OhMyPosh\catppuccin_mocha.omp.json "$env:USERPROFILE\.config\oh-my-posh\"
Copy-Item .\Fastfetch\* "$env:USERPROFILE\.config\fastfetch\"
```

The profile and the Fastfetch config contain paths like `C:/Users/PC/...`. **Replace `PC` with your username** (the quick installer does this for you).

> By default the installer updates **Windows PowerShell 5.1** (`Documents\WindowsPowerShell`). Pass `-Shell PS7` or `-Shell Both` to also update **PowerShell 7** (`Documents\PowerShell`).

**Fastfetch:** a custom planet ASCII logo, with Hardware, Software and System boxes. Wi-Fi and local IP are left out on purpose, so screenshots stay private.

**Optional: `y` wrapper for Yazi.** Add this to your profile so quitting Yazi changes PowerShell to the folder you were browsing:

```powershell
function y {
   $tmp = (New-TemporaryFile).FullName
   yazi.exe @args --cwd-file="$tmp"
   $cwd = Get-Content -Path $tmp -Encoding UTF8
   if ($cwd -and $cwd -ne $PWD.Path -and (Test-Path -LiteralPath $cwd -PathType Container)) {
       Set-Location -LiteralPath (Resolve-Path -LiteralPath $cwd).Path
   }
   Remove-Item -Path $tmp
}
```

> If Yazi previews don't work on Windows, point it to the `file.exe` that ships with Git, then restart your terminal:
> - **Git via winget (default):** `setx YAZI_FILE_ONE "$env:ProgramFiles\Git\usr\bin\file.exe"`
> - **Git via Scoop:** `setx YAZI_FILE_ONE "$env:USERPROFILE\scoop\apps\git\current\usr\bin\file.exe"`

### Step 10: Flow Launcher

```powershell
New-Item -ItemType Directory -Force "$env:APPDATA\FlowLauncher\Themes" | Out-Null
Copy-Item ".\Flow Launcher\Themes\*.xaml" "$env:APPDATA\FlowLauncher\Themes\"
```

Open Flow Launcher (`Alt + Space`) → **Settings → Theme** → select **Catppuccin_Mocha** to match the rest of the setup. **Tokyo Night Dark** is also included.
My full settings are saved in `Flow Launcher\Settings.json` for reference.

### Step 11: Cava (optional config)

Cava is installed with winget (step 3). To use my config:

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.config\cava" | Out-Null
Copy-Item .\Cava\config "$env:USERPROFILE\.config\cava\config"
```

Run `cava` in the terminal while music is playing. The little visualizer in the YASB bar is a separate widget, configured in `YASB/config.yaml` (`cava` section).

### Step 12: Mouse cursors

A clean, modern cursor concept that elevates the desktop look.

* Download the pack from [VSThemes](https://vsthemes.org/en/cursors/black/36701-windows-11-cursors-concept.html).
* Unzip the archive, right-click the `Install.inf` file, and select **Install**.
* Go to Windows Settings > Bluetooth & devices > Mouse > Additional mouse settings > **Pointers** tab, select the scheme, and click **Apply**.

### Step 13: kotofetch (optional)

[kotofetch](https://github.com/hxpe-dev/kotofetch) shows a random Japanese quote in the terminal. It comes with five quote packs: anime, haiku, lyrics, proverbs and yojijukugo. It has no winget package, so it is built from source with Rust. I installed **v0.2.23** on Windows PowerShell 5.1.

> [!NOTE]
> This uses Rust's **GNU** toolchain, so you don't need the Visual Studio C++ Build Tools. With the default MSVC toolchain the build fails with `error: linker 'link.exe' not found`.

**1. Clone the repository** (into your user folder):

```powershell
Set-Location $env:USERPROFILE
git clone https://github.com/hxpe-dev/kotofetch.git
Set-Location .\kotofetch
```

**2. Copy the quote files to `%APPDATA%`:**

```powershell
$quotesDir = Join-Path $env:APPDATA "kotofetch\quotes"
New-Item -ItemType Directory -Force -Path $quotesDir | Out-Null
Copy-Item -Path ".\quotes\*.toml" -Destination $quotesDir -Recurse -Force
```

This copies `anime.toml`, `haiku.toml`, `lyrics.toml`, `proverb.toml` and `yojijukugo.toml` to `%APPDATA%\kotofetch\quotes\`.

**3. Install Rust and switch to the GNU toolchain:**

```powershell
winget install --id Rustlang.Rustup -e
# Restart PowerShell (or refresh PATH), then:
rustup toolchain install stable-x86_64-pc-windows-gnu
rustup default stable-x86_64-pc-windows-gnu
```

**4. Build and install:**

```powershell
Set-Location "$env:USERPROFILE\kotofetch"
cargo install --path .
```

The binary is installed to `%USERPROFILE%\.cargo\bin\kotofetch.exe`, so you can run it from any folder. Check it with `kotofetch --help` or just `kotofetch`.

**Notes:**

* **Config (optional):** `%APPDATA%\kotofetch\config.toml`. In Windows PowerShell 5.1, save it as UTF-8 **without BOM**.
* **Run it at every new terminal (optional):** add `kotofetch` to your PowerShell profile (`notepad $PROFILE`).
* **Cleanup:** once installed, the cloned `kotofetch` folder is not needed to run the command. You can delete it to free the build cache.

---

## Keybindings

All shortcuts live in [`Komorebi/whkdrc`](Komorebi/whkdrc).

| Shortcut | Action |
| :--- | :--- |
| `Alt + Enter` | Open Windows Terminal |
| `Alt + Space` | Flow Launcher |
| `Alt + W` | YASB wallpaper gallery |
| `Alt + Shift + Y` | Open Yazi (file manager) |
| `Alt + Shift + B` | Open btop (system monitor) |
| `Alt + Shift + K` | Open terminal clock (`clock.ps1`) |
| `Alt + Shift + C` | Open Cava (audio visualizer) |
| `Alt + Shift + H` | Focus or launch Helium Browser |
| `Alt + ←↓↑→` | Focus window |
| `Alt + Shift + ←↓↑→` | Move window |
| `Alt + Shift + [` / `]` | Cycle focus previous / next |
| `Alt + Shift + Enter` | Promote window to main |
| `Alt + =` / `Alt + -` | Resize horizontally |
| `Alt + Shift + =` / `-` | Resize vertically |
| `Alt + F` | Toggle floating |
| `Alt + Shift + F` | Toggle monocle |
| `Alt + M` | Toggle maximize |
| `Alt + Shift + M` | Minimize |
| `Alt + Shift + Q` | Close window |
| `Alt + 1…8` | Go to workspace 1…8 |
| `Alt + Shift + 1…8` | Move window to workspace 1…8 |
| `Alt + B` / `V` / `G` / `C` | Layout: BSP / vertical stack / grid / columns |
| `Alt + X` / `Alt + Y` | Flip layout horizontally / vertically |
| `Alt + Q` | Retile |
| `Alt + P` | Pause tiling |
| `Alt + Shift + ;` | Toggle the workspace between tiling and floating layer |
| `Alt + I` | Toggle shortcuts |
| `Alt + O` | Reload whkd |
| `Alt + Shift + O` | Reload Komorebi config |

**Workspaces:** 8 workspaces (I to VIII) with different default layouts: BSP, vertical stack, horizontal stack, ultrawide stack, rows, grid, right-main stack and BSP.

> **Notes:**
> - A commented-out binding for Zen Browser (`Alt + Shift + Z`) is ready in `Komorebi/whkdrc` if you want to enable it later.
> - Depending on whether you installed Helium or Zen for your user or system-wide, verify the executable path in `whkdrc` (`C:\Program Files\...` vs. `%LOCALAPPDATA%\...`).
> - If `Alt + Shift + B` doesn't open `btop` right after updating your user `PATH`, restart `whkd` (or sign out and back in) so it picks up the new `PATH`.

---

## Terminal scripts and games

A collection of interactive, Catppuccin-themed terminal apps and games, written in PowerShell (some use inline C# for faster drawing: `aquarium`, `cmatrix` and `stars` have a pure PowerShell fallback, while `donut`, `fire` and `lavat` rely on the C# renderer). They use 24-bit ANSI escape sequences and zero-flicker grid rendering. They live in [`Scripts/`](Scripts) and `install.ps1` copies them to `C:\Users\YOU\Scripts`.

<div align="center">
<img src="images/terminal-games.jpg" width="100%" alt="Nine terminals in a Komorebi Grid layout running the launcher and terminal games"/>
</div>

### Running them

Open a new terminal and type:

```powershell
launcher                                  # menu with every script
& "$HOME\Scripts\snake.ps1"               # run one directly
& "$HOME\Scripts\clock.ps1" -Seconds      # block clock with seconds (HH:mm:ss)
```

> In Windows PowerShell 5.1, `~\Scripts\snake.ps1` does not work as a command, so use `& "$HOME\Scripts\snake.ps1"` or just type `launcher`.

> They look best in Windows Terminal with the Nerd Font installed and the window at least **68 columns × 22 rows**.

### All scripts

There are **24 scripts** in total:

| Category | Scripts |
| :--- | :--- |
| Menu | `launcher.ps1` |
| Games | `snake.ps1`, `tetris.ps1`, `bomberman.ps1`, `breakout.ps1`, `battleship.ps1`, `tank_arena.ps1`, `typingduel.ps1`, `highway.ps1`, `picopark.ps1` |
| Simulations and animations | `life.ps1`, `aquarium.ps1`, `garden.ps1`, `donut.ps1`, `fire.ps1`, `cmatrix.ps1`, `lavat.ps1`, `pipes.ps1`, `stars.ps1`, `rain.ps1` |
| Tools | `clock.ps1`, `sysmon.ps1`, `weather.ps1`, `typing.ps1` |

The most used ones are documented below.

### `launcher.ps1`: interactive script menu

A keyboard-navigable menu that lists every `.ps1` utility and game in your `Scripts` folder, so you can run, refresh or unblock everything from one place.

| Key | Action |
| :--- | :--- |
| `Up` / `Down` or `K` / `J` | Navigate the script list |
| `Enter` | Launch the selected script |
| `U` | Unblock all `.ps1` files in the scripts folder |
| `R` | Refresh the script list |
| `Q` / `Esc` | Quit |

### `garden.ps1`: animated terminal garden

Grows **61 plants** in your terminal under a changing sky, with weather, wind and wildlife. Plants are split into four groups, and trees can be decorated.

| Group | Plants |
| :--- | :--- |
| **Trees** (33) | Oak, bonsai, pine, palm, willow, cherry, redwood, maple, baobab, crystal and more |
| **Fruit** (8) | Apple, orange, pear, plum, lemon, peach, almond, fig |
| **House plants** (10) | Potted monstera, snake plant, pothos, aloe, jade and more, scaled to your window |
| **Flowers** (10) | Daffodil, iris, daisy, marigold, petunia, zinnia, hydrangea, peony, violet, orchid |

| Key | Action |
| :--- | :--- |
| `I` / `F1` | Show all shortcuts |
| `M` | Plant menu (arrows move, `Tab` or `1`–`4` switches group, `Enter` grows, `Esc` goes back) |
| `1` – `4` | Jump to Trees / Fruit / House plants / Flowers |
| `T` / `P` or `→` / `←` | Next / previous plant in the group |
| `X` | Random plant from any group |
| `R` | Regrow |
| `N` | Choose decorations (trees and fruit trees) |
| `A` / `Z` | Add all / remove all decorations |
| `C` | Cycle leaf color |
| `D` | Time of day: auto, day, night |
| `E` | Weather: clear, rain, snow, storm |
| `W` | Wind strength |
| `G` | Growth speed |
| `F` | Amount of ground flowers and wildlife |
| `L` | Loop: a slideshow with a random plant about every 30 seconds |
| `K` | Background on / off |
| `H` | Hide / show the bottom bar |
| `Q` / `Esc` | Quit |

**Decorations** depend on the tree: a swing, tree house, lanterns, festive lights, hammock, boat, tent, campfire, owl, panda and more. Your choices last until you close the script, and some only appear when the window has room for them.

**Start options:**

```powershell
& "$HOME\Scripts\garden.ps1" -Type cherry -Color sakura
& "$HOME\Scripts\garden.ps1" -Category flowers -Time night -Weather snow
& "$HOME\Scripts\garden.ps1" -Loop -NoHud          # screensaver style
```

| Option | Values (default first) |
| :--- | :--- |
| `-Type` | `oak`, or any plant name (quote names with spaces, e.g. `"snake plant"`) |
| `-Category` | `trees`, `fruit`, `house`, `flowers` (ignored if `-Type` is given) |
| `-Color` | `green`, `sakura`, `autumn`, `lavender`, `teal`, `citrus`, `golden` |
| `-Time` | `auto`, `day`, `night` (`-Night` also works) |
| `-Weather` | `clear`, `rain`, `snow`, `storm` |
| `-GrowSpeed` | `1`; from `0` (instant) to `4` |
| `-Flora` | `5`; from `0` (none) to `10` (jungle) |
| `-Loop`, `-NoBackground`, `-NoHud` | Off unless added |

### `snake.ps1`: multi-mode arcade Snake

A framed start menu, 6 game modes, 3 speed presets, live theme switching, power-ups and per-mode high scores (saved in `.snake_hs.json`).

**Game modes** (pick with `1`–`6`, `Left` / `Right` on the start screen, or `-Mode`):

| Mode | Description |
| :--- | :--- |
| **Classic** | Walled arena with speed that grows over time and combo multipliers |
| **Wrap** | No walls: leave one edge and come out the opposite side |
| **Obstacles** | Random stone blocks (`▒▒`) with a guaranteed safe spawn lane |
| **Blitz 60s** | 60-second time attack: score as much as you can |
| **Portals** | Two linked wormhole pairs, Cyan `()` and Orange `[]`, that keep your momentum |
| **2P Versus** | Local split-keyboard duel. **Player 1:** `WASD`, **Player 2:** arrow keys |

**Pickups and scoring:**

| Pickup | Effect |
| :--- | :--- |
| Food (`<>`) | `+10` points. Eat again within 4.5 s for a combo streak (`x2` to `x6`, `+5` per level) |
| Golden bonus (`**` / `++`) | Timed pickup worth `+30`, doesn't lengthen the snake |
| Slow-Mo orb (`~~`) | Slows movement for 5 seconds |
| Tail trimmer (`==`) | Appears at length 10+, gives `+15` and cuts 3 segments off your tail |

**Customization:**

* **Speed (`S` or `-Speed`):** `Chill` (135 ms), `Normal` (102 ms), `Hyper` (72 ms)
* **Theme (`T` or `-Theme`):** `Emerald`, `Cyber`, `Sunset`, `Lavender`

Start menu:

| Key | Action |
| :--- | :--- |
| `Left` / `Right` or `A` / `D` | Cycle through the 6 modes |
| `1` – `6` | Jump straight to a mode |
| `S` | Cycle speed preset |
| `T` | Cycle color theme |
| `Enter` / `Space` | Start |
| `Q` / `Esc` | Quit |

In game and on the Game Over screen:

| Key | Action |
| :--- | :--- |
| `W` `A` `S` `D` | Steer (Player 1 in 2P Versus, also works in 1P modes) |
| `Arrow Keys` | Steer (Player 2 in 2P Versus, also works in 1P modes) |
| `Space` / `P` | Pause / resume (also freezes the Blitz timer) |
| `T` | Switch theme live |
| `Esc` | Back to the mode menu |
| `R` / `Enter` / `Space` | Retry (Game Over screen) |
| `M` | Back to the mode menu (Game Over screen) |
| `Q` | Quit to the terminal |

### `picopark.ps1`: co-op puzzle platformer

Two cats tied together by a rope have to grab the key and meet at the door. There are **24 stages** with spike pits, walls, spring pads and button-operated bridges. Play with two people on one keyboard, or solo by switching cats.

```powershell
& "$HOME\Scripts\picopark.ps1"
& "$HOME\Scripts\picopark.ps1" -Players 1p -GameMode speedrun -Level 12
```

| Option | Values (default first) |
| :--- | :--- |
| `-Players` | `2p`, `1p` |
| `-GameMode` | `standard`, `speedrun` (shows a timer), `zen` (rope `+2`, spikes bounce you) |
| `-Level` | `1`; up to `24` |

| Menu key | Action |
| :--- | :--- |
| `1` / `2` or `Left` / `Right` | Choose co-op or solo |
| `M` | Cycle game mode |
| `Up` / `Down` or `L` | Choose stage |
| `Enter` / `Space` | Start |
| `Q` / `Esc` | Quit |

| Game key | Action |
| :--- | :--- |
| `A` / `D`, `W` | Move and jump (cat 1) |
| `Left` / `Right`, `Up` | Move and jump (cat 2) |
| `Tab` / `C` | Switch cats (solo, where either set of keys moves the active cat) |
| `R` | Retry the stage |
| `Esc` | Back to the menu |
| `Q` | Quit |

Your best time for each stage is saved in `.picopark_best.json` (Zen runs don't count).

### `sysmon.ps1`: real-time system monitor

A dashboard with Unicode progress meters, sparkline history graphs and a process list.

* **CPU:** total usage with a color-coded bar and history, plus a per-core strip
* **Memory:** used / total GB, percentage meter and history
* **Storage:** used / total capacity for every fixed drive
* **Network:** live download and upload rates (B/s, KB/s or MB/s) with auto-scaling graphs
* **Processes:** PID, CPU %, memory and name, sorted by CPU or memory (shown when the window has room)
* **System info:** computer name, CPU model, uptime and a clock

```powershell
& "$HOME\Scripts\sysmon.ps1" -IntervalMs 500
```

`-IntervalMs` sets the refresh rate: `1000` by default, from `250` to `5000`.

| Key | Action |
| :--- | :--- |
| `Up` / `Down` | Refresh faster / slower, in 250 ms steps |
| `C` / `M` | Sort processes by CPU / memory |
| `Space` | Pause / resume |
| `Q` / `Esc` | Quit |

### `weather.ps1`: terminal weather forecast

An animated ASCII-art dashboard powered by the Open-Meteo geocoding, forecast and air quality APIs. **No API key needed**, and it defaults to **Algiers**.

* **Current conditions:** temperature, feels-like, dew point, humidity, cloud cover, pressure, wind direction, speed and gusts
* **Daily highlights:** sunrise, sunset, max UV index, total precipitation and a practical tip
* **Air quality:** European AQI, PM2.5, PM10 and dust
* **Next 24 hours:** temperature and rain chance graphs
* **5-day outlook:** condition, min / max temperature bars and rain chance

It refreshes automatically every 10 minutes and keeps the last forecast on screen if a refresh fails.

```powershell
& "$HOME\Scripts\weather.ps1" -City London -Fahrenheit
```

| Option | Values (default first) |
| :--- | :--- |
| `-City` | `Algiers`, or any city name |
| `-Fahrenheit` | Off unless added (switches to °F and mph) |

| Key | Action |
| :--- | :--- |
| `R` | Refresh the current city |
| `C` | Enter another city |
| `U` | Switch between °C and °F |
| `Q` / `Esc` | Quit |

> It needs an internet connection to reach `open-meteo.com`, and a window of about **76 columns × 29 rows**. If a city isn't found, press `C` and type its English name.

### `life.ps1`: Conway's Game of Life

A cellular automaton where cells live, die or are born each generation depending on their 8 neighbors:

* A live cell with 2 or 3 live neighbors survives
* An empty cell with exactly 3 live neighbors comes alive
* Every other cell dies or stays empty

The edges wrap around. Press `H` in the game for a live help panel that explains the rules and what is happening right now.

* **Status bar:** state (running, paused, still, loop or empty), generation, population with trend and history graph, board fill, step delay, cursor position and theme
* **Cell colors:** newborn cells are white and cells that just died leave a fading shade
* **Loop detection:** shows when the board stops changing, or repeats with a cycle of up to 60 generations

```powershell
& "$HOME\Scripts\life.ps1" -Color mauve -Density 0.3
```

| Option | Values (default first) |
| :--- | :--- |
| `-Color` | `teal`, `mauve`, `green`, `peach`, `lavender`, `sapphire` |
| `-Density` | `0.25`, the share of cells alive in a random board (`0` to `1`) |

| Key | Action |
| :--- | :--- |
| `H` / `F1` / `?` | Show / hide the help panel |
| `Space` | Start / pause the simulation |
| `N` | Step one generation |
| `Arrow Keys` | Move the cursor |
| `Enter` | Toggle the cell under the cursor |
| `1` / `2` / `3` | Spawn a **Glider** / **Pulsar** / **Gosper Glider Gun** |
| `4` / `5` / `6` | Spawn a **Spaceship** / **R-pentomino** / **Acorn** |
| `R` / `X` | Randomize / clear the grid |
| `T` | Newborn colors and trails on / off |
| `C` | Cycle color theme |
| `+` / `-` | Faster / slower |
| `Q` | Quit |
| `Esc` | Close the help panel, or quit if it is closed |

### `clock.ps1`: block clock

A large, centered clock with **Pomodoro**, **stopwatch**, **countdown** and **world time** features, three digit fonts and a progress bar. Timers keep running when you switch views, and the clock view shows the ones still running. The terminal beeps when a Pomodoro phase or countdown ends.

```powershell
& "$HOME\Scripts\clock.ps1" -Seconds -Font slim -Color teal
& "$HOME\Scripts\clock.ps1" -PomodoroMinutes 50 -BreakMinutes 10
```

| Option | Values (default first) |
| :--- | :--- |
| `-Color` | `lavender`, `rosewater`, `teal`, `mauve`, `sapphire`, `peach`, `green`, `yellow`, `text` |
| `-Font` | `block`, `slim`, `outline` |
| `-PomodoroMinutes` / `-BreakMinutes` | `25` / `5` |
| `-WorldZone` | `UTC`, `"New York"`, `London`, `Paris`, `Tokyo`, `Dubai` (the city `W` shows first) |
| `-Seconds`, `-Hour12`, `-NoDate`, `-Blink`, `-Minimal` | Off unless added |

| Key | Action |
| :--- | :--- |
| `P` / `K` / `N` | Pomodoro / stopwatch / countdown (press again to pause or resume) |
| `X` | Back to the clock |
| `Space` | Start / pause the current timer |
| `R` | Reset the current timer |
| `L` | Lap (stopwatch, shows the last 5 with split times) |
| `Up` / `Down` | Pomodoro `±5` minutes, countdown `±1` minute |
| `Left` / `Right` | Pomodoro `±1` minute |
| `+` / `-` | Pomodoro or countdown `±1` minute |
| `1` / `2` / `3` | Pomodoro presets: 25/5, 50/10, 90/15 |
| `Tab` | Switch between focus and break |
| `W` | Show the world clock and cycle cities |
| `C` / `F` | Cycle color / font |
| `S` / `T` | Seconds / 12 or 24 hour |
| `D` / `G` / `B` | Date / progress bar / blinking colon |
| `H` | Shortcut bar |
| `M` | Zen mode (hide date, bar and shortcuts) |
| `Q` / `Esc` | Quit |

### `aquarium.ps1`: animated aquarium

An ASCII aquarium with solo fish and schools, jellyfish, a food-hunting crab, visiting sharks, kelp, bubbles and a day / night cycle. Larger windows also get a treasure chest and a castle.

| Option | Values (default first) |
| :--- | :--- |
| `-FishCount` | `12`; from `1` to `60` |
| `-Theme` | `catppuccin`, `deepsea`, `coral`, `midnight`, `sunset`, `neon` |
| `-Speed` | `1.0`; from `0.25` to `3.0` |
| `-NoBackground`, `-NoHud` | Off unless added |

| Key | Action |
| :--- | :--- |
| `F` / `D` | Add / remove a fish |
| `V` | Add a school of fish |
| `E` | Feed |
| `B` | Burst of bubbles |
| `S` | Call a shark |
| `J` | Add a jellyfish (at 6 or more, clears them all) |
| `C` | Cycle theme |
| `N` | Time of day: auto, day, night |
| `G` | Light rays and plankton on / off |
| `K` / `H` | Background / status line on / off |
| `Up` / `Down` or `+` / `-` | Faster / slower |
| `Space` | Pause / resume |
| `Q` / `Esc` | Quit |

### `cmatrix.ps1`: Matrix digital rain

Falling character streams with depth (near ones are brighter and faster). The status line hides after a few seconds and returns when you press a control key.

| Option | Values (default first) |
| :--- | :--- |
| `-Color` | `green`, `lavender`, `teal`, `sapphire`, `mauve`, `rosewater`, `red`, `gold`, `rainbow` |
| `-Charset` | `mixed`, `katakana`, `binary`, `hex`, `ascii` |
| `-Density` | `6`; from `1` to `10` |
| `-Speed` | `45` ms per frame, `10` to `150` (lower is faster) |
| `-NoHud` | Off unless added |

| Key | Action |
| :--- | :--- |
| `Up` / `Down` or `+` / `-` | More / less density |
| `Right` / `Left` | Faster / slower |
| `C` / `G` | Cycle color / character set |
| `H` | Pin the status line |
| `R` | Reset |
| `Space` | Pause / resume |
| `Q` / `Esc` | Quit |

### `pipes.ps1`: growing pipes

Colorful pipes that wrap around the screen edges and never overlap. The screen clears when it gets too full.

| Option | Values (default first) |
| :--- | :--- |
| `-Color` | `rainbow`, `mix`, `fire`, `ocean`, `lavender`, `teal`, `sapphire`, `mauve`, `rosewater`, `green`, `peach` |
| `-Style` | `rounded`, `heavy`, `double`, `block`, `ascii` |
| `-Density` | `6`; from `1` to `10` |
| `-Pipes` | `0` (follow density), or an exact count up to `500` |
| `-Speed` | `30` ms per frame, `5` to `150` (lower is faster) |
| `-Trail` | `0` (pipes stay), or keep the last N cells, up to `500` |
| `-Fill` | `55`% of the screen before a reset (when trails are off), `10` to `95` |
| `-Curve` | `18`% chance to turn at each step, `0` to `100` |
| `-NoHud` | Off unless added |

| Key | Action |
| :--- | :--- |
| `Right` / `Left` or `]` / `[` | More / less density |
| `1` – `9`, `0` | Set density 1 to 10 |
| `Up` / `Down` or `+` / `-` | Faster / slower |
| `C` / `S` | Cycle color / style |
| `T` | Cycle trail length: off, 24, 64, 160 |
| `R` / `H` | Reset / status line |
| `Space` | Pause / resume |
| `Q` / `Esc` | Quit |

### `stars.ps1`: warp-speed starfield

A 3D starfield with steering, hyperdrive, warp trails, shooting stars and a twinkling backdrop.

| Option | Values (default first) |
| :--- | :--- |
| `-Stars` | `0` (auto, scales with the window), up to `3000` |
| `-Speed` | `1.0`; from `0.25` to `4.0` |
| `-Palette` | `aurora`, `ocean`, `rose`, `ember`, `mono`, `rainbow` |
| `-NoBackdrop`, `-NoHud` | Off unless added |

| Key | Action |
| :--- | :--- |
| `Up` / `Down` | Faster / slower |
| `Left` / `Right`, `PgUp` / `PgDn` | Steer |
| `Home` or `0` | Re-center |
| `Space` | Hyperdrive on / off |
| `[` / `]` or `-` / `+` | Fewer / more stars |
| `W` | Trails: off, auto, long |
| `C` | Cycle palette |
| `B` | Backdrop on / off |
| `H` | Pin the status line |
| `P` | Pause / resume |
| `Q` / `Esc` | Quit |

### `donut.ps1`: spinning 3D shapes

A shaded 3D renderer with five shapes: donut, planet, goat, knot and cube.

| Option | Values (default first) |
| :--- | :--- |
| `-Shape` | `donut`, `planet`, `goat`, `knot`, `cube` |
| `-Color` | `mauve`, `teal`, `peach`, `lavender`, `red`, `green`, `yellow`, `rainbow` |
| `-Speed` | `1.0`; from `0.25` to `3.0` |

| Key | Action |
| :--- | :--- |
| `S` / `C` | Cycle shape / color |
| `Up` / `Down` or `+` / `-` | Faster / slower |
| `Space` | Pause / resume |
| `Q` / `Esc` | Quit |

The planet and goat keep some of their own colors whatever theme you pick, except in `rainbow`.

### `fire.ps1`: truecolor fire

Flames with rising embers, adjustable height and wind, and an auto show mode.

| Option | Values (default first) |
| :--- | :--- |
| `-Palette` | `fire`, `ice`, `plasma`, `toxic`, `royal` |
| `-Speed` | `30` ms per frame, `10` to `120` (lower is faster) |

| Key | Action |
| :--- | :--- |
| `C` | Cycle palette |
| `A` | Auto show: random gusts, bursts and palette changes |
| `Up` / `Down` | Taller / shorter flames |
| `Left` / `Right` | Wind (`0` to calm it) |
| `B` | Burst |
| `Space` | Pause / resume |
| `H` | Hide / show the status bar |
| `Q` / `Esc` | Quit |

### `lavat.ps1`: lava lamp

Blobs of wax that heat up, rise, cool and sink. Themes: Sunset, Nebula, Ocean, Matcha, Magma, Mono and Rainbow.

| Option | Values |
| :--- | :--- |
| `-Blobs` | `8` by default, from `2` to `24` |
| `-Fps` | `30` by default, from `10` to `60` |

| Key | Action |
| :--- | :--- |
| `C` | Cycle theme |
| `+` / `-` | Add / remove a blob |
| `Up` / `Down` | Faster / slower |
| `Space` | Pause / resume |
| `H` | Hide / show the status bar |
| `Q` / `Esc` | Quit |

### `typing.ps1`: typing test

A typing speed (WPM) and accuracy test. Your personal best is saved in `.typing_pb.json`.

### The global `launcher` command

The `Scripts` component of `install.ps1` adds this to your profile if it is missing. To do it by hand, add this function to your PowerShell `$PROFILE`:

```powershell
function launcher {
    & "$env:USERPROFILE\Scripts\launcher.ps1" @args
}
```

Open your profile if you don't have one yet, then reload it:

```powershell
if (!(Test-Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force | Out-Null }
notepad $PROFILE
. $PROFILE
```

**UTF-8 output is required.** Make sure your profile contains this line near the top:

```powershell
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
```

Windows PowerShell 5.1 defaults to legacy code pages (CP437, Windows-1252). Without UTF-8:

* **Oh My Posh** dividers, git icons and Nerd Font glyphs turn into garbage characters
* **Fastfetch** borders and icons get corrupted
* **The scripts** can't draw their block elements (`█`, `▓`, `▒`, `▁`–`█`), weather symbols and the degree sign (`°`)
* **Native `.exe` tools** (`fastfetch.exe`, `git`, ...) are decoded wrongly when piped

### To copy the scripts by hand

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\Scripts" | Out-Null
Copy-Item .\Scripts\*.ps1 "$env:USERPROFILE\Scripts\"
Get-ChildItem "$env:USERPROFILE\Scripts\*.ps1" | Unblock-File
```

> Your high scores (`.snake_hs.json`, `.tetris_hs.json`, `.breakout_hs.json`, `.highway_hs.json`) typing best (`.typing_pb.json`) and Pico Park times (`.picopark_best.json`) are saved next to the scripts. They belong in `.gitignore` so they stay private.

### Script troubleshooting

| Problem | Fix |
| :--- | :--- |
| `running scripts is disabled on this system` | Run `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser` once |
| "Mark of the Web" warning on downloaded files | Press `U` in `launcher`, or run `Get-ChildItem .\Scripts\*.ps1 \| Unblock-File` |
| Garbled colors or raw `←[38;2;...` codes | Use **Windows Terminal** with a Nerd Font and the UTF-8 line above in your profile |
| Clipped borders or wrapped menus | The window is smaller than 68 × 22. Maximize it or resize the pane |
| Cursor is invisible after a crash or `Ctrl+C` | Run `[Console]::Write("$([char]27)[?25h")`. Every script already restores it on exit |
| `weather.ps1` times out or can't find the city | Check your internet connection, then press `C` and type the English city name |

---

## Windows tweaks

Small system tweaks that go with this setup:

| Tool | What it does |
| :--- | :--- |
| [TranslucentTB](https://github.com/TranslucentTB/TranslucentTB) | Makes the taskbar transparent |
| [Win11 Toggle Rounded Corners](https://github.com/rich-ayr/win11-toggle-rounded-corners) | Turns the rounded window corners on or off |

### Faster menus and startup (optional registry tweaks)

These make menus open faster, tooltips appear sooner, and let apps start right after login instead of after Windows' built-in startup delay. They only affect your own user (`HKCU`), and you sign out and back in to apply them.

```powershell
reg add "HKCU\Control Panel\Desktop" /v MenuShowDelay /t REG_SZ /d 100 /f
reg add "HKCU\Control Panel\Mouse" /v MouseHoverTime /t REG_SZ /d 250 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize" /v StartupDelayInMSec /t REG_DWORD /d 1 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize" /v WaitForIdleState /t REG_DWORD /d 0 /f
```

To undo the startup tweaks, delete the two values under `...\Explorer\Serialize`:

```powershell
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize" /v StartupDelayInMSec /f
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize" /v WaitForIdleState /f
```

> With these tweaks the login task can fire before Explorer is ready, so [`start-wm.ps1`](start-wm.ps1) waits for Explorer first. See [Startup automation](#startup-automation).

---

## Startup automation

[`start-wm.ps1`](start-wm.ps1) starts everything as fast as possible:

1. Waits only for Explorer (no fixed delays)
2. Starts Komorebi, whkd and Masir at the same time, hidden
3. Starts YASB as soon as Komorebi answers on its pipe
4. Checks that all four are running and retries YASB once if it isn't
5. Writes a log to `%LOCALAPPDATA%\start-wm.log`

It is safe to run more than once: anything that is already running is skipped, so you never get duplicates. On a normal PC everything is up in about 5 seconds after login.

### Create the login task

**Quick way** (uses the repo folder you run it from):

```powershell
cd path\to\My-Windows11-Setup
powershell -ExecutionPolicy Bypass -File .\install.ps1 -SkipApps -SkipConfigs -StartupTask
```

This creates a task called `StartKomorebiYASB`. If you move the repo folder, run the command again.

**Manual way** (Task Scheduler):

1. Open **Task Scheduler** and click **Create Basic Task**.
2. Name it anything (for example "Window Manager") and set the Trigger to **When I log on**.
3. Set the Action to **Start a program**.
4. In the **Program/script** box, type: `powershell`
5. In the **Add arguments** box, paste the following (replace the path with the real location of your cloned repo):

```
-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File "C:\path\to\My-Windows11-Setup\start-wm.ps1"
```

6. Finish, then open the task's **Properties**. On the **Conditions** tab, untick *Start the task only if the computer is on AC power*. This matters on laptops. A default task also runs at lower priority, which slows startup, so the quick way above is better.

### Test it and check the log

```powershell
Start-ScheduledTask -TaskName "StartKomorebiYASB"
Start-Sleep 10
Get-Content "$env:LOCALAPPDATA\start-wm.log"
```

A good log ends with `komorebi up`, `whkd up`, `masir up`, `yasb up` and `done`. A line starting with `FAILED:` names the program that did not start.

**Note:** in Task Manager each of Komorebi and whkd shows up twice. That is normal: Scoop's launcher stub runs next to the real program.

Flow Launcher already starts with Windows (it's enabled in its own settings).

---

## Color palette

Everything uses **Catppuccin Mocha**: Komorebi borders, YASB, Windows Terminal, Oh My Posh and Fastfetch.

| Color | Hex | Used for |
| :--- | :--- | :--- |
| Base | `#1E1E2E` | Backgrounds |
| Text | `#CDD6F4` | Main text |
| Lavender | `#B4BEFE` | OS badge, populated workspaces |
| Blue | `#89B4FA` | Active workspace, Komorebi accent |
| Sapphire | `#74C7EC` | Folder badge |
| Green | `#A6E3A1` | Git badge, battery |
| Peach | `#FAB387` | Execution timer |
| Pink | `#F5C2E7` | Clock badge |
| Mauve | `#CBA6F7` | Prompt arrow, RAM icon |
| Red | `#F38BA8` | Errors, critical battery |

---

## Repo structure

```
My-Windows11-Setup/
├── README.md
├── LICENSE                     # MIT
├── .gitignore                  # Ignores backups, secrets and game save files
├── install.ps1                 # Modular installer (menu, -Only, -Skip, -DryRun)
├── backup.ps1                  # Copies your live configs into this repo
├── start-wm.ps1                # Starts Komorebi, whkd, Masir and YASB (run at login)
├── images/                     # Screenshots
├── Cava/
│   └── config
├── Fastfetch/
│   ├── config.jsonc
│   └── planet-small.txt
├── Flow Launcher/
│   ├── Settings.json
│   └── Themes/
│       ├── Catppuccin_Mocha.xaml
│       └── Tokyo Night Dark.xaml
├── Komorebi/
│   ├── komorebi.json
│   └── whkdrc
├── OhMyPosh/
│   ├── catppuccin_mocha.omp.json   # Minimal (default)
│   └── classic.omp.json            # Classic (capsules)
├── PowerShell/
│   ├── Microsoft.PowerShell_profile.ps1          # Minimal (default)
│   └── Microsoft.PowerShell_profile.classic.ps1  # Classic
├── Scripts/                    # launcher, games, animations, tools
├── Terminal/
│   └── settings.json
├── YASB/                       # YASB 2
│   ├── config.yaml
│   ├── styles.css
│   └── theme.json
└── YASB 3.0/                   # Dev build, manual install
    ├── config/
    └── addons.txt
```

---

## Updating this repo

> This section is for the repo owner (me), or for anyone who forks this repo to keep their own version. If you just want to use my setup, you can skip it.

After changing something on your PC, run:

```powershell
powershell -ExecutionPolicy Bypass -File .\backup.ps1
Select-String "api_key" .\YASB\config.yaml    # must say YOUR_API_KEY_HERE
git status
git add .
git commit -m "Update configs"
git push
```

`backup.ps1` replaces your weather API key with `YOUR_API_KEY_HERE`, preserves the UTF-8 BOM for Windows PowerShell 5.1 profiles, and skips unchanged files. Pass `-DryRun` to preview, `-Style Classic` to back up the Classic prompt/profile, `-Shell PS7` for PowerShell 7, `-NormalizeUser` to replace your user folder with `C:\Users\PC`, or `-IncludeStartWm` to also copy `~\start-wm.ps1`. It does **not** touch `Scripts/` or `start-wm.ps1` by default: those live in this repo, so edit them here. Always check `git diff` and your screenshots for usernames, IPs and Wi-Fi names before pushing.

---

## Troubleshooting

| Problem | Fix |
| :--- | :--- |
| Icons show as squares | Install the Nerd Font, then select it in Windows Terminal and keep `JetBrainsMono NFP` in YASB's `styles.css` |
| No status bar | Run `yasbc start`. Check that Komorebi is running (`komorebic state`) |
| Windows don't tile | Run `komorebic start --whkd`. Make sure `komorebi.json` is in your user folder and `KOMOREBI_CONFIG_HOME` is set to it |
| Shortcuts don't work | Press `Alt + O` to reload whkd, or check that `~\.config\whkdrc` exists. Key names like `oem_1` and `oem_period` depend on your keyboard layout, so adjust them in `whkdrc` if one key does nothing |
| Weather widget is empty | Add your own API key in YASB `config.yaml` |
| Wallpaper gallery is empty | Set `image_path` to a folder that exists |
| Focus doesn't follow the mouse | Masir isn't running. Start it with `masir` |
| Some apps get tiled badly | Back up, update, and compare `applications.json` (see [Updating and comparing community app rules](#updating-and-comparing-community-app-rules)), then check that `app_specific_configuration_path` in `komorebi.json` points to your file. Add custom overrides in `komorebi.json`, never in `applications.json` |
| Fastfetch logo is missing | Fix the `C:/Users/PC/...` path in `Fastfetch/config.jsonc` and in the profile |
| Script doesn't run at startup | Open `%LOCALAPPDATA%\start-wm.log` (a `FAILED:` line names the problem), check the path in Task Scheduler, and run `start-wm.ps1` by hand once |
| kotofetch build fails with `linker 'link.exe' not found` | Switch Rust to the GNU toolchain: `rustup default stable-x86_64-pc-windows-gnu`, then run `cargo install --path .` again. See [Step 13](#step-13-kotofetch-optional) |
| `kotofetch` is not recognized | Restart the terminal, and check that `%USERPROFILE%\.cargo\bin` is in your `PATH` |
| The installer ends with a list of problems | Fix the cause, then re-run only that part, for example `.\install.ps1 -Only Tools` |
| `scoop install` can't find a package | Run `scoop bucket add extras`, then `scoop search <name>` |

---

## Credits & Helpful Resources

A huge thanks to the following creators and repositories that inspired this setup and helped me piece everything together:

* **[SleepyCatHey](https://www.youtube.com/@SleepyCatHey)** - For the amazing visual inspiration and configuration ideas on YouTube.
* **[SleepyCatHey / Ultimate-Win11-Setup](https://github.com/SleepyCatHey/Ultimate-Win11-Setup/tree/main)** - Used as a major reference for structuring these dotfiles and organizing the layout.
* **[MrDLingters / Win11TokyoNight](https://github.com/MrDLingters/Win11TokyoNight/tree/main)** - A fantastic Windows customization repository that helped shape this setup.
* **[Windows Ricing Guide (by darrenlingters3512)](https://www.youtube.com/watch?v=9RJre4byy2g&t=2236s)** - This complete installation tutorial was incredibly helpful for learning how to install and configure tools like Komorebi, Masir, and YASB from scratch.
* **[amnweb / yasb-themes](https://github.com/amnweb/yasb-themes)** - My YASB bar started from the "Simple Widgets" theme by **elrondforwin**.
* **[hxpe-dev / kotofetch](https://github.com/hxpe-dev/kotofetch)** - The Japanese quote tool shown in the terminal.
* **[Catppuccin](https://github.com/catppuccin/catppuccin)** - The color palette used everywhere.

---

## License

My own configs and scripts are released under the [MIT License](LICENSE). Third-party items (Catppuccin themes, the YASB "Simple Widgets" theme, the Flow Launcher themes, and the tools themselves) keep their own licenses.