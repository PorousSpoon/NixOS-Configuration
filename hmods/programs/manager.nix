{ ... }: {
  imports = [
    ./vim.nix
    ./git.nix
    ./kitty.nix
    ./emacs.nix
    ./bash.nix
    ./fish.nix
    ./eza.nix
    ./starship.nix
    ./helix.nix
  ];

  # Shells
  modFish.enable = true;
  modBash.enable = false;
}
