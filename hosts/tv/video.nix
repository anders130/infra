{
    den.aspects.tv.nixos = {lib, ...}: let
        fast = {
            scale = "bilinear";
            dscale = "bilinear";
            dither = "no";
            correct-downscaling = "no";
            linear-downscaling = "no";
            sigmoid-upscaling = "no";
            hdr-compute-peak = "no";
        };
    in {
        tv = {
            display.mode = "1920x1080@60Hz";
            youtube.h264Only = true;
            mpv.flags = ["--profile=fast"];
            moonlight.codec = "h264";
        };
        programs.stash-tv.mpv = lib.mapAttrs (_: lib.mkDefault) fast;
    };
}
