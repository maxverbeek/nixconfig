{
  nixos.system.vps =
    {
      config,
      pkgs,
      my,
      ...
    }:
    {
      # Plain git: nix shells out to it for the private git+ssh pins. The
      # wrapped git carries max's config and hooks, which root has no use for.
      environment.systemPackages = [ pkgs.git ];

      nix.gc.options = "--delete-older-than 14d";

      # GC mid-build instead of dying with ENOSPC: under 5G free, collect to 20G
      nix.settings.min-free = 5 * 1024 * 1024 * 1024;
      nix.settings.max-free = 20 * 1024 * 1024 * 1024;

      # Small VPS: one build at a time, and compressed swap so a big compile
      # degrades instead of OOM-locking the machine.
      nix.settings.max-jobs = 1;
      zramSwap.enable = true;
      zramSwap.memoryPercent = 100;

      system.autoUpgrade = {
        enable = true;
        # no channels to update
        upgrade = false;
        flags = [
          "--file ${my.meta.vpsCheckout}"
          "--attr hosts.${config.networking.hostName}"
        ];
        dates = "04:00";
        allowReboot = true;
      };

      systemd.services.nixconfig-checkout = {
        description = "Sync the nixconfig checkout to origin/master";
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];
        path = [ pkgs.git ];
        serviceConfig.Type = "oneshot";
        script = ''
          dir=${my.meta.vpsCheckout}
          [ -d "$dir/.git" ] || git clone https://github.com/maxverbeek/nixconfig "$dir"
          git -C "$dir" fetch origin master
          git -C "$dir" reset --hard FETCH_HEAD
        '';
      };
      systemd.services.nixos-upgrade = {
        requires = [ "nixconfig-checkout.service" ];
        after = [ "nixconfig-checkout.service" ];
      };

      # Serial console for the Hetzner web console.
      boot.kernelParams = [ "console=ttyS0" ];

      users.users.root.openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEBmyftE9tuFUn/8m03M6aS0okxA7B1QFBxZNhP4CZ8F"
      ];
    };
}
