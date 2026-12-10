{
  nixos.collections.development =
    { my, ... }:
    {
      imports = with my.modules.nixos; [
        programs.git
        programs.neovim
        programs.python
        programs.go
        programs.kubectl
        programs.direnv
        programs.vscode
        programs.gog
        programs.conflucloner
        programs.reviewr
        programs.dev-tools
        programs.gitlab
        programs.claude
        programs.agents
        programs.bitwarden
        services.docker
        services.libvirt
      ];
    };
}
