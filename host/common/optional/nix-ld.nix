{ pkgs, ... }: {
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc
      zlib
      glib
      fuse
      libX11
      libXcursor
      libXi
      libXrandr
      libXrender
      libXScrnSaver
      libxcb
      libGL
      libxkbcommon
      wayland
    ];
  };
}
