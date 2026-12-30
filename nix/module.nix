{ config, lib, pkgs, ... }:
let
  cfg = config.programs.nagi;
  has = g: lib.elem g cfg.gpu;
  # Quickshell needs to find QtMultimedia for the video wallpapers
  quickshell = pkgs.symlinkJoin {
    name = "quickshell-nagi";
    paths = [ pkgs.quickshell ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      for bin in $out/bin/*; do
        wrapProgram $bin \
          --prefix NIXPKGS_QT6_QML_IMPORT_PATH : ${pkgs.qt6.qtmultimedia}/lib/qt-6/qml \
          --prefix QML2_IMPORT_PATH : ${pkgs.qt6.qtmultimedia}/lib/qt-6/qml \
          --prefix QT_PLUGIN_PATH : ${pkgs.qt6.qtmultimedia}/lib/qt-6/plugins
      done
    '';
  };
in
{
  options.programs.nagi = {
    enable = lib.mkEnableOption "the nagi desktop";
    gpu = lib.mkOption {
      type = lib.types.listOf (lib.types.enum [ "intel" "amd" "nvidia" "other" ]);
      default = [ ];
      description = "GPUs in this machine; install.sh prints the right value.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.hyprland.enable = true;
    programs.fish.enable = true;

    environment.systemPackages = [ quickshell ] ++ (with pkgs; [
      kitty fastfetch btop neovim cava eza cliphist wl-clipboard grim brightnessctl playerctl libnotify
      ffmpeg (python3.withPackages (p: [ p.pillow ])) papirus-icon-theme nixos-icons
    ]);
    fonts.packages = with pkgs; [ nerd-fonts.jetbrains-mono inter noto-fonts noto-fonts-color-emoji ];

    services.pipewire = { enable = true; pulse.enable = true; };
    services.upower.enable = true;
    security.polkit.enable = true;
    security.rtkit.enable = true;
    networking.networkmanager.enable = true;
    hardware.bluetooth.enable = true;

    hardware.graphics = {
      enable = true;
      extraPackages = lib.optionals (has "intel") [ pkgs.intel-media-driver ]
        ++ lib.optionals (has "nvidia") [ pkgs.nvidia-vaapi-driver ];
    };
    services.xserver.videoDrivers = lib.mkIf (has "nvidia") [ "nvidia" ];
    hardware.nvidia = lib.mkIf (has "nvidia") {
      modesetting.enable = true;
      open = lib.mkDefault true;
    };
    # the NVIDIA driver is unfree: set nixpkgs.config.allowUnfree = true yourself
  };
}
