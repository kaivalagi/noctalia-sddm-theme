# Maintainer: Your Name <your@email.com>
pkgname=noctalia-sddm-theme
pkgver=1.0 # Derived from metadata.desktop
pkgrel=1
pkgdesc="Noctalia SDDM Theme for Arch Linux"
arch=('any')
url="https://github.com/kaivalagi/noctalia-sddm-theme" # Assuming this is your project's URL
license=('MIT')
depends=('sddm' 'qt5-graphicaleffects' 'qt5-quickcontrols2')
optdepends=('jq: for wallpaper sync functionality'
            'awk: if using the installer scripts directly (though PKGBUILD bypasses this)') # awk is for the installer script, which PKGBUILD replaces.
makedepends=('git') # To clone the repository
source=("git+${url}.git")
sha256sums=('SKIP') # Use SKIP for git sources
install=${pkgname}.install

package() {
    # Change to the source directory, which will be 'noctalia-sddm-theme' due to git clone
    cd "${srcdir}/${pkgname}"

    # Define the actual theme directory name SDDM expects
    local themedir="noctalia"

    # Install the theme files to the SDDM themes directory
    # -d ensures the directory exists before copying
    install -d "${pkgdir}/usr/share/sddm/themes/${themedir}"
    # -a preserves file attributes and recursively copies directories
    cp -a ./* "${pkgdir}/usr/share/sddm/themes/${themedir}/"

    # Set specific permissions as required by the README for optional features
    # Permissions for theme.conf (for Noctalia-Shell Color-Sync)
    chmod 666 "${pkgdir}/usr/share/sddm/themes/${themedir}/theme.conf"
    # Permissions for background.png (used by wallpaper sync, though README refers to wallpaper.png)
    chmod 666 "${pkgdir}/usr/share/sddm/themes/${themedir}/Assets/background.png"

    # Make the wallpaper sync script executable
    chmod +x "${pkgdir}/usr/share/sddm/themes/${themedir}/sync-shell-wallpaper.sh"

    # --- Post-installation instructions ---
    # The PKGBUILD itself doesn't modify /etc/sddm.conf or user-specific files.
    # These instructions should be conveyed to the user after installation.
    # You might add a .install file for pacman to print these messages.

    # 1. To activate the theme, edit /etc/sddm.conf (or a file in /etc/sddm.conf.d/)
    #    and set:
    #    [Theme]
    #    Current=noctalia

    # 2. For Noctalia-Shell Color-Sync (optional):
    #    Edit ~/.config/noctalia/user-templates.toml and add:
    #    [templates.sddm]
    #    input_path = "/usr/share/sddm/themes/noctalia/theme.template.conf"
    #    output_path = "/usr/share/sddm/themes/noctalia/theme.conf"

    # 3. For Noctalia-Shell Wallpaper-Sync (optional):
    #    Open Noctalia-Shell Settings > Hooks and add the following to "Wallpaper changed":
    #    /usr/share/sddm/themes/noctalia/sync-shell-wallpaper.sh
}
