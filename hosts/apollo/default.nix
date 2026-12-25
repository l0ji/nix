{
  config,
  lib,
  pkgs,
  ...
}:
let
  sshAuthorizedKeys = [
    "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAQGZ1S1LDsN4rMyh6wwhLySH8OBVxe2CnSMv/sdqbAQAe2AjeD1nN1S2AIHA7kRQ7opo2V2TCqmwood+z0407gumXK2reLi178K0K9V4nAXdFFomVPTSqd3mHek2eJtljn12eUWEEuZO5P93FyLLH9tr/97CiDwA8OYskk3n3gxm8bQCwsbaj49gEQqHgPLXzdstmWEuFw4qruZb6rPSmZE0ikWHtgpOGryrkhsXv96GPgR4jJOxlGIpijPj0I0enYM8Y1MY3qNqwd3oOT+WMukpaXWLuS0PJ9K3Ny/SBFy1nNJaKBjHUCaOP6K6mz4bGvr+ORS/Tuzblir0rgk74ni33SyXmIswxMcHFBrM6JmO+HB5FLen2ju/NX+YZaOr9CLrFr8BoG5k6U2r+K68dAgSHOkluoOwEmDPnqrctQGRHRlfuMz5NlQ8hs3anv9kYn6dRNGaOYaARNV0BdB5H2jG9XpOkFI0SeQjImtv5OebEq4JiyjbLfPAHRNOl9kluXAs0mTBhsdoUwgmzwD1PbtMb0JE7bNyBniihoEzIeVjS+xmXvosHzSIh/f+wkbhbiNG1oqwx27IhF5DGT4TNmB/ftMy0w4VZ3BUXJ7BoUBTK2Aahf4NtWpZe+RvcNw1CyRw5fY/piVwhMEsDM1x6YyIFu5G1JLYG+OyU/nnnIqJuIwDgqNYrgBwYxbxABsrWK42jgpZzz2CH6rakO15tG8UTo/hYbDU6z0dm+dX0IkJAELoNyBKKLOhjv6/O10e4XwJxNsQZaibrVgaH5BXGxNlGGWrUv/kVR96JvGBpMV1VDFF1BugQ1HECE++wHn5Owrle8h4+A7QNBblpLXpRwWp3cPR96CoeqQVESuhEJhqVLvMF7amoi2zUWQ04a9lwWukrV29jnST19GBXsf0Ii7dq61cvWhUkN+IWhQyPZOt39WwJPfOn1pyUU8S7mqMyV7fC4Q5t6qOeRpB6WauAfIAEY6THbfRZjrBGKErY+1Wwgv3ld7gh9k2712vdGdM5/HU/VsGMGTpm4Ineye+3w26mDFt3mXk8w/OZF16vnEE/HIgIwOA6fCTqH/GelQw+RIeMJNgAeesLFT2qQ3VQ4BpX0P59EtCUtsEQ6+TRnMZo7mFP8bScxHk0OPlt/s1g3BqEMbE0taQEPGkbgRkbVfR1iwNBhsUxtm2VkWl3nfTDtU5aUkXrjNiq6jc3hbWbtcNuRgI7G0k9uajSDE6l0PFs3WOHEGNT1txJcIWdKxjG1EY7WwdNIuYRlPXObDUZm5JsS4LnodNOWXbwN8b3oXkcnTADdb97RfDvrK4BHAjRIl1IbxW6y8qOd7tNqeX+ymhDHXObp0OhjXrK49Hr2kQ2yNJ4sE0ktKG0/y5H0UUxfmgxThUC9lcPC3/Z8tjxudbwhuoeHXisdQQi5BddxN3XbN0TSUzXJjNhYLZommvPlOM6Mq5P6EfccH/4YPv55ksfiNbJJUacD4anYVfIKtW4mByCcwclcDlJtsVExIermZ20ijoA6J1BqPOB7fUT5TmjVMOLYaBg/FQFHTkh+1qa2NzCMtmT7W9KtpD7Wq97M4qzrWKA0eoK+sUa1Z8EdFMWc70u6E0KKk4lPR1K6dFiVC6sSNerPA8shf/j4qDwiaqa7rfNJp1KGN9D47jSWn7XjkXnapZMnzCPQ5yVjR/ktLiZMOIPdQ4oszRmEZRLeZCeVufelyIkCGI6m242tbjfgSxSyDnp2vhoTvsqn95ZOZn9yzWBVcmz9iH3AX51CCteYyy1PrCsWmzZZPSf penny@racketeer"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF5Exq4g/gs7UdH0+b0zp11w/2qRcbIjTMYQkDgYhdit penny@untrue.local"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICCJkTgTssQxDxteRqBnAe/OojCEvOcFB4j+MN4Ji9Ck penny@racketeer"
  ];
in
{
  imports = [
    ./disko.nix
    ./hardware.nix
    ./nvidia-pascal.nix
    ./compose.nix
    ./timemachine.nix
    ./verify.nix

    ../../common/fwupd.nix
    ../../common/locales.nix
    ../../common/networking.nix
    ../../common/nixpkgs.nix
    ../../common/shell-users.nix
    ../../common/tailscale.nix
  ];

  system.stateVersion = "25.05";
  networking.hostName = "apollo";

  # Headless UEFI boot with Lanzaboote Secure Boot auto-generation & auto-enrollment
  boot = {
    kernel.sysctl = {
      "net.ipv4.ip_forward" = 1;
      "net.ipv6.conf.all.forwarding" = 1;
    };

    blacklistedKernelModules = [
      "esp4"
      "esp6"
      "rxrpc"
      "algif_aead"
      "iwlwifi"
      "btusb"
    ];

    loader = {
      efi.canTouchEfiVariables = true;
      timeout = 3;
      systemd-boot = {
        enable = lib.mkForce false;
        consoleMode = "auto";
        configurationLimit = 10;
      };
    };

    lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
      configurationLimit = 10;
      autoGenerateKeys.enable = true;
      autoEnrollKeys = {
        enable = true;
        includeMicrosoftKeys = true;
      };
    };

    kernelParams = [ "boot.shell_on_fail" ];
  };

  # NetworkManager on wired eno1; ignore Docker bridges and veth pairs
  networking.networkmanager.unmanaged = [
    "interface-name:br-*"
    "interface-name:veth*"
    "interface-name:docker0"
  ];
  services.resolved.enable = true;

  # Firewall: SSH, Soulseek P2P, Monerod P2P, trusted tailscale0, and LAN-only Time Machine + Plex
  networking.firewall = {
    enable = true;
    trustedInterfaces = [ "tailscale0" ];
    allowedTCPPorts = [
      22
      18080
      50300
    ];
    interfaces.eno1 = {
      allowedTCPPorts = [
        445
        32400
      ];
      allowedUDPPorts = [
        5353
      ];
    };
  };

  # Post-Quantum OpenSSH (OpenSSH 10.6p1: ML-KEM-768 KEX + ML-DSA-44/Ed25519 hybrid keys)
  services.openssh = {
    enable = true;
    openFirewall = true;
    hostKeys = [
      {
        path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
        type = "mldsa44-ed25519";
      }
      {
        path = "/etc/ssh/ssh_host_ed25519_key";
        type = "ed25519";
      }
    ];
    settings = {
      KexAlgorithms = [
        "mlkem768x25519-sha256"
        "sntrup761x25519-sha512"
        "sntrup761x25519-sha512@openssh.com"
      ];
      HostKeyAlgorithms = "ssh-mldsa44-ed25519,ssh-ed25519";
      PubkeyAcceptedAlgorithms = "ssh-mldsa44-ed25519,ssh-ed25519";
      PermitRootLogin = "prohibit-password";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };

  # Rootful Docker on Btrfs with bounded JSON log rotation
  virtualisation.docker = {
    enable = true;
    enableOnBoot = true;
    storageDriver = "btrfs";
    daemon.settings = {
      log-driver = "json-file";
      log-opts = {
        max-size = "10m";
        max-file = "3";
      };
    };
  };

  # Forgejo container mounts /etc/timezone:ro
  environment.etc."timezone".text = "America/Toronto\n";

  # Custom AppArmor profile required by enchiridion container (hidepid /proc remount)
  security.apparmor = {
    enable = true;
    packages = [ pkgs.apparmor-profiles ];
    policies."enchiridion-proc" = {
      state = "enforce";
      profile = ''
        #include <tunables/global>

        profile enchiridion-proc flags=(attach_disconnected,mediate_deleted) {
          #include <abstractions/base>

          network,
          capability,
          file,
          umount,
          signal (receive) peer=unconfined,
          signal (receive) peer=runc,
          signal (receive) peer=crun,
          signal (send,receive) peer=enchiridion-proc,

          deny @{PROC}/* w,
          deny @{PROC}/{[^1-9],[^1-9][^0-9],[^1-9s][^0-9y][^0-9s],[^1-9][^0-9][^0-9][^0-9/]*}/** w,
          deny @{PROC}/sys/[^k]** w,
          deny @{PROC}/sys/kernel/{?,??,[^s][^h][^m]**} w,
          deny @{PROC}/sysrq-trigger rwklx,
          deny @{PROC}/kcore rwklx,

          remount /proc/,

          deny /sys/[^f]*/** wklx,
          deny /sys/f[^s]*/** wklx,
          deny /sys/fs/[^c]*/** wklx,
          deny /sys/fs/c[^g]*/** wklx,
          deny /sys/fs/cg[^r]*/** wklx,
          deny /sys/firmware/** rwklx,
          deny /sys/devices/virtual/powercap/** rwklx,
          deny /sys/kernel/security/** rwklx,

          ptrace (trace,read,tracedby,readby) peer=enchiridion-proc,
        }
      '';
    };
  };

  # Fixed UIDs/GIDs matching existing ownership on /mnt/plexy and /mnt/timemachine
  users.groups = {
    penny.gid = 1000;
    monero.gid = 1001;
    keeper.gid = 1002;
    plex.gid = 994;
  };

  users.users = {
    root.openssh.authorizedKeys.keys = sshAuthorizedKeys;

    penny = {
      uid = 1000;
      group = "penny";
      isNormalUser = true;
      extraGroups = [
        "wheel"
        "docker"
        "networkmanager"
      ];
      openssh.authorizedKeys.keys = sshAuthorizedKeys;
    };

    monero = {
      uid = 1001;
      group = "monero";
      isSystemUser = true;
      home = "/var/lib/monero";
    };

    keeper = {
      uid = 1002;
      group = "keeper";
      isSystemUser = true;
      home = "/mnt/timemachine";
    };

    plex = {
      uid = 999;
      group = "plex";
      isSystemUser = true;
      home = "/srv/plex";
    };
  };

  # Disk health & SSD trim
  services.smartd.enable = true;
  services.fstrim.enable = true;

  # Daily media permissions fix (replaces root crontab from Debian)
  systemd.services.apollo-media-perms = {
    description = "Ensure readable permissions on /mnt/plexy media directories";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.coreutils}/bin/chmod -R a+rX /mnt/plexy/Music /mnt/plexy/TV /mnt/plexy/Movies";
    };
  };
  systemd.timers.apollo-media-perms = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "04:30";
      Persistent = true;
    };
  };

  # Minimal headless server utility set
  environment.systemPackages = with pkgs; [
    btrfs-progs
    curl
    docker-compose
    git
    htop
    jq
    restic
    rsync
    sbctl
    smartmontools
    sqlite
    tmux
    vim
    zstd
  ];
}
