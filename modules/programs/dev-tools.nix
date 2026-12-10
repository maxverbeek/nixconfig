{
  nixos.programs.dev-tools =
    { my, pkgs, lib, ... }:
    let
      secrand = pkgs.writeScriptBin "secrand" ''
        #!${pkgs.ruby}/bin/ruby
        require 'securerandom'

        puts SecureRandom.hex(if ARGV[0].nil? then 64 else ARGV[0].to_i end)
      '';


      jqd = pkgs.writeScriptBin "jqd" ''
        #!${pkgs.bash}/bin/bash

        exec jq 'map_values(.| @base64d)'
      '';

      # tsh refuses a piped password, so expect provides the tty.
      tlogin = pkgs.writeScriptBin "tlogin" ''
        #!${pkgs.expect}/bin/expect -f
        set timeout 30
        # else tsh queries the terminal and the reply is echoed as junk
        set env(TERM) dumb
        set item Teleport
        if {[llength $argv] && [string index [lindex $argv 0] 0] ne "-"} {
          set argv [lassign $argv cluster]
          append item " " $cluster
        }
        lassign [exec op item get $item --format json | ${pkgs.jq}/bin/jq -r {
          [(.urls[] | select(.primary).href | sub("^https?://"; "") | split("/")[0]),
           (.fields[] | select(.id == "username").value)] | join(" ")
        }] proxy user
        spawn -noecho tsh login --proxy=$proxy --user=$user --mfa-mode=otp {*}$argv
        expect {
          "*assword*" {
            send -- "[exec op item get $item --fields password --reveal]\r"
            expect "*OTP*"
            send -- "[exec op item get $item --otp]\r"
            expect eof
          }
          eof
        }
        catch wait result
        exit [lindex $result 3]
      '';

      texliveCombined =
        pkgs:
        pkgs.texliveTeTeX.withPackages (ps: [
          ps.latexmk
          ps.biblatex
          ps.tcolorbox
          ps.pdfcol
          ps.upquote
          ps.grffile
          ps.adjustbox
        ]);
    in
    {
      # The texlive env is a slow local rebuild on every host; pre-build it.
      my.cachePackages.texlive = texliveCombined pkgs;
      my.cachePackages.xtee = my.pkgs.xtee;

      environment.systemPackages = with pkgs; [
        air
        alsa-utils
        amazon-q-cli
        argocd
        azure-cli
        binutils
        btop
        bruno
        bruno-cli
        code-cursor

        chromium
        clockify
        cht-sh
        discord
        dnsutils
        docker-compose
        envsubst
        file
        (wrapFirefox firefox-unwrapped { })
        gcc
        gh
        gimp
        gnumake
        hcloud
        htop
        httpie
        inkscape

        jq
        ijq

        just
        killall
        kdePackages.dolphin
        kdePackages.okular
        kdePackages.kolourpaint
        librsvg
        (lib.lowPrio minikube)
        mr
        nautilus
        fastfetch
        nix-index
        nomad
        ngrok
        # Upstream 1.15.1 bundles Electron 43; on 45 a frameless app:// request
        # throws in the main process on every launch. Drop once they match.
        (obsidian.override { electron = electron_43; })
        openssl
        openvpn
        patchelf
        pdftk
        poetry
        pulsemixer
        ripgrep
        rsync
        rtorrent
        slack
        spotify
        sshfs
        tldr
        unp
        my.pkgs.unstable.silver-searcher-ng
        teleport
        my.pkgs.unstable.terraform
        my.pkgs.unstable.opentofu
        unzip
        vlc
        wget
        zathura
        zoom-us

        (texliveCombined pkgs)
        biber
        pandoc

        openjdk17
        maven

        nodejs
        yarn

        my.pkgs.pngcrop

        my.pkgs.unstable.nurl
        my.pkgs.samdump2

        my.pkgs.xtee
        my.pkgs.zen-browser

        secrand
        jqd
        tlogin
      ];

      systemd.user.tmpfiles.users.max.rules = [
        "L+ %h/.jdk/openjdk17 - - - - ${pkgs.openjdk17}"
      ];

      environment.variables = {
        JAVA_HOME = "${pkgs.openjdk17}/lib/openjdk";
        _JAVA_AWT_WM_NONREPARENTING = "1";
      };

      users.users.max.extraGroups = [
        "plugdev"
        "dialout"
        "adbusers"
      ];
    };
}
