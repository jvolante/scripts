{ config, lib, pkgs, ... }:

let
  cfg = config.programs.sshAskpassSecretspec;
  defaultPackage = pkgs.writeShellApplication {
    name = "ssh-askpass-secretspec";
    runtimeInputs = [ pkgs.secretspec ] ++ lib.optional pkgs.stdenv.isLinux pkgs.systemd;
    text = builtins.readFile ../../ssh-askpass-secretspec;
  };
in
{
  options.programs.sshAskpassSecretspec = {
    enable = lib.mkEnableOption "SecretSpec-backed SSH askpass helper";

    package = lib.mkOption {
      type = lib.types.package;
      default = defaultPackage;
      description = "The SSH askpass helper package to use.";
    };

    manifest = lib.mkOption {
      type = lib.types.str;
      default = "${config.xdg.configHome}/opencode/ssh-secretspec.toml";
      description = "Path to the SecretSpec manifest containing SSH passwords.";
    };

    profile = lib.mkOption {
      type = lib.types.str;
      default = "default";
      description = "SecretSpec profile used to resolve SSH passwords.";
    };

    key = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Optional SecretSpec key used for every SSH password prompt.";
    };

    prefix = lib.mkOption {
      type = lib.types.str;
      default = "SSH_PASSWORD_";
      description = "Prefix used to derive per-user SecretSpec keys.";
    };

    provider = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Optional SecretSpec provider override.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];

    home.sessionVariables = {
      SSH_ASKPASS = lib.getExe cfg.package;
      SSH_ASKPASS_REQUIRE = "force";
      SSH_ASKPASS_SECRETSPEC_FILE = cfg.manifest;
      SSH_ASKPASS_SECRETSPEC_PROFILE = cfg.profile;
      SSH_ASKPASS_SECRETSPEC_PREFIX = cfg.prefix;
    }
      // lib.optionalAttrs (cfg.key != null) {
        SSH_ASKPASS_SECRETSPEC_KEY = cfg.key;
      }
      // lib.optionalAttrs (cfg.provider != null) {
        SSH_ASKPASS_SECRETSPEC_PROVIDER = cfg.provider;
      };
  };
}
