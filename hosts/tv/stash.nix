{inputs, ...}: {
    den.aspects.tv.nixos.programs.stash-tv.url = inputs.self.nixosConfigurations.ds1.config.my.services.stash.url;
}
