{pkgs, ...}: let
  bun = pkgs.bun.overrideAttrs (final: prev: {
    version = "1.5.0";
    passthru =
      prev.passthru
      // {
        sources = builtins.mapAttrs (_: {
          target,
          hash,
        }:
          pkgs.fetchurl {
            url = "https://github.com/oven-sh/bun/releases/download/bun-v${final.version}/bun-${target}.zip";
            inherit hash;
          }) {
          x86_64-linux = {
            target = "linux-x64-baseline";
            hash = "sha256-leV+7L4V1FcLA1O60Onu4zZWyKTlM67oZ3ga2+LacB0=";
          };
          aarch64-linux = {
            target = "linux-aarch64";
            hash = "sha256-JPAjC8twdHz0iSAZeiK6TgV9Z2NjgaOnZLanf3Bi8Vk=";
          };
          aarch64-darwin = {
            target = "darwin-aarch64";
            hash = "sha256-8ZTCyXwYzzseVbW+hrzG8x2PthThltomaYbfRAJ+bmc=";
          };
        };
      };
  });
in {
  packages = [
    pkgs.vtsls
  ];

  languages.javascript = {
    enable = true;
    bun = {
      enable = true;
      package = bun;
    };
    nodejs.enable = false;
    lsp.enable = false;
  };

  git-hooks.hooks = {
    check-added-large-files.enable = true;
    check-merge-conflicts.enable = true;
    detect-private-keys.enable = true;
    end-of-file-fixer = {
      enable = true;
      excludes = ["devenv.lock" "\\.patch$"];
    };
    trim-trailing-whitespace = {
      enable = true;
      excludes = ["\\.patch$"];
    };
    check-json.enable = true;
    check-yaml.enable = true;
    alejandra.enable = true;
    bun-lint = {
      enable = true;
      name = "bun lint";
      entry = "${bun}/bin/bun lint --no-script";
      files = "\\.[cm]?[jt]sx?$";
    };
    bun-fmt = {
      enable = true;
      name = "bun fmt";
      entry = "${bun}/bin/bun fmt --no-script";
      files = "\\.[cm]?[jt]sx?$";
    };
  };
}
