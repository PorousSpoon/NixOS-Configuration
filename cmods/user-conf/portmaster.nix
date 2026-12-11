{ lib, config, ... }: {
  options.modPortmaster.enable = lib.mkEnableOption "Enables portmaster's configuration";
  config = lib.mkIf config.modPortmaster.enable {
    services.portmaster = {
      enable = true;
    };
  };
}
