{
  description = "A flake for custom scripts in the projects/scripts repository";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs @ { flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];

      perSystem = { pkgs, system, ... }:
        let
          overlay = final: prev:
            import ./nix/overlay.nix { inherit final prev; self = inputs.self; };
          pkgs' = import inputs.nixpkgs {
            inherit system;
            overlays = [ overlay ];
          };
        in
        {
          packages = {
            api-curl-helpers   = pkgs'.jvscripts.api-curl-helpers;
            asymptote-eqn      = pkgs'.jvscripts.asymptote-eqn;
            nix-helpers        = pkgs'.jvscripts.nix-helpers;
            backup-gpg-keys    = pkgs'.jvscripts.backup-gpg-keys;
            british-to-american = pkgs'.jvscripts.british-to-american;
            cci-helpers        = pkgs'.jvscripts.cci-helpers;
            confluence-helpers = pkgs'.jvscripts.confluence-helpers;
            jira-helpers       = pkgs'.jvscripts.jira-helpers;
            build-flake-packages = pkgs'.jvscripts.build-flake-packages;
            find-git-repos    = pkgs'.jvscripts.find-git-repos;
            fix-ci-failures   = pkgs'.jvscripts.fix-ci-failures;
            get-forge-link    = pkgs'.jvscripts.get-forge-link;
            git-is-merged     = pkgs'.jvscripts.git-is-merged;
            git-squash-wip    = pkgs'.jvscripts.git-squash-wip;
            graphify-smart    = pkgs'.jvscripts.graphify-smart;
            jxl-converter     = pkgs'.jvscripts.jxl-converter;
            list-cpp-includes = pkgs'.jvscripts.list-cpp-includes;
            list-git-urls     = pkgs'.jvscripts.list-git-urls;
            merge-lockfile    = pkgs'.jvscripts.merge-lockfile;
            merge-all         = pkgs'.jvscripts.merge-all;
            mkgitremote       = pkgs'.jvscripts.mkgitremote;
            mklicense         = pkgs'.jvscripts.mklicense;
            my-prs            = pkgs'.jvscripts.my-prs;
            mybashrc          = pkgs'.jvscripts.mybashrc;
            omnimv            = pkgs'.jvscripts.omnimv;
            open-prs          = pkgs'.jvscripts.open-prs;
            plantpreview      = pkgs'.jvscripts.plantpreview;
            replace-in-files  = pkgs'.jvscripts.replace-in-files;
            restore-gpg-keys  = pkgs'.jvscripts.restore-gpg-keys;
            review-requested  = pkgs'.jvscripts.review-requested;
            rip-and-eject     = pkgs'.jvscripts.rip-and-eject;
            search-header     = pkgs'.jvscripts.search-header;
            shellinit         = pkgs'.jvscripts.shellinit;
            ssh-askpass-secretspec = pkgs'.jvscripts.ssh-askpass-secretspec;
            split-to-lines    = pkgs'.jvscripts.split-to-lines;
            worktree-prs      = pkgs'.jvscripts.worktree-prs;
            yamldiff          = pkgs'.jvscripts.yamldiff;
          };

          checks.ssh-askpass-secretspec-home-manager =
            (inputs.home-manager.lib.homeManagerConfiguration {
              inherit pkgs;
              modules = [
                inputs.self.homeManagerModules.ssh-askpass-secretspec
                {
                  home = {
                    username = "testuser";
                    homeDirectory = "/home/testuser";
                    stateVersion = "25.11";
                  };
                  programs.sshAskpassSecretspec.enable = true;
                }
              ];
            }).config.programs.sshAskpassSecretspec.package;
        };

      flake = {
        overlays.default = final: prev:
          import ./nix/overlay.nix { inherit final prev; self = inputs.self; };

        homeManagerModules.shellinit =
          import ./nix/hm-modules/shellinit.nix;
        homeManagerModules.ssh-askpass-secretspec =
          import ./nix/hm-modules/ssh-askpass-secretspec.nix;
      };
    };
}
