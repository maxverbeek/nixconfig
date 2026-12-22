{
  nixos.services.claude-remote =
    {
      my,
      pkgs,
      lib,
      ...
    }:
    {
      environment.systemPackages = [
        # Over system.vps's plain git, so commits made here carry max's identity.
        (lib.hiPrio my.pkgs.wrapped.git)
        pkgs.gh
        pkgs.just
        pkgs.jq
      ];

      # Lets `just switch` deploy from a checkout here. This makes wheel (and so
      # any claude session max runs) root-equivalent.
      security.sudo.wheelNeedsPassword = false;

      systemd.tmpfiles.rules = [ "d /srv/www 0755 max users -" ];

      age.secrets.cloudflare-dns-token = {
        file = my.secrets.cloudflare-dns-token.file;
        owner = "max";
      };

      # Live symlink into the checkout at repoRoot; dangles until it is cloned.
      systemd.user.tmpfiles.users.max.rules = [
        "L+ %h/.claude/CLAUDE.md - - - - ${my.meta.repoRoot}/modules/services/claude-remote.md"
      ];

      # Sessions start in ~/projects; trust it once with an interactive `claude`
      # there, or spawned sessions stall on the trust prompt.
      systemd.user.services.claude-rc = {
        description = "Claude Remote Control";
        wantedBy = [ "default.target" ];
        after = [ "network-online.target" ];
        serviceConfig = {
          WorkingDirectory = "%h/projects";
          ExecStart = "${my.pkgs.claude-code}/bin/claude remote-control --permission-mode bypassPermissions";
          Restart = "always";
          RestartSec = 30;
        };
      };

      # The nightly upgrade may reboot; without this the Herdr server is gone until someone
      # starts it by hand. Skipped while a server started by hand is running: there can be
      # only one, and a failing start would be retried forever.
      systemd.user.services.herdr-server = {
        description = "Herdr server";
        wantedBy = [ "default.target" ];
        serviceConfig = {
          ExecCondition = "${pkgs.runtimeShell} -c '! ${my.pkgs.wrapped.herdr}/bin/herdr workspace list > /dev/null 2>&1'";
          ExecStart = "${my.pkgs.wrapped.herdr}/bin/herdr server";
          Restart = "always";
          RestartSec = 10;
        };
      };

      # Herdr restores its panes as empty shells. Ordered after the server, so it is stopped
      # first at shutdown and its last record still holds every agent.
      systemd.user.services.herdr-agents = {
        description = "Resume the Claude sessions of Herdr panes after a boot";
        wantedBy = [ "default.target" ];
        after = [ "herdr-server.service" ];
        partOf = [ "herdr-server.service" ];
        serviceConfig = {
          ExecStart = lib.getExe (
            pkgs.writeShellApplication {
              name = "herdr-agents";
              runtimeInputs = [
                my.pkgs.wrapped.herdr
                pkgs.jq
                pkgs.gnugrep
                pkgs.systemd
              ];
              text = builtins.readFile ./herdr-agents.sh;
            }
          );
          Restart = "always";
          RestartSec = 10;
        };
      };
    };
}
