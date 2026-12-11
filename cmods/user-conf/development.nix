{
  pkgs,
  lib,
  config,
  ...
}:
{
  options.modDevelopment.enable = lib.mkEnableOption "Enables the cmodules/development.nix module.";
  config = lib.mkIf config.modDevelopment.enable {
    environment.systemPackages = with pkgs; [
      devenv
      direnv
      # Python
      (python3.withPackages (
        ps: with ps; [
          pyqt5
          requests
        ]
      ))
      qt5.qtwayland
      qt5.qtx11extras
      pyright

      # Rust
      rustc
      cargo
      gcc
      rust-analyzer

      # Nix
      nixd
      nixfmt

      # TOML
      taplo

      # YAML
      yaml-language-server

      # JSON
      vscode-json-languageserver

      # Bash
      bash-language-server
    ];
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
  };
}
