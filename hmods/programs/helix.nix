{ ... }: {
  programs.helix = {
    enable = true;
    defaultEditor = true;
    settings = builtins.fromTOML (builtins.readFile ./helix.toml);
    languages = {
      language = [
        {
          name = "nix";
          language-servers = [ "nixd" ];
          auto-format = true;
          formatter = {
            command = "nixfmt";
          };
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
}
