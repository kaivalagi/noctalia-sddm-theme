{ stdenvNoCC, lib, src }:

stdenvNoCC.mkDerivation {
  pname = "noctalia-sddm-theme";
  version = "unstable-2026";

  inherit src;

  installPhase = ''
    mkdir -p $out/share/sddm/themes/noctalia
    cp -r $src/Assets $src/Components $out/share/sddm/themes/noctalia/
    cp $src/Main.qml $src/Globals.qml $src/qmldir $out/share/sddm/themes/noctalia/
    cp $src/metadata.desktop $src/theme.conf $src/theme.template.conf $out/share/sddm/themes/noctalia/
    cp $src/sync-shell-wallpaper.sh $out/share/sddm/themes/noctalia/
  '';

  meta = with lib; {
    description = "Noctalia SDDM theme";
    homepage = "https://github.com/kaivalagi/noctalia-sddm-theme";
    license = licenses.mit;
    platforms = platforms.linux;
    maintainers = [];
  };
}
