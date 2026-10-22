{ final, prev, self }:
let
  makeShellScript     = final.callPackage ./lib/make-shell-script.nix { };
  makeShellInitModule = final.callPackage ./lib/make-shell-init-module.nix { };
  jvscripts = {
    api-curl-helpers   = final.callPackage ./pkgs/api-curl-helpers   { inherit self; };
    asymptote-eqn      = final.callPackage ./pkgs/asymptote-eqn      { inherit self makeShellScript; };
    nix-helpers        = final.callPackage ./pkgs/nix-helpers        { inherit self; awk = final.gawk; };
    cci-helpers        = final.callPackage ./pkgs/cci-helpers        { inherit self makeShellInitModule; jvscripts = jvscripts; };
    confluence-helpers = final.callPackage ./pkgs/confluence-helpers { inherit self makeShellInitModule; jvscripts = jvscripts; };
    jira-helpers       = final.callPackage ./pkgs/jira-helpers       { inherit self makeShellInitModule; jvscripts = jvscripts; };
    backup-gpg-keys    = final.callPackage ./pkgs/backup-gpg-keys    { inherit self; };
    british-to-american = final.callPackage ./pkgs/british-to-american { inherit self makeShellScript; };
    build-flake-packages = final.callPackage ./pkgs/build-flake-packages { inherit self; };
    find-git-repos     = final.callPackage ./pkgs/find-git-repos     { inherit self; };
    fix-ci-failures    = final.callPackage ./pkgs/fix-ci-failures    { inherit self; jvscripts = jvscripts; };
    get-forge-link     = final.callPackage ./pkgs/get-forge-link     { inherit self; };
    git-is-merged      = final.callPackage ./pkgs/git-is-merged      { inherit self; };
    git-squash-wip     = final.callPackage ./pkgs/git-squash-wip     { inherit self makeShellScript; };
    graphify-smart     = final.callPackage ./pkgs/graphify-smart     { inherit self; };
    jxl-converter      = final.callPackage ./pkgs/jxl-converter      { inherit self; };
    list-cpp-includes  = final.callPackage ./pkgs/list-cpp-includes  { inherit self; };
    list-git-urls      = final.callPackage ./pkgs/list-git-urls      { inherit self; };
    merge-lockfile     = final.callPackage ./pkgs/merge-lockfile     { inherit self makeShellScript; };
    merge-all          = final.callPackage ./pkgs/merge-all          { inherit self makeShellScript; };
    mkgitremote        = final.callPackage ./pkgs/mkgitremote        { inherit self; };
    mklicense          = final.callPackage ./pkgs/mklicense          { inherit self; };
    my-prs             = final.callPackage ./pkgs/my-prs             { inherit self makeShellScript; };
    mybashrc           = final.callPackage ./pkgs/mybashrc           { inherit self; };
    omnimv             = final.callPackage ./pkgs/omnimv             { inherit self; };
    open-prs           = final.callPackage ./pkgs/open-prs           { inherit self; };
    plantpreview       = final.callPackage ./pkgs/plantpreview       { inherit self; };
    replace-in-files   = final.callPackage ./pkgs/replace-in-files   { inherit self; };
    restore-gpg-keys   = final.callPackage ./pkgs/restore-gpg-keys   { inherit self; };
    review-requested    = final.callPackage ./pkgs/review-requested    { inherit self; jvscripts = jvscripts; };
    rip-and-eject      = final.callPackage ./pkgs/rip-and-eject      { inherit self; };
    shellinit          = final.callPackage ./pkgs/shellinit          { inherit self; };
    search-header      = final.callPackage ./pkgs/search-header      { inherit self; };
    ssh-askpass-secretspec = final.callPackage ./pkgs/ssh-askpass-secretspec { inherit self makeShellScript; };
    split-to-lines     = final.callPackage ./pkgs/split-to-lines     { inherit self; };
    worktree-prs       = final.callPackage ./pkgs/worktree-prs       { inherit self; };
    yamldiff           = final.callPackage ./pkgs/yamldiff           { inherit self; };
  };
in
{
  inherit makeShellScript makeShellInitModule jvscripts;
}
