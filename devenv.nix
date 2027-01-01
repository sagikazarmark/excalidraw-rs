{ pkgs, ... }:

{
  cachix.pull = [ "sagikazarmark-ci" ];

  packages = with pkgs; [
    just
    actionlint
    curl
    jq

    lld
    cargo-audit
    cargo-deny
    cargo-dist
    cargo-release
    cargo-watch
    cargo-hack
    cargo-nextest
  ];

  languages = {
    rust = {
      enable = true;
      channel = "stable";
      targets = [
        "wasm32-unknown-unknown"
        # Run the document helpers inside the pinned Playwright image.
        "${pkgs.stdenv.hostPlatform.parsed.cpu.name}-unknown-linux-musl"
      ];
    };
  };
}
