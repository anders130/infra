{
    config,
    inputs,
    ...
}: let
    inherit (config.serviceRegistry.openjam) web;
in {
    flake-file.inputs.openjam.url = "git+ssh://forgejo@git.gollub.dev:2222/jesse/openjam.git";
    flake-follows.exclude = ["openjam/nixpkgs"];

    serviceRegistry.openjam = {
        web = {
            subdomain = "jam";
            local = true;
            trustedCert = true;
        };
        dashboard = {
            name = "OpenJam";
            category = "Media";
            widget.type = "link";
        };
        oidc = {
            redirectUris = nixos: ["${nixos.my.services.openjam.url}/auth/callback"];
            scopes = ["openid" "profile" "email" "groups"];
            clientSettings = {
                token_endpoint_auth_method = "client_secret_post";
                require_pkce = true;
                pkce_challenge_method = "S256";
            };
            nixos = {config, ...}: {
                services.openjam.oidc = {
                    issuer = config.my.services.openjam.oidc.issuerUrl;
                    clientId = config.my.services.openjam.oidc.clientId;
                    clientSecretFile = config.sops.secrets."openjam/oidc_client_secret".path;
                };
                systemd.services.openjam = {
                    after = ["authelia-main.service"];
                    wants = ["authelia-main.service"];
                };
            };
        };
        access = {};
    };

    den.aspects.openjam.nixos = {config, ...}: let
        svc = config.my.services.openjam;
        soundgateHost = inputs.self.nixosConfigurations.music-pi.config;
    in {
        imports = [inputs.openjam.nixosModules.openjam];

        services.openjam = {
            enable = true;
            publicUrl = svc.url;
            oidc.adminGroup = config.my.services.lldap.adminGroup;
            soundgateUrl = "http://${soundgateHost.my.networking.address}:${toString soundgateHost.services.soundgate.httpPort}";
            importUsers = ["admin"];
            worker.enable = true;
            navidromeLyrics.tokenFile = config.sops.secrets."openjam/lyrics-source-token".path;
        };

        sops.secrets."openjam/lyrics-source-token" = {
            sopsFile = config.my.secretFiles.openjam;
            mode = "0400";
        };

        my.services.caddy.virtualHosts.${svc.fqdn} = {
            inherit (web) local trustedCert;
            extraConfig = config.services.openjam.caddyConfig;
        };
    };
}
