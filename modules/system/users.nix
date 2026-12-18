{ userSettings, ... }:

{
    users.users.${userSettings.username1} = {
        isNormalUser = true;
        description = "${userSettings.username1}";
        extraGroups = [ "networkmanager" "wheel" "input" "docker" ];
    };
}
