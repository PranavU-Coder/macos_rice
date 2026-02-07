<p align="center">
  <img src="./assets/readme.png" alt="Project Banner" width="60%">
</p>
<h1 align="center">MacOS Ricing Script</h1>

## Motivation

Are you tired of the plain old Ubuntu/GNOME look?

Ricing your desktop can take hours and maybe even days, so how about I simplify that process into **one single command**, instantly transforming your dull desktop settings into a sleek, productivity-suite that MacOS Tahoe 26 is without ever actually owning a MacBook!

### Before
<p align="center">
  <img src="./assets/ubuntu.png" alt="Old Ubuntu Desktop" width="80%">
  <br>
  <i>Standard GNOME - Functional, but personality-less and eughh</i>
</p>

### After
<p align="center">
  <img src="./assets/rice.png" alt="New macOS Style Desktop" width="80%">
  <br>
  <i>This is so MUCH BETTER</i>
</p>

## Features
* **Full macOS Theming** (Shell, GTK, Icons, Cursors, Wallpaper)
* **Spotlight Search** (via Ulauncher with custom theme)
* **Window Effects** (Magic Lamp minimization, Compiz windows)
* **Smart Dock** (configured Dash-to-Dock)
* **Blur Effects** (optional high-performance mode, needs to be triggered while installing)

All this with one script btw!

## Pre-Requisites

This script is designed strictly for:
- **Debian-based** Linux Distributions (Ubuntu, Pop!_OS, Debian, etc.)
- **GNOME** Desktop Environment (Versions 42+)

> [!WARNING]
> This script will overwrite your existing GNOME settings (extensions, themes, and keybindings). 

## Setup

> [!IMPORTANT]
> **Backup Recommended:** Please ensure you have a backup in case the installation results are not to your taste or something goes woefully wrong. I highly recommend creating a snapshot using **TimeShift** before proceeding.

So Clone this repository:

```bash
git clone [https://github.com/PranavU-Coder/macos_rice.git](https://github.com/PranavU-Coder/macos_rice.git)
cd macos_rice
```
proceed to run the installer-script

[!NOTE] Please close Firefox before running the script. This ensures the theme applies correctly to the browser window.

```bash
chmod +x install.sh
./install.sh
```

**Optional**

If you have a dedicated GPU or modern hardware, you can enable advanced blur effects (Blur My Shell). This looks better but uses more RAM which might be undesirable for older hardware.

```bash
./install.sh --full
```

## Post-Installation

Once the script finishes, log out and log back in (or reboot) to see all changes applied correctly.

You can further customize the look using the GNOME Extensions or GNOME Tweaks.

## Issues 

In case the installation didn't go the intended way or something crashed, please create an [issue](https://github.com/PranavU-Coder/macos_rice/issues) to let the developer know so suitable fixes can be patched to make this reliable.