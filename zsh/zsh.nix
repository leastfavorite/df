{ config, pkgs, lib, ... }:

# TODO:
# - aliases

{
  home.packages = with pkgs; [
    zsh
  ];

  home.file."${config.programs.zsh.dotDir}/theme.zsh" = {
    enable = true;
    source = ./theme.zsh;
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autocd = true;

    history = {
      append = true;
      ignoreDups = true;
      ignoreSpace = true;
      save = 9999999;
      size = 9999999;
      share = true;
    };

    autosuggestion = {
      enable = true;
    };

    shellAliases = {
      ls = "ls --color=auto";
      la = "ls -a";
      ll = "ls -la";
      l  = "ls";
      grep = "grep --color=auto";
      egrep = "egrep --color=auto";
      fgrep = "fgrep --color=auto";
      wget = "wget -c";
      psa = "ps auxf";
      psgrep = "ps aux | grep -v grep | grep -i -e VSZ -e";
      rg = "rg --sort path";
    };

    initContent = lib.mkOrder 1000 ''
      source ${config.programs.zsh.dotDir}/theme.zsh

      zstyle ':fzf-tab:*' prefix ""
      zstyle ':completion:*:descriptions' format '%d'
      zstyle ':fzf-tab:*' show-group quiet

      local gcol=()
      for i in {0..7}; do gcol+=$'\033'[37m; done
      zstyle ':fzf-tab:*' group-colors $gcol
    '';

    plugins = [
      {
        name = "fzf-tab";
        src = pkgs.fetchFromGitHub {
          owner = "Aloxaf";
          repo = "fzf-tab";
          rev = "fac145"; # most recent commit at time of writing
          sha256 = "1Ior+/9e+M+Fc1u0uq5HhknlGRS96q7tazhEE6rmx9Y=";
        };
      }
      {
        name = "fast-syntax-highlighting";
        src = pkgs.fetchFromGitHub {
          owner = "zdharma-continuum";
          repo = "fast-syntax-highlighting";
          rev = "v1.56";
          sha256 = "caVMOdDJbAwo8dvKNgwwidmxOVst/YDda7lNx2GvOjY=";
        };
      }
      {
        name = "zsh-async";
        file = "async.zsh";
        src = pkgs.fetchFromGitHub {
          owner = "mafredri";
          repo = "zsh-async";
          rev = "v1.8.6";
          sha256 = "Js/9vGGAEqcPmQSsumzLfkfwljaFWHJ9sMWOgWDi0NI=";
        };
      }
    ];

  };
}
