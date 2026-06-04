# Noctalia SDDM Theme (unofficial)

This repo represents my current attempts to mimic the Noctalia lock screen as a
theme for SDDM with the kanagawa color sheme as default

Inspiration: [Noctalia SDDM Theme](https://github.com/mahaveergurjar/sddm/tree/noctalia)
and [Noctalia Dev](https://noctalia.dev/)
![Preview Image](Assets/preview.webp "Preview")

## Features

- Multiple user support (clicking top card allows you to switch between users)
- Color sync with Notcatlia-Shell via user-templates (optional)
- Script for instalation / removal `./installer/install.sh
  - theme directory : `/var/lib/noctalia-sddm` (symlinked to `/usr/share/sddm/themes/noctalia` for SDDM discovery)
  - SDDM configuration : `/etc/sddm.conf` if default is not found you will be prompted
    to select a .conf file from within `/etc/sddm.conf.d/` directory
  - shell integration: `~/.config/noctalia/user-templates.toml` (optional)
- Wallpaper sync with Noctalia-Shell via script `sync-shell-wallpaper.sh` (optional) (Tested Noctalia Shell <= v4.7.5 )
- Various customizable settings via `theme.config` or
  `theme.template.config` see [Configuration](#configuration) section

> [!NOTE]
> Theme Dependencies
> `qt5-graphicaleffects` and `qt5-quickcontrols2`
> Misc Dependencies (installer)
> `jq` - used for handling .json mutations (wallpaper-sync)
> `awk` - use for handling .conf mutations (installer)

> [!NOTE]
> If you are using Wayland you might need
> to also install `qt5-wayland`

### Current W.I.P

- Migrate from qt5 to qt6

## Installation

Clone repo with `git clone https://github.com/mda-dev/noctalia-sddm-theme.git noctalia`

For quick information about what the installer will do,
you can run it with `--dry-run` argument and no changes will be made.

<details>
  <summary> Automatic (with scripts) </summary>
  Run the installer script from within the installer directory.

```sh
sudo bash ./installer/install.sh
```

You will be prompted during the installation for the following optional features:

- Noctalia-Shell color sync.
- Noctalia-Shell wallpaper sync. (Tested Noctalia-Shell <= v4.7.5)

If you install / configure the sync "features" you will need to change
the color scheme and wallpaper once for changes to take effect.

After installation you can use the [Test command](#test-theme-installation)
to view results

</details>

<details>
  <summary>
    Manual (scriptless)
  </summary>

### Theme

Copy directory to the state directory with `sudo mkdir -p /var/lib/noctalia-sddm && sudo cp -r noctalia/* /var/lib/noctalia-sddm/`

Optionally create a symlink for SDDM theme discovery:

```sh
sudo ln -sf /var/lib/noctalia-sddm /usr/share/sddm/themes/noctalia
```

Activate theme by opening either default `/etc/sddm.conf` or `/etc/sddm.conf.d/CUSTOM.conf`
and changing the `Current` key to the following:

```ini
[Theme]
Current=noctalia
```

### Noctalia-Shell (optional)

Set file permissions for theme.conf (needed for Noctalia-Shell)

```sh
sudo chmod 666 "/var/lib/noctalia-sddm/theme.conf"
```

### Color-Sync

Enable User Templates in Noctalia-Shell `Settings > Color Schemes > Templates`

Edit `~/.config/noctalia/user-templates.toml` Add the following lines to the bottom:

```ini
# SDDM GREETER
[templates.sddm]
input_path = "/var/lib/noctalia-sddm/theme.template.conf"
output_path = "/var/lib/noctalia-sddm/theme.conf"
```

### Wallpaper-sync

Open Noctalia-Shell `Settings > Hooks` and add the following inside
"Wallpaper changed" then press the Test button

```sh
/var/lib/noctalia-sddm/sync-shell-wallpaper.sh
```

Set file permissions for wallpaper.png (gets overwritten by the script)

```sh
sudo chmod 666 "/usr/share/sddm/themes/noctalia/Assets/wallpaper.png"
```

</details>

## Test theme installation

```sh
sddm-greeter --test-mode --theme /var/lib/noctalia-sddm
```

## Configuration

#### Avatar

The theme searches for the following files in the exact order they are listed below.
Once a file has been found the search stops.

```
$HOME/.face.icon
$HOME/.face
/usr/share/sddm/faces/$USER.face.icon
/var/lib/AccountsService/icons/$USER
/usr/share/sddm/themes/noctalia/Assets/logo.svg
```

#### General UI

The place where you can configure some settings changes
depending if you enable Color-Sync

<details>
<summary>With Color-Sync</summary>

Open `theme.template.conf` with your favorite editor and change any of the values
you see fit and then refresh your theme within Noctalia settings

> [!WARNING]
> Do not change values start with the letter `m` ex `mPrimary`, those are set by Noctalia-Shell
> whenever you change your theme.
> The Color-Sync won't work anymore

</details>

### NixOS (declarative)

The theme can be installed declaratively on NixOS using the included flake.

How it works: the theme is installed as a normal SDDM package (read-only in the Nix store). `theme.conf` includes a `stateDir=/var/lib/noctalia-sddm` key. The QML code reads both the Nix store config and any override file in the state directory, so color-sync and wallpaper-sync work through a writable state directory without changing how SDDM loads the theme.

**Simple usage** (like any other SDDM theme package):

```nix
{
  nixpkgs.overlays = [ noctalia-sddm-theme.overlays.default ];

  services.displayManager.sddm = {
    enable = true;
    theme = "noctalia";
    extraPackages = [ pkgs.noctalia-sddm-theme ];
  };
}
```

The theme works read-only. Color-sync and wallpaper-sync are not available without the state directory.

**With color-sync / wallpaper-sync** (via the NixOS module):

```nix
# flake.nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    noctalia-sddm-theme = {
      url = "github:kaivalagi/noctalia-sddm-theme";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, noctalia-sddm-theme, ... }: {
    nixosConfigurations.my-machine = nixpkgs.lib.nixosSystem {
      modules = [
        noctalia-sddm-theme.nixosModules.default
        {
          programs.noctalia-sddm = {
            enable = true;
            # enableColorSync = true;   # optional
            # enableWallpaperSync = true; # optional
          };
        }
      ];
    };
  };
}
```

The module auto-configures SDDM (`theme = "noctalia"` + `extraPackages`) and creates `/var/lib/noctalia-sddm/` on boot with writable copies of `theme.conf` and `Assets/background.png`. The QML checks this state directory for overrides at runtime.

**Color-Sync on NixOS:**

Enable `enableColorSync = true` in your NixOS config. This makes `theme.conf` world-writable. Then configure Noctalia-Shell's user templates to point to:

- input_path: `/var/lib/noctalia-sddm/theme.template.conf`
- output_path: `/var/lib/noctalia-sddm/theme.conf`

**Wallpaper-Sync on NixOS:**

Enable `enableWallpaperSync = true` in your NixOS config. Then add the following hook in Noctalia-Shell `Settings > Hooks > Wallpaper changed`:

```sh
/var/lib/noctalia-sddm/sync-shell-wallpaper.sh
```

<details>
<summary>Without Color-Sync (standalone)</summary>

Open `theme.conf` file with your favorite editor and  
 change any of the values you see fit.

```sh
sudo nano /var/lib/noctalia-sddm/theme.conf
```

</details>
