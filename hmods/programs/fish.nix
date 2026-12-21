{ lib, config, ... }: {
  options.modFish.enable = lib.mkEnableOption "Configuration for fish shell";
  config = lib.mkIf config.modFish.enable {
    programs.fish = {
      enable = true;
      interactiveShellInit = ''
        set fish_greeting
      '';
    };
  };
}
