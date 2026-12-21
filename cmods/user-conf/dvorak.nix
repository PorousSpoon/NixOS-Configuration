{ ... }: {
  services.xserver = {
    enable = true;
    xkb = {
      layout = "us,us";
      variant = ",dvorak";
      options = "grp:win_space_toggle";
    };
  };
}
