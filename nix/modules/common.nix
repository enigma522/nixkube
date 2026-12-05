{ config, pkgs, ... }:
{
  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = true;
  };

  users.users.enigma = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    hashedPassword = "$6$JwI8ynLUBYI0Vi1b$fQ5YfmXCIlbzr.BKYxkVwDfX0v5Ecf.q8d2d4mFPCOwkHFnQ4k4pp2Pctl8is0//FCR65xCoMlApyuc6fv4Kv0";
  };

}
