{inputs, ...}: {
    flake-file.inputs.stash-tv.url = "git+ssh://forgejo@git.gollub.dev:2222/jesse/stash-tv.git";

    den.aspects.stash-tv.nixos = {
        config,
        lib,
        ...
    }: let
        inherit (config.programs.stash-tv) package;
    in {
        imports = [inputs.stash-tv.nixosModules.default];
        programs.stash-tv = {
            enable = true;
            backAtHome = "tv-home";
        };
        tv.apps.stash = {
            name = "Stash";
            command = "exec env ${lib.escapeShellArgs (lib.mapAttrsToList (name: value: "${name}=${value}") config.tv.ui.environment)} ${lib.getExe package}";
            description = "Your Stash library on the big screen";
            inherit (package) color;
            icon = "${package}/${package.icon}";
        };
    };
}
