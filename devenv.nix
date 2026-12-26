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

  # Nix patches Bun's ELF headers so it can run on any NixOS machine. Executables
  # that `bun compile` makes from a patched Bun can't be shrunk, and only start on
  # machines with the same /nix/store paths. So use the original binary instead.
  # It needs the standard loader in /lib64: on NixOS, that means enabling nix-ld.
  # Wrapping `bun` isn't enough, because `bun run` scripts skip the wrapper.
  # Size bug: https://github.com/oven-sh/bun/issues/51337
  # Bun keeps the /nix/store loader path on NixOS on purpose, so a fix for the size
  # bug won't change that: https://github.com/oven-sh/bun/pull/29292
  unpatchedBun =
    pkgs.runCommand "bun-unpatched-${bun.version}" {
      nativeBuildInputs = [pkgs.unzip];
    } ''
      mkdir -p $out/bin
      unzip -j ${bun.passthru.sources.${pkgs.stdenv.hostPlatform.system}} '*/bun' -d $out/bin
      chmod +x $out/bin/bun
      ln -s bun $out/bin/bunx
    '';
in {
  packages = [
    pkgs.vtsls
    pkgs.yaml-language-server
  ];

  languages.javascript = {
    enable = true;
    bun = {
      enable = true;
      package =
        if pkgs.stdenv.hostPlatform.isLinux
        then unpatchedBun
        else bun;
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
    check-json = {
      enable = true;
      excludes = ["tsconfig.json"];
    };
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
