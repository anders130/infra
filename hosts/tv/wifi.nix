{
    den,
    inputs,
    ...
}: {
    den.aspects.tv = {
        includes = [den.aspects.sops];
        nixos = {
            config,
            lib,
            ...
        }: let
            file = config.my.secretFiles.esphome;
            inherit (config.sops) placeholder;
        in {
            imports = [inputs.nixos-tv.nixosModules.wifi];
            networking.networkmanager.wifi.scanRandMacAddress = false;
            boot.extraModprobeConfig = "options cfg80211 ieee80211_regdom=DE";
            sops = {
                age.keyFile = lib.mkForce "/var/lib/sops-nix/key.txt";
                secrets = {
                    wifi_ssid.sopsFile = file;
                    wifi_password.sopsFile = file;
                };
                templates."wifi.env".content = ''
                    WIFI_SSID=${placeholder.wifi_ssid}
                    WIFI_PSK=${placeholder.wifi_password}
                '';
            };
            tv.wifi.environmentFile = config.sops.templates."wifi.env".path;
        };
    };
}
