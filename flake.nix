{
  description = "LLM-related packages for emacs";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    {
      self,
      nixpkgs,
      ...
    }@inputs:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      forEachSystem =
        f:
        nixpkgs.lib.genAttrs supportedSystems (
          system:
          f {
            inherit system;
            pkgs = import nixpkgs { inherit system; };
          }
        );
    in
    {
      homeModules = [
        (_: {
          imports = [
            (
              { pkgs, lib, ... }:
              {
                programs.emacs = {
                  agent-shell.providers = {
                    anthropic.acpPackage = lib.mkDefault pkgs.claude-agent-acp;
                    openai.acpPackage = lib.mkDefault pkgs.codex-acp;
                  };
                };
              }
            )
            ./agent-shell/module.nix
          ];
        })
      ];
    };
}
