{inputs, ...}: {
    den.aspects.tv.nixos = {lib, ...}: {
        imports = with inputs.nixos-raspberrypi.nixosModules; [
            raspberry-pi-5.base
            raspberry-pi-5.display-vc4
        ];
        powerManagement.cpuFreqGovernor = lib.mkDefault "schedutil";
        zramSwap.enable = true;
    };
}
