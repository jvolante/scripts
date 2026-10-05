# makeShellScript — DRY helper for the jvscripts package pattern.
#
# All jvscripts packages follow the same structure:
#   1. writeScriptBin  — install the source file as a bin/<name> script
#   2. patchShebangs   — rewrite /usr/bin/env shebang to the Nix store interpreter
#   3. runCommand      — install a section 1 man page from package metadata
#   4. symlinkJoin     — merge script, man page, and runtime deps into one output
#   5. wrapProgram     — prepend the merged bin/ to PATH so deps are hermetic
#
# Arguments:
#   name        — derivation and binary name (kebab-case)
#   src         — path to the source script file (e.g. self + "/my-script")
#   propagatedBuildInputs — list of Nix packages to merge and inject into PATH
#   meta        — attrset passed through to meta (description, license, …)
#
# Usage in a package default.nix:
#
#   { lib, bash, curl, jq, self, makeShellScript }:
#   makeShellScript {
#     name = "my-tool";
#     src  = self + "/my-tool";
#     propagatedBuildInputs = [ bash curl jq ];
#     meta = with lib; {
#       description = "Does the thing";
#       license = licenses.gpl3;
#     };
#   }

{ lib, makeWrapper, runCommand, writeScriptBin, symlinkJoin }:

{ name
, src
  , propagatedBuildInputs ? []
  , meta ? {}
  }:

let
  description = meta.description or "${name} command";
  patched = (writeScriptBin name (builtins.readFile src)).overrideAttrs (old: {
    buildCommand = "${old.buildCommand}\npatchShebangs $out";
  });
  manPage = runCommand "${name}-manpage" {} ''
    install -Dm644 ${builtins.toFile "${name}.1" ''
      .TH ${lib.toUpper name} 1
      .SH NAME
      ${name} \- ${description}
      .SH SYNOPSIS
      .B ${name}
      [OPTIONS]
      .SH DESCRIPTION
      ${description}.
      .PP
      Run
      .B ${name} --help
      for command-specific options and examples.
    ''} $out/share/man/man1/${name}.1
  '';
in
symlinkJoin {
  inherit name meta;
  paths = [ patched manPage ] ++ propagatedBuildInputs;
  buildInputs = [ makeWrapper ];
  postBuild = "wrapProgram $out/bin/${name} --prefix PATH : $out/bin";
}
