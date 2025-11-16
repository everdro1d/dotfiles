{ config, lib, pkgs, ... }: 

{
  programs.diff-so-fancy = {
    enable = true;
    enableGitIntegration = true;
  };

  programs.git = {
    enable = true;
    lfs.enable = true;
    
    settings = {
      user = {
        name = "everdro1d";
        email = "everdro1d-github@pm.me";
      };

      init.defaultBranch = "master";
      push.autoSetupRemote = true;
      pull.rebase = true;
      
      core.sshCommand = "ssh -i ~/.ssh/id_ed25519"; 
      
      alias = {
        br = "branch";
        co = "checkout";
        st = "status";
        ls = "log --pretty=format:\"%C(yellow)%h%Cred%d\\\\ %Creset%s%Cblue\\\\ [%cn]\" --decorate";
        ll = "log --pretty=format:\"%C(yellow)%h%Cred%d\\\\ %Creset%s%Cblue\\\\ [%cn]\" --decorate --numstat";
        lg = "log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit";
        cm = "commit -m";
        ca = "commit -am";
        dc = "diff --cached";
        amend = "commit --amend -m";
      
        # aliases for submodule
        update = "submodule update --init --recursive";
        foreach = "submodule foreach";
      };
    };


    ignores = [
      ".classpath"
      ".env"
      ".flattened-pom.xml"
      ".gradle/"
      ".idea/"
      "*.iml"
      "*.lock"
      "!flake.lock"
      "*.settings"
      "*.tgz"
      "bin/"
      "build/"
      "out/"
      "result/"
      "**/.DS_Store"
    ];
  };
}
