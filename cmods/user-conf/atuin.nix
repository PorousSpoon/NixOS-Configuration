{ pkgs, ... }: {
  programs.atuin = {
    enable = true;
    package = pkgs.atuin;
    enableFishIntegration = true;
    daemon.enable = true;
    flags = [
      "--disable-up-arrow"
    ];
    settings = builtins.fromTOML (builtins.readFile ./atuin.toml);
  };
}
