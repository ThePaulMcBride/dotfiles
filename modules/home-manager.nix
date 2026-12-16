{ catppuccin, specialArgs, user, ... }:
{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = specialArgs;

    users.${user.name}.imports = [
      ./catppuccin.nix
      catppuccin.homeModules.catppuccin
    ];
  };
}
