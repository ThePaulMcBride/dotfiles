{ config, pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    capnproto
    claude-code
    (helmfile.override { pluginsDir = kubernetes-helmPlugins.helm-diff; })
    (writeShellScriptBin "kd" (builtins.readFile ../scripts/kd.sh))
    kubectl
    kubectx
    (writeShellScriptBin "standup" (builtins.readFile ../scripts/standup.sh))
  ];

  environment.variables = {
    USE_GKE_GCLOUD_AUTH_PLUGIN = "True";
    CLOUDSDK_PYTHON = "${config.homebrew.prefix}/bin/python3.12";
  };

  homebrew = {
    taps = [
      "hashicorp/tap"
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
      "linear"
      "nvm"
      "opencode"
      "parallel"
      "pi-coding-agent"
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
