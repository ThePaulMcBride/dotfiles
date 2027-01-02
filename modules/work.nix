{
  config,
  lib,
  pkgs,
  ...
}:
let
  helmfileWithDiff = pkgs.helmfile.override { pluginsDir = pkgs.kubernetes-helmPlugins.helm-diff; };
in
{
  environment.systemPackages = with pkgs; [
    capnproto
    claude-code
    helmfileWithDiff
    (writeShellApplication {
      name = "kd";
      runtimeInputs = [
        coreutils
        git
        helmfileWithDiff
      ];
      text = builtins.readFile ../scripts/kd.sh;
    })
    kubectl
    kubectx
    (writeShellApplication {
      name = "standup";
      runtimeInputs = [
        coreutils
        gnugrep
      ];
      text = builtins.readFile ../scripts/standup.sh;
    })
  ];

  environment.variables = {
    USE_GKE_GCLOUD_AUTH_PLUGIN = "True";
    CLOUDSDK_PYTHON = "${config.homebrew.prefix}/bin/python3.12";
  };

  system.defaults.dock.persistent-apps = lib.mkAfter [ "/Applications/Linear.app" ];

  homebrew = {
    taps = [
      "hashicorp/tap"
      {
        name = "OneSignal/os_ci";
        clone_target = "ssh://git@github.com/OneSignal/os_ci.git";
      }
      "schpet/tap"
    ];

    brews = [
      "circleci"
      "coreutils"
      "gcc"
      "graphviz"
      "imagemagick"
      "helm"
      "libpq"
      "libsodium"
      "libyaml"
      "schpet/tap/linear"
      "nvm"
      {
        name = "OneSignal/os_ci/os_ci";
        args = [ "HEAD" ];
      }
      "opencode"
      "parallel"
      "pkgconf"
      "postgresql@15"
      "protobuf"
      "python@3.12"
      "stern"
      "hashicorp/tap/terraform"
      "terragrunt"
    ];

    casks = [
      "claude"
      "google-chrome"
      "gcloud-cli"
      "linear"
    ];
  };
}
