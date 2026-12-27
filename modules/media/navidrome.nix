{inputs, ...}: {
    serviceRegistry.navidrome = {
        web = {
            subdomain = "music";
            port = 4533;
            protect = true;
        };
        access = {
            oneFactorResources = ["^/rest/"];
            bypassResources = ["^/share/"];
        };
        dashboard = nixos: {
            name = "Navidrome";
            category = "Media";
            widget = {
                type = "navidrome";
                baseUrl = "http://${nixos.services.navidrome.settings.Address}:${toString nixos.services.navidrome.settings.Port}";
                user = "admin";
                tokenEnvVar = "NAVIDROME_TOKEN";
                saltEnvVar = "NAVIDROME_SALT";
            };
            widgetSecrets = {
                NAVIDROME_TOKEN.name = "navidrome/token";
                NAVIDROME_SALT.name = "navidrome/salt";
            };
            resourceUnits = ["navidrome.service"];
        };
    };

    den.aspects.navidrome.nixos = {
        config,
        lib,
        pkgs,
        ...
    }: let
        plugins = inputs.unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.pkgsCross.wasi32.navidromePlugins;
        # TODO: drop once stable's navidrome wrapper reads unstable's share/plugins/<bundleName>.ndp layout
        lyrics-plugin = pkgs.symlinkJoin {
            inherit (plugins.lyrics-plugin) pname version;
            paths = [plugins.lyrics-plugin];
            passthru.isNavidromePlugin = true;
            postBuild = "ln -s $out/share/plugins/nd-lyrics.ndp $out/share/${plugins.lyrics-plugin.pname}.ndp";
        };
        address = "127.0.0.1";
        openjam = config.services.openjam or {};
        openjamLyrics = openjam.navidromeLyrics.plugin;
        withOpenjam = openjam.enable or false;
    in {
        services.navidrome = {
            enable = true;
            settings = {
                Address = address;
                Port = config.my.services.navidrome.port;
                EnableSharing = true;
                DefaultDownsamplingFormat = "opus";
                ExtAuth.TrustedSources = "${address}/32";
                LyricsPriority = "${lib.optionalString withOpenjam "${openjamLyrics.pname},"}.ttml,.yaml,.yml,.elrc,.lrc,.srt,.txt,embedded,${lyrics-plugin.pname}";
            };
            plugins = [lyrics-plugin] ++ lib.optional withOpenjam openjamLyrics;
        };
        systemd.services.navidrome.serviceConfig = {
            LoadCredential = lib.optional withOpenjam "openjam-lyrics-token:${openjam.navidromeLyrics.tokenFile}";
            ExecStartPre = lib.getExe (pkgs.writeShellApplication {
                name = "navidrome-enable-plugins";
                runtimeInputs = [pkgs.sqlite pkgs.coreutils];
                text = ''
                    db="$STATE_DIRECTORY/navidrome.db"
                    [ -f "$db" ] || exit 0
                    ${config.services.navidrome.plugins
                    |> map (p: let
                        ndp = "${p}/share/${p.pname}.ndp";
                        manifest = pkgs.runCommand "${p.pname}-manifest.json" {} "${lib.getExe' pkgs.unzip "unzip"} -p ${ndp} manifest.json > $out";
                    in ''
                        sqlite3 "$db" "INSERT OR IGNORE INTO plugin (id, path, manifest, sha256, created_at, updated_at) VALUES ('${p.pname}', '${ndp}', CAST(readfile('${manifest}') AS TEXT), 'pending', datetime('now'), datetime('now'));"
                        sqlite3 "$db" "UPDATE plugin SET sha256 = '$(sha256sum < ${ndp} | cut -d' ' -f1)', enabled = 1 WHERE id = '${p.pname}';"
                    '')
                    |> lib.concatStrings}
                    ${lib.optionalString withOpenjam ''
                        sqlite3 "$db" "UPDATE plugin SET config = json_object('hubUrl', 'http://127.0.0.1:${toString openjam.port}', 'token', trim(CAST(readfile('$CREDENTIALS_DIRECTORY/openjam-lyrics-token') AS TEXT), char(32, 9, 10, 13))) WHERE id = '${openjamLyrics.pname}';"
                    ''}
                '';
            });
        };
    };
}
