{
  inputs,
  lib,
  pkgs,
  config,
  ...
}:
let
  inherit (config.devenv) root;
  zed-local = inputs.wrappers.lib.wrapPackage {
    inherit pkgs;
    package = pkgs.zed-editor;
    runtimeInputs = [ pkgs.opencode ];
    env = {
      ZED_LOCAL = true;
      XDG_CONFIG_HOME = "${root}/.config";
    };
  };
in
{
  packages = with pkgs; [
    feh
    networkmanager
    openssh
    pandoc
    rpi-imager
    sshpass
    xhost
    zed-local
  ];

  scripts.start.exec = "${lib.getExe zed-local} ${root}";

  languages.python = {
    enable = true;
    venv.enable = true;
    uv = {
      enable = true;
      sync.enable = true;
      sync.allGroups = true;
    };
  };

  dotenv.disableHint = true;

  enterShell =
    let
      git = lib.getExe pkgs.git;
    in
    # bash
    ''
      if command -v ${git} &>/dev/null && git -C "${root}" rev-parse --git-dir &>/dev/null; then
        timeout 5 ${git} -C "${root}" fetch origin main --depth 1 2>/dev/null || true
        behind=$(${git} -C "${root}" rev-list --count HEAD..origin/main 2>/dev/null || echo 0)
        if [ "$behind" -gt 0 ]; then
          echo ""
          echo "  ⚠  WARNING: This development environment is $behind commit(s) behind the main repository."
          echo "     Run 'git pull' to update to the latest version."
          echo ""
        fi
      fi
    '';
}
