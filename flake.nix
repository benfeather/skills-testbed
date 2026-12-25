{
  description = "skills-testbed: the dev shell holding every program the gate runs";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forEachSystem = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forEachSystem (pkgs: {
        default = pkgs.mkShellNoCC {
          packages = map pkgs.lib.getBin [
            pkgs.bun
            pkgs.gdtoolkit_4
            pkgs.git
            pkgs.godot_4_7
            pkgs.nodejs
            # A drawn run's private display
            pkgs.xvfb
          ];
        };
      });
    };
}
