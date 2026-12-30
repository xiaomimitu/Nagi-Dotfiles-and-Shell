{
  description = "nagi: Hyprland + Quickshell desktop with live wallpapers";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }: {
    nixosModules.default = import ./nix/module.nix;
  };
}
