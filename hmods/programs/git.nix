{ ... }: {
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "zulu";
        email = "zulu@nixos-gigabyte";
      };
    };
  };
}
