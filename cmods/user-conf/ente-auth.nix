{ ... }: {
  programs.ente-auth = {
    enable = true;
  };

  # Makes it easier to unlock Ente Auth
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.sddm.enableGnomeKeyring = true;
}
