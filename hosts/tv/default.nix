{
    den,
    inputs,
    ...
}: {
    den = {
        hosts.aarch64-linux.tv.instantiate = inputs.nixos-raspberrypi.lib.nixosSystem;
        aspects.tv = {
            includes = with den.aspects; [nixos-tv stash-tv nixos-tv-remote nixos-tv-raspberry];
            nixos = {config, ...}: {
                tv = {
                    launcher.apps = with config.tv.apps; [youtube moonfin stash];
                    keyboard.layout = "de";
                    volume.mode = "cec";
                };
                system.stateVersion = "26.05";
            };
        };
    };
}
