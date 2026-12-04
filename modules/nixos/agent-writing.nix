{ config, pkgs, ... }:
{
  home-manager.users.${config.custom.homeManager.username} = {
    home.packages = [ pkgs.vale ];
    xdg.configFile."vale/.vale.ini".text = ''
      StylesPath = ${pkgs.valeStyles.google}/share/vale/styles
      MinAlertLevel = suggestion

      [*]
      BasedOnStyles = Google
    '';
  };
}
