{inputs, ...}: let
    modules = inputs.nixos-tv.nixosModules;
in {
    flake-file.inputs.nixos-tv.url = "github:anders130/nixos-tv";

    den.aspects = {
        nixos-tv.nixos.imports = [modules.default];
        nixos-tv-raspberry.nixos.imports = [modules.raspberry];
        nixos-tv-remote.nixos.imports = [modules.remote];
    };
}
