{config, ...}: {
    hosts.tv = {
        nixos = true;
        interfaces = with config.networks; [{network = home;}];
    };
    den.aspects.tv.nixos.my.networking.alwaysOnline = false;
}
