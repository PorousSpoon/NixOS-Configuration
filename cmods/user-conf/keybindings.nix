{ ... }: {
  services.keyd = {
    enable = true;
    keyboards = {
      default = {
        ids = [
          "*"
          "-0001:0001"
        ];
        settings = {
          main = {
            capslock = "overload(control, esc)";
            "leftshift+leftmeta+f23" = "capslock";
          };
        };
      };
    };
  };
}
