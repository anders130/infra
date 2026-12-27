{den, ...}: {
    den.aspects.acme-dns = {
        includes = [den.aspects.caddy];
        nixos = {
            config,
            pkgs,
            ...
        }: let
            inherit (config.networking) domain;
        in {
            sops.secrets."caddy-acmedns" = {
                sopsFile = config.my.secretFiles.acme-dns;
                format = "json";
                key = "";
                owner = "caddy";
                group = "caddy";
            };
            services.caddy = {
                package = pkgs.caddy.withPlugins {
                    plugins = ["github.com/caddy-dns/acmedns@v0.7.0"];
                    hash = "sha256-gPOoyci0lQsDInBQgyjlSw4/N3MQjO/zDjgcYYTl7IE=";
                };
                globalConfig = ''
                    cert_issuer acme {
                        dns acmedns ${config.sops.secrets."caddy-acmedns".path}
                        propagation_timeout -1
                    }
                '';
                virtualHosts."*.${domain}" = {};
            };
        };
    };
}
