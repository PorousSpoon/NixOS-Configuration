{lib, config, pkgs, ...}: {
  options.modHelix.enable = lib.mkEnableOption "Configuration module for Helix";
  config = lib.mkIf config.modHelix.enable {
    programs.helix = {
      enable = true;
      package = pkgs.helix;
      defaultEditor = true;
      settings = builtins.fromTOML (builtins.readFile ./helix.toml);
      languages = {
        language = [
          {
            name = "nix";
            language-servers = [ "nixd" ];
            auto-format = true;
            formatter = { command = "nixfmt"; };
          }
        ];
        language-server.nixd = {
          command = "nixd";
          config = {
            nixd = {
              nixpkgs.expr = "(builtins.getFlake \"/home/zulu/.dotfiles\").inputs.nixpkgs { }";
              options.nixos.expr = "(builtins.getFlake \"/home/zulu/.dotfiles\").nixosConfigurations.nixos-gigabyte.options";
            };
          };
        };
      };
    };
  };
}
